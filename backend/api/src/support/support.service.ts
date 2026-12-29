import { randomUUID } from 'node:crypto';
import { HttpStatus, Inject, Injectable, Logger, type OnModuleInit } from '@nestjs/common';
import type { SupportMessage as MessageRow, SupportTicket as TicketRow, SupportTopic } from '@prisma/client';
import { isUUID } from 'class-validator';
import type { AuthUser } from '../auth/auth.decorators';
import { ProblemException } from '../common/problem';
import { PushService } from '../push/push.service';
import { RealtimeService, type WsUser } from '../realtime/realtime.service';
import { PHOTO_STORAGE, type PhotoStorage } from '../stations/providers/photo-storage';
import { PHOTO_TYPES, type Upload } from '../stations/station-photos.service';
import { MESSAGE_PAGE, SupportRepository, TICKET_PAGE } from './support.repository';

/** OpenAPI `SupportTicket`. */
export interface SupportTicket {
  id: string;
  status: 'open' | 'closed';
  topic: SupportTopic;
  sessionId: string | null;
  createdAt: string;
  closedAt: string | null;
  lastMessageAt: string | null;
  rating: number | null;
}

/** OpenAPI `SupportMessage`. */
export interface SupportMessage {
  id: string;
  clientId: string | null;
  author: 'user' | 'operator' | 'system';
  text: string | null;
  hasPhoto: boolean;
  createdAt: string;
  editedAt: string | null;
  deletedAt: string | null;
}

export interface Page<T> {
  items: T[];
  nextCursor: string | null;
}

export const ticketView = (r: TicketRow): SupportTicket => ({
  id: r.id,
  status: r.status,
  topic: r.topic,
  sessionId: r.sessionId,
  createdAt: r.createdAt.toISOString(),
  closedAt: r.closedAt?.toISOString() ?? null,
  lastMessageAt: r.lastMessageAt?.toISOString() ?? null,
  rating: r.rating,
});

const messageView = (r: MessageRow): SupportMessage => ({
  id: r.id,
  clientId: r.clientId,
  author: r.author,
  text: r.text,
  hasPhoto: r.photoKey !== null,
  createdAt: r.createdAt.toISOString(),
  editedAt: r.editedAt?.toISOString() ?? null,
  deletedAt: r.deletedAt?.toISOString() ?? null,
});

export const notFound = () => new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
/** Admin sees every ticket; a client or partner only own (rule 3: foreign → 404). */
const scope = (u: { id: string; role: string }) => (u.role === 'admin' ? null : u.id);
const CLOSED_TEXT = 'Диалог завершён';

/** Spec support-chat: one open ticket per user, messages with `clientId` dedup, WS `support:<id>`. */
@Injectable()
export class SupportService implements OnModuleInit {
  private readonly logger = new Logger(SupportService.name);

  constructor(
    private readonly repo: SupportRepository,
    private readonly realtime: RealtimeService,
    private readonly push: PushService,
    @Inject(PHOTO_STORAGE) private readonly storage: PhotoStorage,
  ) {}

  /** `/v1/ws/support/{id}`: the owner and admins; `typing` from either goes to the channel. */
  onModuleInit(): void {
    this.realtime.route({
      path: /^\/v1\/ws\/support\/([0-9a-f-]{36})$/,
      channel: (m) => `support:${m[1]}`,
      allow: async (user, m) =>
        ['client', 'partner', 'admin'].includes(user.role) &&
        (await this.repo.find(scope({ id: user.sub, role: user.role }), m[1]!)) !== null,
      // ponytail: no server-side throttle; the app sends at most one per 3 s, maxPayload caps the size.
      onMessage: (user: WsUser, m, msg) => {
        if (msg.type !== 'typing') return;
        const author = user.role === 'admin' ? 'operator' : 'user';
        void this.publish(m[1]!, { type: 'typing', author });
      },
    });
  }

