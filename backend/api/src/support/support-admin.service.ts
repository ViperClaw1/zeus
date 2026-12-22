import { HttpStatus, Injectable } from '@nestjs/common';
import type { Role } from '@prisma/client';
import { isUUID } from 'class-validator';
import { ProblemException } from '../common/problem';
import { type AdminTicketRow, SupportAdminRepository, type TicketFilter } from './support-admin.repository';
import { TICKET_PAGE } from './support.repository';
import { notFound, type Page, type SupportTicket, ticketView } from './support.service';

const SUBJECT = 120;

/** OpenAPI `AdminSupportTicket`. */
export interface AdminSupportTicket extends SupportTicket {
  user: { id: string; phone: string; name: string | null; role: Role };
  subject: string | null;
}

const adminView = ({ user, messages, ...row }: AdminTicketRow): AdminSupportTicket => ({
  ...ticketView(row),
  user,
  subject: messages[0]?.text?.slice(0, SUBJECT) ?? null,
});

/** Spec support-chat «Админка»: the operator's list, a ticket by link, counters. */
@Injectable()
export class SupportAdminService {
  constructor(private readonly repo: SupportAdminRepository) {}

  async list(filter: TicketFilter, cursor?: string): Promise<Page<AdminSupportTicket>> {
    if (cursor !== undefined && !isUUID(cursor))
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    const rows = await this.repo.list(filter, cursor);
    const items = rows.slice(0, TICKET_PAGE).map(adminView);
    return { items, nextCursor: rows.length > TICKET_PAGE ? (items.at(-1)?.id ?? null) : null };
  }

  async get(id: string): Promise<AdminSupportTicket> {
    const row = await this.repo.find(id);
    if (!row) throw notFound();
    return adminView(row);
  }

  summary(): ReturnType<SupportAdminRepository['summary']> {
    return this.repo.summary();
  }
}
