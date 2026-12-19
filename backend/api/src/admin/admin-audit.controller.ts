import { Controller, Get, HttpStatus, Query } from '@nestjs/common';
import { isUUID } from 'class-validator';
import { Roles } from '../auth/auth.decorators';
import { ProblemException } from '../common/problem';
import { statsRange } from '../stats/period';
import { AdminAuditService, type AuditPage } from './admin-audit.service';

const ACTION = /^[a-z]+(\.[a-z]+)*$/;

function invalid(): never {
  throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
}

const uuid = (raw: string | undefined) => (raw === undefined || isUUID(raw) ? raw : invalid());
const day = (raw: string | undefined) => (raw === undefined ? undefined : (statsRange('day', raw) ?? invalid()));

/** Spec admin-panel «Журнал аудита». Read-only: records are written with the change they describe. */
@Controller('admin/audit')
@Roles('admin')
export class AdminAuditController {
  constructor(private readonly audit: AdminAuditService) {}

  /** Dates are Almaty calendar days, both inclusive. */
  @Get()
  list(
    @Query('action') action?: string,
    @Query('actorId') actorId?: string,
    @Query('entityId') entityId?: string,
    @Query('from') from?: string,
    @Query('to') to?: string,
    @Query('cursor') cursor?: string,
  ): Promise<AuditPage> {
    if (action !== undefined && !ACTION.test(action)) invalid();
    const filter = {
      action,
      actorId: uuid(actorId),
      entityId: uuid(entityId),
      from: day(from)?.from,
      before: day(to)?.to,
    };
    return this.audit.list(filter, uuid(cursor));
  }
}
