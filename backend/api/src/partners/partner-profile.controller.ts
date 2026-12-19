import { Body, Controller, Get, Param, ParseUUIDPipe, Put } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { PartnerProfileInputDto } from './dto/partner-profile-input.dto';
import { PartnerProfileService, type PartnerProfile } from './partner-profile.service';

/**
 * Spec partner-mode «Профиль»: details change only through ZEUS support, i.e. the admin.
 * The accountant only reads them: whoever records payouts must not change the bank account.
 */
@Controller('admin/partners/:partnerId/profile')
@Roles('admin')
export class AdminPartnerProfileController {
  constructor(private readonly profiles: PartnerProfileService) {}

  @Get()
  @Roles('admin', 'accountant')
  get(@Param('partnerId', ParseUUIDPipe) partnerId: string): Promise<PartnerProfile> {
    return this.profiles.forAdmin(partnerId);
  }

  @Put()
  update(
    @CurrentUser() admin: AuthUser,
    @Param('partnerId', ParseUUIDPipe) partnerId: string,
    @Body() body: PartnerProfileInputDto,
  ): Promise<PartnerProfile> {
    return this.profiles.update(admin.id, partnerId, body);
  }
}

/** Rule 3: only the partner's own profile; the id comes from the JWT. */
@Controller('partner/profile')
@Roles('partner')
export class PartnerProfileController {
  constructor(private readonly profiles: PartnerProfileService) {}

  @Get()
  get(@CurrentUser() partner: AuthUser): Promise<PartnerProfile> {
    return this.profiles.forPartner(partner.id);
  }
}