  async list(user: AuthUser, cursor?: string): Promise<Page<SupportTicket>> {
    if (cursor !== undefined && !isUUID(cursor))
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const rows = await this.repo.list(scope(user), cursor);
    const items = rows.slice(0, TICKET_PAGE).map(ticketView);
    return { items, nextCursor: rows.length > TICKET_PAGE ? (items.at(-1)?.id ?? null) : null };
  }

  async get(user: AuthUser, id: string): Promise<SupportTicket> {
    return ticketView(await this.ticket(user, id));
  }

  /** `created` false → the user's already open ticket (200). */
  async open(
    user: AuthUser,
    input: { topic?: SupportTopic; sessionId?: string },
  ): Promise<{ ticket: SupportTicket; created: boolean }> {
    if (input.sessionId && !(await this.repo.ownsSession(user.id, input.sessionId))) throw notFound();
    const { ticket, created } = await this.repo.open(user.id, input.topic ?? 'other', input.sessionId ?? null);
    return { ticket: ticketView(ticket), created };
  }

  async messages(user: AuthUser, ticketId: string, cursor?: string): Promise<Page<SupportMessage>> {
    if (cursor !== undefined && !isUUID(cursor))
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    await this.ticket(user, ticketId);
    const rows = await this.repo.messages(ticketId, cursor);
    const items = rows.slice(0, MESSAGE_PAGE).map(messageView);
    return { items, nextCursor: rows.length > MESSAGE_PAGE ? (items.at(-1)?.id ?? null) : null };
  }

  /** A retry with the same `clientId` returns the first message, even after the ticket closed. */
  async send(
    user: AuthUser,
    ticketId: string,
    input: { clientId: string; text?: string },
    photo: Upload | undefined,
  ): Promise<SupportMessage> {
    const ticket = await this.ticket(user, ticketId);
    const sent = await this.repo.byClientId(ticketId, input.clientId);
    if (sent) return messageView(sent);
    if (!input.text && !photo) throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const photoKey = await this.upload(ticket, photo);
    const row = await this.repo
      .addMessage({
        ticketId,
        author: user.role === 'admin' ? 'operator' : 'user',
        clientId: input.clientId,
        text: input.text ?? null,
        photoKey,
      })
      .catch(async (e: unknown) => {
        await this.dropPhoto(photoKey);
        throw e;
      });
    if (!row) {
      await this.dropPhoto(photoKey);
      const raced = await this.repo.byClientId(ticketId, input.clientId);
      if (raced) return messageView(raced);
      throw new ProblemException(HttpStatus.CONFLICT, 'ticket_closed');
    }
    const message = messageView(row);
    await this.publish(ticketId, { type: 'message.created', message });
    // Spec notifications: the owner learns about an operator reply even with the app closed. Best effort.
    if (row.author === 'operator')
      await this.push
        .notify(ticket.userId, { kind: 'support_reply', ticketId }, `support.${row.id}`)
        .catch((e: unknown) => this.logger.warn(e));
    return message;
  }

  async photo(user: AuthUser, ticketId: string, messageId: string): Promise<{ body: Buffer; type: string }> {
    await this.ticket(user, ticketId);
    const key = (await this.repo.message(ticketId, messageId))?.photoKey;
    const body = key ? await this.storage.get(key) : null;
    if (!key || !body) throw notFound();
    const ext = key.slice(key.lastIndexOf('.') + 1);
    const type = Object.entries(PHOTO_TYPES).find(([, e]) => e === ext)?.[0] ?? 'application/octet-stream';
    return { body, type };
  }

  /** Own text-only message of an open ticket; `editedAt` set, the channel told. */
  async edit(user: AuthUser, ticketId: string, messageId: string, text: string): Promise<SupportMessage> {
    const row = await this.own(user, ticketId, messageId);
    if (row.deletedAt || row.photoKey) throw new ProblemException(HttpStatus.CONFLICT, 'not_editable');
    const edited = await this.repo.change(ticketId, messageId, { text, editedAt: new Date() });
    if (!edited) throw await this.changeFailed(ticketId, messageId);
    return this.updated(ticketId, edited);
  }

