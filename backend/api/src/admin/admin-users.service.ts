import { HttpStatus, Injectable } from '@nestjs/common';
import type { Role, User } from '@prisma/client';
import { ProblemException } from '../common/problem';
import { account } from '../ledger/postings';
import { RefundsService } from '../payments/refunds.service';
import { SessionsService, type ChargingSession, type SessionPage } from '../sessions/sessions.service';
import { AdminUsersRepository, moneyAccounts, type UserFilter } from './admin-users.repository';

/** OpenAPI `AdminUser`. Money is tiyn as a JSON integer (exact below 2^53). */
export interface AdminUser {
  id: string;
  phone: string;
  name: string | null;
  role: Role;
  balance: number;
  sessions: number;
  createdAt: string;
  blocked: boolean;
  charging: boolean;
}

export interface AdminUserPage {
  items: AdminUser[];
  total: number;
  counts: Record<Role, number>;
  clientBalances: number;
}

export interface AdminUserCard extends AdminUser {
  energyWh: number;
  spent: number;
  activeSession: ChargingSession | null;
}

const notFound = () => new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
const conflict = (code: string) => new ProblemException(HttpStatus.CONFLICT, code);

/** Spec admin-panel «Пользователи»: one account per (phone, role); the role never changes. */
@Injectable()
export class AdminUsersService {
  constructor(
    private readonly repo: AdminUsersRepository,
    private readonly sessions: SessionsService,
    private readonly refunds: RefundsService,
  ) {}

  async list(filter: UserFilter, offset: number, limit: number): Promise<AdminUserPage> {
    const [{ rows, total }, counts, clientBalances] = await Promise.all([
      this.repo.page(filter, offset, limit),
      this.repo.counts(),
      this.repo.clientBalances(),
    ]);
    return { items: await this.views(rows), total, counts, clientBalances: Number(clientBalances) };
  }

  async card(id: string): Promise<AdminUserCard> {
    const user = await this.repo.find(id);
    if (!user) throw notFound();
    const [[view], totals, active] = await Promise.all([
      this.views([user]),
      this.repo.totals(id),
      this.repo.activeSessionId(id),
    ]);
    return {
      ...view!,
      energyWh: Number(totals.energyWh),
      spent: Number(totals.spent),
      activeSession: active ? await this.sessions.get(id, active.id) : null,
    };
  }

  /** The client's history with what was refunded per session (spec wallet-payments «Ручной возврат»). */
  async sessionsOf(id: string, cursor?: string): Promise<SessionPage> {
    if (!(await this.repo.find(id))) throw notFound();
    const page = await this.sessions.list(id, cursor);
    const refunded = await this.refunds.refundedOf(page.items.map((s) => s.id));
    return { ...page, items: page.items.map((s) => ({ ...s, refunded: Number(refunded.get(s.id) ?? 0n) })) };
  }

  async create(actorId: string, input: { phone: string; role: Role; name?: string | null }): Promise<AdminUser> {
    const user = await this.repo.create(actorId, {
      phone: input.phone,
      role: input.role,
      name: input.name?.trim() ?? null,
    });
    if (!user) throw conflict('user_exists');
    return (await this.views([user]))[0]!;
  }

  async update(actorId: string, id: string, input: { name: string | null; blocked: boolean }): Promise<AdminUser> {
    const before = await this.repo.find(id);
    if (!before) throw notFound();
    if (id === actorId && input.blocked) throw conflict('cannot_change_self');
    const blockedAt = input.blocked ? (before.blockedAt ?? new Date()) : null;
    const user = await this.repo.update(actorId, before, { name: input.name?.trim() ?? null, blockedAt });
    return (await this.views([user]))[0]!;
  }

  async delete(actorId: string, id: string): Promise<void> {
    const user = await this.repo.find(id);
    if (!user) throw notFound();
    if (id === actorId) throw conflict('cannot_change_self');
    if (await this.hasMoney(id)) throw conflict('balance_not_zero');
    if (user.role === 'partner' && (await this.repo.partnerHistory(id))) throw conflict('partner_has_history');
    await this.repo.delete(actorId, user);
  }

  /** Money on the wallet, in a hold or owed to the partner: such an account is not deleted. */
  async hasMoney(id: string): Promise<boolean> {
    const balances = await this.repo.balances(moneyAccounts(id));
    return [...balances.values()].some((b) => b !== 0n);
  }

  private async views(users: User[]): Promise<AdminUser[]> {
    const ids = users.map((u) => u.id);
    const [balances, stats] = await Promise.all([
      this.repo.balances(users.flatMap((u) => moneyAccounts(u.id))),
      this.repo.sessionStats(ids),
    ]);
    const shown = (u: User) =>
      u.role === 'client' ? account.wallet(u.id) : u.role === 'partner' ? account.partnerPayable(u.id) : null;
    return users.map((u) => {
      const acc = shown(u);
      return {
        id: u.id,
        phone: u.phone,
        name: u.name,
        role: u.role,
        balance: Number(acc ? (balances.get(acc) ?? 0n) : 0n),
        sessions: stats.completed.get(u.id) ?? 0,
        createdAt: u.createdAt.toISOString(),
        blocked: u.blockedAt !== null,
        charging: stats.charging.has(u.id),
      };
    });
  }
}
