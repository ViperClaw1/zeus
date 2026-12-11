import { Body, Controller, Delete, HttpCode, Param, Put } from '@nestjs/common';
import { IsIn, IsString, Length } from 'class-validator';
import { CurrentUser, type AuthUser } from '../auth/auth.decorators';
import { PushService } from './push.service';

/** Mirrors DeviceRegistration in openapi.yaml. */
class DeviceRegistrationDto {
  @IsString() @Length(1, 4096) token!: string;
  @IsIn(['android', 'ios']) platform!: 'android' | 'ios';
}

/** Any role: partners and admins get pushes too (spec notifications). */
@Controller('me/devices')
export class PushController {
  constructor(private readonly push: PushService) {}

  @Put()
  @HttpCode(204)
  register(@CurrentUser() user: AuthUser, @Body() body: DeviceRegistrationDto): Promise<void> {
    return this.push.register(user.id, body.token, body.platform);
  }

  @Delete(':token')
  @HttpCode(204)
  unregister(@CurrentUser() user: AuthUser, @Param('token') token: string): Promise<void> {
    return this.push.unregister(user.id, token);
  }
}
