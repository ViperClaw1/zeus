import { Injectable } from '@nestjs/common';
import { Prisma, type SupportMessage, type SupportTicket, type SupportTopic } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

export const TICKET_PAGE = 20;
export const MESSAGE_PAGE = 50;

const isUnique = (e: unknown) => e instanceof Prisma.PrismaClientKnownRequestError && e.code === 'P2002';

/** Spec support-chat. `userId` null = the admin: every ticket. */
@Injectable()
export class SupportRepository {
  constructor(private readonly prisma: PrismaService) {}

  /** Open first, then newest; cursor = id of the last row of the previous page. */
  list(userId: string | null, cursor?: string): Promise<SupportTicket[]> {
    return this.prisma.supportTicket.findMany({
      where: userId ? { userId } : {},
      orderBy: [{ status: 'asc' }, { createdAt: 'desc' }, { id: 'desc' }],
      take: TICKET_PAGE + 1,
      ...(cursor ? { cursor: { id: cursor }, skip: 1 } : {}),
    });
  }

  find(userId: string | null, id: string): Promise<SupportTicket | null> {
    return this.prisma.supportTicket.findFirst({ where: userId ? { id, userId } : { id } });
  }

  ownsSession(userId: string, sessionId: string): Promise<boolean> {
    return this.prisma.chargingSession.count({ where: { id: sessionId, userId } }).then((n) => n > 0);
  }

  /** The user's open ticket, or a new one: `created` false → it already existed (the unique `open_user_id`). */
  async open(
    userId: string,
    topic: SupportTopic,
    sessionId: string | null,
  ): Promise<{ ticket: SupportTicket; created: boolean }> {
    const existing = await this.prisma.supportTicket.findUnique({ where: { openUserId: userId } });
    if (existing) return { ticket: existing, created: false };
    try {
      const ticket = await this.prisma.supportTicket.create({
        data: { userId, openUserId: userId, topic, sessionId },
      });
      return { ticket, created: true };
    } catch (e) {
      if (!isUnique(e)) throw e;
      // A parallel request opened it first.
      return {
        ticket: await this.prisma.supportTicket.findUniqueOrThrow({ where: { openUserId: userId } }),
        created: false,
      };
    }
  }

  messages(ticketId: string, cursor?: string): Promise<SupportMessage[]> {
    return this.prisma.supportMessage.findMany({
      where: { ticketId },
      orderBy: [{ createdAt: 'desc' }, { id: 'desc' }],
      take: MESSAGE_PAGE + 1,
      ...(cursor ? { cursor: { id: cursor }, skip: 1 } : {}),
    });
  }

  message(ticketId: string, id: string): Promise<SupportMessage | null> {
    return this.prisma.supportMessage.findFirst({ where: { id, ticketId } });
  }

  byClientId(ticketId: string, clientId: string): Promise<SupportMessage | null> {
    return this.prisma.supportMessage.findUnique({ where: { ticketId_clientId: { ticketId, clientId } } });
  }

  /**
   * Message + `last_message_at` in one transaction. null: the ticket is closed
   * (checked inside, so a close racing the send never leaves a message after it)
   * or the same `clientId` won a race — the caller re-reads by `clientId`.
   */
  async addMessage(
    data: Prisma.SupportMessageUncheckedCreateInput & { ticketId: string },
  ): Promise<SupportMessage | null> {
    try {
      return await this.prisma.$transaction(async (tx) => {
        const now = new Date();
        const { count } = await tx.supportTicket.updateMany({
          where: { id: data.ticketId, status: 'open' },
          data: { lastMessageAt: now },
        });
        return count ? tx.supportMessage.create({ data: { ...data, createdAt: now } }) : null;
      });
    } catch (e) {
      if (isUnique(e)) return null;
      throw e;
    }
  }

  /**
   * New text or deletion of a live message while its ticket is open (checked
   * in the same statement, so a close in between wins); null — nothing changed.
   */
  async change(
    ticketId: string,
    id: string,
    data: Pick<Prisma.SupportMessageUpdateManyMutationInput, 'text' | 'editedAt' | 'photoKey' | 'deletedAt'>,
  ): Promise<SupportMessage | null> {
    const { count } = await this.prisma.supportMessage.updateMany({
      where: { id, ticketId, deletedAt: null, ticket: { status: 'open' } },
      data,
    });
    return count ? this.prisma.supportMessage.findUniqueOrThrow({ where: { id } }) : null;
  }

  /** open → closed + system message; null when it was already closed. */
  close(id: string, text: string): Promise<{ ticket: SupportTicket; message: SupportMessage } | null> {
    return this.prisma.$transaction(async (tx) => {
      const now = new Date();
      const { count } = await tx.supportTicket.updateMany({
        where: { id, status: 'open' },
        data: { status: 'closed', openUserId: null, closedAt: now, lastMessageAt: now },
      });
      if (!count) return null;
      const message = await tx.supportMessage.create({
        data: { ticketId: id, author: 'system', text, createdAt: now },
      });
      return { ticket: await tx.supportTicket.findUniqueOrThrow({ where: { id } }), message };
    });
  }

  rate(id: string, rating: number): Promise<SupportTicket> {
    return this.prisma.supportTicket.update({ where: { id }, data: { rating } });
  }
}
