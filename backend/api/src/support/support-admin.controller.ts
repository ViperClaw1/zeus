import { Controller, Get, HttpStatus, Param, ParseUUIDPipe, Query } from '@nestjs/common';
import { SupportTicketStatus } from '@prisma/client';
import { Roles } from '../auth/auth.decorators';
import { ProblemException } from '../common/problem';
import { type AdminSupportTicket, SupportAdminService } from './support-admin.service';
import type { Page } from './support.service';

const STATUSES: readonly string[] = Object.values(SupportTicketStatus);

/** Spec support-chat «Админка». Messages, photos and closing go through `/support/tickets/*`. */
@Controller('admin/support')
@Roles('admin')
export class SupportAdminController {
  constructor(private readonly support: SupportAdminService) {}

  @Get('tickets')
  list(
    @Query('status') status?: string,
    @Query('q') q?: string,
    @Query('cursor') cursor?: string,
  ): Promise<Page<AdminSupportTicket>> {
    if ((status !== undefined && !STATUSES.includes(status)) || (q?.length ?? 0) > 100) {
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    }
    return this.support.list(
      { ...(status ? { status: status as SupportTicketStatus } : {}), ...(q ? { q } : {}) },
      cursor,
    );
  }

  @Get('tickets/:ticketId')
  get(@Param('ticketId', ParseUUIDPipe) id: string): Promise<AdminSupportTicket> {
    return this.support.get(id);
  }

  @Get('summary')
  summary(): ReturnType<SupportAdminService['summary']> {
    return this.support.summary();
  }
}