  /** Text and photo go (the object too), the message stays as «удалено»; a repeat answers the same. */
  async delete(user: AuthUser, ticketId: string, messageId: string): Promise<SupportMessage> {
    const row = await this.own(user, ticketId, messageId);
    if (row.deletedAt) return messageView(row);
    const deleted = await this.repo.change(ticketId, messageId, { text: null, photoKey: null, deletedAt: new Date() });
    if (!deleted) {
      const now = await this.repo.message(ticketId, messageId);
      if (now?.deletedAt) return messageView(now); // a parallel delete won
      throw await this.changeFailed(ticketId, messageId);
    }
    await this.dropPhoto(row.photoKey);
    return this.updated(ticketId, deleted);
  }

  /** The message of a ticket the user sees, written in the user's role; else 404. */
  private async own(user: AuthUser, ticketId: string, messageId: string): Promise<MessageRow> {
    const ticket = await this.ticket(user, ticketId);
    const row = await this.repo.message(ticketId, messageId);
    if (!row || row.author !== (user.role === 'admin' ? 'operator' : 'user')) throw notFound();
    if (ticket.status === 'closed') throw new ProblemException(HttpStatus.CONFLICT, 'ticket_closed');
    return row;
  }

  /** Why a conditional change did nothing: the ticket closed or the message was deleted meanwhile. */
  private async changeFailed(ticketId: string, messageId: string): Promise<ProblemException> {
    const deleted = (await this.repo.message(ticketId, messageId))?.deletedAt;
    return new ProblemException(HttpStatus.CONFLICT, deleted ? 'not_editable' : 'ticket_closed');
  }

  private async updated(ticketId: string, row: MessageRow): Promise<SupportMessage> {
    const message = messageView(row);
    await this.publish(ticketId, { type: 'message.updated', message });
    return message;
  }

  /** Already closed → the same ticket, nothing new in the conversation. */
  async close(user: AuthUser, id: string): Promise<SupportTicket> {
    const ticket = await this.ticket(user, id);
    const done = await this.repo.close(id, CLOSED_TEXT);
    if (!done) return ticketView((await this.repo.find(null, id)) ?? ticket);
    const view = ticketView(done.ticket);
    await this.publish(id, { type: 'message.created', message: messageView(done.message) });
    await this.publish(id, { type: 'ticket.updated', ticket: view });
    return view;
  }

  async rate(user: AuthUser, id: string, rating: number): Promise<SupportTicket> {
    const ticket = await this.ticket(user, id);
    if (ticket.status !== 'closed') throw new ProblemException(HttpStatus.CONFLICT, 'ticket_open');
    const view = ticketView(await this.repo.rate(id, rating));
    await this.publish(id, { type: 'ticket.updated', ticket: view });
    return view;
  }

  private async ticket(user: AuthUser, id: string): Promise<TicketRow> {
    const row = await this.repo.find(scope(user), id);
    if (!row) throw notFound();
    return row;
  }

  /** Realtime is best effort: the REST answer stands, the app re-reads after a reconnect. */
  private async publish(ticketId: string, msg: { type: string; [k: string]: unknown }): Promise<void> {
    await this.realtime.publish(`support:${ticketId}`, msg).catch((e: unknown) => this.logger.warn(e));
  }

  /** Checks the type and that the ticket is open, then stores the photo; its key, or null without one. */
  private async upload(ticket: TicketRow, photo: Upload | undefined): Promise<string | null> {
    const ext = photo && PHOTO_TYPES[photo.mimetype as keyof typeof PHOTO_TYPES];
    if (photo && !ext) throw new ProblemException(HttpStatus.BAD_REQUEST, 'unsupported_photo');
    if (ticket.status === 'closed') throw new ProblemException(HttpStatus.CONFLICT, 'ticket_closed');
    if (!photo) return null;
    const key = `support/${ticket.id}/${randomUUID()}.${ext}`;
    await this.storage.put(key, photo.buffer, photo.mimetype);
    return key;
  }

  private async dropPhoto(key: string | null): Promise<void> {
    if (key) await this.storage.delete(key).catch(() => undefined); // no orphan object
  }
}
