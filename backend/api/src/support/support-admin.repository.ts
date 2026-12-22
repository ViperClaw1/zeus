import { Injectable } from '@nestjs/common';
import type { Prisma, SupportTicketStatus } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';
import { TICKET_PAGE } from './support.repository';

export interface TicketFilter {
  status?: SupportTicketStatus;
  q?: string;
}

/** The author and the first user text: what the operator's list shows. */
const WITH = {
  user: { select: { id: true, phone: true, name: true, role: true } },
  messages: {
    where: { author: 'user', text: { not: null } },
    orderBy: [{ createdAt: 'asc' }, { id: 'asc' }],
    take: 1,
    select: { text: true },
  },
} satisfies Prisma.SupportTicketInclude;

export type AdminTicketRow = Prisma.SupportTicketGetPayload<{ include: typeof WITH }>;

/** Spec support-chat «Админка». Admins only: no user scope here. */
@Injectable()
export class SupportAdminRepository {
  constructor(private readonly prisma: PrismaService) {}

  /** Same order as `SupportRepository.list`: open first, then newest. */
  list(filter: TicketFilter, cursor?: string): Promise<AdminTicketRow[]> {
    return this.prisma.supportTicket.findMany({
      where: where(filter),
      include: WITH,
      orderBy: [{ status: 'asc' }, { createdAt: 'desc' }, { id: 'desc' }],
      take: TICKET_PAGE + 1,
      ...(cursor ? { cursor: { id: cursor }, skip: 1 } : {}),
    });
  }

  find(id: string): Promise<AdminTicketRow | null> {
    return this.prisma.supportTicket.findUnique({ where: { id }, include: WITH });
  }

  async summary(): Promise<{ open: number; closed: number; rating: number | null; rated: number }> {
    const [open, closed, rated] = await Promise.all([
      this.prisma.supportTicket.count({ where: { status: 'open' } }),
      this.prisma.supportTicket.count({ where: { status: 'closed' } }),
      this.prisma.supportTicket.aggregate({
        where: { rating: { not: null } },
        _avg: { rating: true },
        _count: { rating: true },
      }),
    ]);
    const avg = rated._avg.rating;
    return { open, closed, rating: avg === null ? null : Math.round(avg * 10) / 10, rated: rated._count.rating };
  }
}

/** Like the users list: digits → phone, text → name. */
function where({ status, q }: TicketFilter): Prisma.SupportTicketWhereInput {
  const digits = q?.replace(/\D/g, '') ?? '';
  const text = q?.trim() ?? '';
  const or: Prisma.UserWhereInput[] = [];
  if (digits) or.push({ phone: { contains: digits } });
  if (text) or.push({ name: { contains: text, mode: 'insensitive' } });
  return { ...(status ? { status } : {}), ...(or.length ? { user: { OR: or } } : {}) };
}
