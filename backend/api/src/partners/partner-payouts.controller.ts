import { Body, Controller, Get, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { PayoutInputDto } from './dto/payout-input.dto';
import { PartnerPayoutsService, type PartnerPayouts } from './partner-payouts.service';

/** Spec partner-mode: the admin or the accountant records transfers made by the bank. */
@Controller('admin/partners/:partnerId/payouts')
@Roles('admin', 'accountant')
export class AdminPartnerPayoutsController {
  constructor(private readonly payouts: PartnerPayoutsService) {}

  @Get()
  list(@Param('partnerId', ParseUUIDPipe) partnerId: string): Promise<PartnerPayouts> {
    return this.payouts.listForAdmin(partnerId);
  }

  @Post()
  record(
    @CurrentUser() admin: AuthUser,
    @Param('partnerId', ParseUUIDPipe) partnerId: string,
    @Body() body: PayoutInputDto,
  ): Promise<PartnerPayouts> {
    return this.payouts.record(admin.id, partnerId, body);
  }
}

/** Rule 3: only the partner's own payouts; the id comes from the JWT. */
@Controller('partner/payouts')
@Roles('partner')
export class PartnerPayoutsController {
  constructor(private readonly payouts: PartnerPayoutsService) {}

  @Get()
  list(@CurrentUser() partner: AuthUser): Promise<PartnerPayouts> {
    return this.payouts.list(partner.id);
  }
}
