import { Body, Controller, Delete, Get, HttpCode, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { OpexInputDto } from './dto/opex-input.dto';
import { PartnerAccrualsService, type StationMonth } from './partner-accruals.service';

/** Spec partner-mode «Расчёт выплат партнёру»: the admin or the accountant enters opex and closes the month. */
@Controller('admin/stations/:stationId/months/:month')
@Roles('admin', 'accountant')
export class AdminStationMonthsController {
  constructor(private readonly accruals: PartnerAccrualsService) {}

  @Get()
  get(@Param('stationId', ParseUUIDPipe) id: string, @Param('month') month: string): Promise<StationMonth> {
    return this.accruals.get(id, month);
  }

  @Post('opex')
  addOpex(
    @CurrentUser() admin: AuthUser,
    @Param('stationId', ParseUUIDPipe) id: string,
    @Param('month') month: string,
    @Body() body: OpexInputDto,
  ): Promise<StationMonth> {
    return this.accruals.addOpex(admin.id, id, month, body);
  }

  @Delete('opex/:opexId')
  deleteOpex(
    @CurrentUser() admin: AuthUser,
    @Param('stationId', ParseUUIDPipe) id: string,
    @Param('month') month: string,
    @Param('opexId', ParseUUIDPipe) opexId: string,
  ): Promise<StationMonth> {
    return this.accruals.deleteOpex(admin.id, id, month, opexId);
  }

  @Post('close')
  @HttpCode(200)
  close(
    @CurrentUser() admin: AuthUser,
    @Param('stationId', ParseUUIDPipe) id: string,
    @Param('month') month: string,
  ): Promise<StationMonth> {
    return this.accruals.close(admin.id, id, month);
  }
}

/** Rule 3: only the partner's own accruals; the id comes from the JWT. */
@Controller('partner/accruals')
@Roles('partner')
export class PartnerAccrualsController {
  constructor(private readonly accruals: PartnerAccrualsService) {}

  @Get()
  list(@CurrentUser() partner: AuthUser): Promise<StationMonth[]> {
    return this.accruals.listForPartner(partner.id);
  }
}
