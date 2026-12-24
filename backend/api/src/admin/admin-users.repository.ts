import { Injectable } from '@nestjs/common';
import { Prisma, type Role, type User } from '@prisma/client';
import { recordAudit } from '../audit/audit';
import { PrismaService } from '../infra/infra.module';
import { account } from '../ledger/postings';
import { SESSION_MONEY } from '../sessions/session-revenue';

export interface UserFilter {
  role?: Role;
  q?: string;
}

/** Statuses of a session that has not ended (the unique `active_connector_id` is set). */
const ACTIVE = { activeConnectorId: { not: null } } as const;

@Injectable()
export class AdminUsersRepository {
  constructor(private readonly prisma: PrismaService) {}

  async page(filter: UserFilter, offset: number, limit: number): Promise<{ rows: User[]; total: number }> {
    const where = this.where(filter);
    const [rows, total] = await Promise.all([
      this.prisma.user.findMany({ where, orderBy: [{ createdAt: 'desc' }, { id: 'asc' }], skip: offset, take: limit }),
      this.prisma.user.count({ where }),
    ]);
    return { rows, total };
  }

  async counts(): Promise<Record<Role, number>> {
    const groups = await this.prisma.user.groupBy({ by: ['role'], _count: true });
    const counts = { client: 0, partner: 0, admin: 0, accountant: 0 };
    for (const g of groups) counts[g.role] = g._count;
    return counts;
  }

  /** Sum of every client wallet: the «Балансы клиентов» tile. */
  async clientBalances(): Promise<bigint> {
    const [row] = await this.prisma.$queryRaw<{ sum: bigint }[]>`
      SELECT COALESCE(SUM(amount), 0)::bigint AS sum FROM ledger_entries WHERE account LIKE 'user_wallet:%'`;
    return row?.sum ?? 0n;
  }

  /** Balances by ledger account name; absent = 0. */
  async balances(accounts: string[]): Promise<Map<string, bigint>> {
    if (accounts.length === 0) return new Map();
    const rows = await this.prisma.ledgerEntry.groupBy({
      by: ['account'],
      where: { account: { in: accounts } },
      _sum: { amount: true },
    });
    return new Map(rows.map((r) => [r.account, r._sum.amount ?? 0n]));
  }

  /** Completed sessions and whether one is running, per user. */
  async sessionStats(ids: string[]): Promise<{ completed: Map<string, number>; charging: Set<string> }> {
    const [completed, active] = await Promise.all([
      this.prisma.chargingSession.groupBy({
        by: ['userId'],
        where: { userId: { in: ids }, status: 'completed' },
        _count: true,
      }),
      this.prisma.chargingSession.findMany({ where: { userId: { in: ids }, ...ACTIVE }, select: { userId: true } }),
    ]);
    return {
      completed: new Map(completed.map((g) => [g.userId!, g._count])),
      charging: new Set(active.map((s) => s.userId!)),
    };
  }

  /** All-time energy and what the user's sessions settled to revenue, less refunds. */
  async totals(userId: string): Promise<{ energyWh: bigint; spent: bigint }> {
    const [row] = await this.prisma.$queryRaw<{ energyWh: bigint; spent: bigint }[]>`
      SELECT COALESCE(SUM(s.energy_wh), 0)::bigint AS "energyWh",
             COALESCE(SUM((SELECT SUM(e.amount) FROM ledger_transactions t
                           JOIN ledger_entries e ON e.transaction_id = t.id AND e.account = 'revenue'
                           WHERE ${SESSION_MONEY})), 0)::bigint AS spent
      FROM charging_sessions s WHERE s.user_id = ${userId}::uuid`;
    return row ?? { energyWh: 0n, spent: 0n };
  }

  activeSessionId(userId: string): Promise<{ id: string } | null> {
    return this.prisma.chargingSession.findFirst({ where: { userId, ...ACTIVE }, select: { id: true } });
  }

  find(id: string): Promise<User | null> {
    return this.prisma.user.findUnique({ where: { id } });
  }

  /** Stations, accruals or payouts: a partner with any of them cannot be deleted. */
  async partnerHistory(id: string): Promise<boolean> {
    const [stations, accruals, payouts] = await Promise.all([
      this.prisma.station.count({ where: { partnerId: id } }),
      this.prisma.partnerAccrual.count({ where: { partnerId: id } }),
      this.prisma.partnerPayout.count({ where: { partnerId: id } }),
    ]);
    return stations + accruals + payouts > 0;
  }

  /** null — the (phone, role) pair is taken. */
  async create(actorId: string, data: { phone: string; role: Role; name: string | null }): Promise<User | null> {
    try {
      return await this.prisma.$transaction(async (tx) => {
        const user = await tx.user.create({ data });
        await recordAudit(tx, {
          actorId,
          action: 'user.create',
          entityId: user.id,
          after: { role: data.role, name: data.name },
        });
        return user;
      });
    } catch (e) {
      if (e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002') return null;
      throw e;
    }
  }

  /** Blocking revokes every refresh token in the same transaction. */
  update(actorId: string, before: User, data: { name: string | null; blockedAt: Date | null }): Promise<User> {
    return this.prisma.$transaction(async (tx) => {
      const user = await tx.user.update({ where: { id: before.id }, data });
      if (data.blockedAt && !before.blockedAt) {
        await tx.refreshToken.updateMany({
          where: { userId: before.id, revokedAt: null },
          data: { revokedAt: new Date() },
        });
      }
      await recordAudit(tx, {
        actorId,
        action: 'user.update',
        entityId: before.id,
        before: { name: before.name, blocked: before.blockedAt !== null },
        after: { name: user.name, blocked: user.blockedAt !== null },
      });
      return user;
    });
  }

  /** Sessions stay with `user_id = NULL`; the audit keeps role and name, not the phone. */
  async delete(actorId: string, user: User): Promise<void> {
    await this.prisma.$transaction(async (tx) => {
      await tx.user.delete({ where: { id: user.id } });
      await recordAudit(tx, {
        actorId,
        action: 'user.delete',
        entityId: user.id,
        before: { role: user.role, name: user.name },
      });
    });
  }

  private where({ role, q }: UserFilter): Prisma.UserWhereInput {
    const digits = q?.replace(/\D/g, '') ?? '';
    const text = q?.trim() ?? '';
    const or: Prisma.UserWhereInput[] = [];
    if (digits) or.push({ phone: { contains: digits } });
    if (text) or.push({ name: { contains: text, mode: 'insensitive' } });
    return { ...(role ? { role } : {}), ...(or.length ? { OR: or } : {}) };
  }
}

/** The accounts whose balance blocks deletion and shows in the list. */
export const moneyAccounts = (id: string) => [account.wallet(id), account.hold(id), account.partnerPayable(id)];
