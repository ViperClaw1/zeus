import { Controller, Get, ParseUUIDPipe, Query, StreamableFile } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { PartnerReportService } from './partner-report.service';

const XLSX = 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
const file = (body: Uint8Array, from?: string, to?: string) =>
  new StreamableFile(body, { type: XLSX, disposition: `attachment; filename="zeus-report-${from}-${to}.xlsx"` });

/** Rule 3: only the partner's own stations; the id comes from the JWT. */
@Controller('partner/reports.xlsx')
@Roles('partner')
export class PartnerReportController {
  constructor(private readonly report: PartnerReportService) {}

  @Get()
  async get(
    @CurrentUser() partner: AuthUser,
    @Query('from') from?: string,
    @Query('to') to?: string,
    @Query('stationId', new ParseUUIDPipe({ optional: true })) stationId?: string,
  ): Promise<StreamableFile> {
    return file(await this.report.build(partner.id, { from, to, stationId }), from, to);
  }
}

/** The whole network: every station, every partner's closed months. */
@Controller('admin/reports.xlsx')
@Roles('admin', 'accountant')
export class AdminReportController {
  constructor(private readonly report: PartnerReportService) {}

  @Get()
  async get(
    @Query('from') from?: string,
    @Query('to') to?: string,
    @Query('stationId', new ParseUUIDPipe({ optional: true })) stationId?: string,
  ): Promise<StreamableFile> {
    return file(await this.report.build(null, { from, to, stationId }), from, to);
  }
}
