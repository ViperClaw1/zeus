import { Body, Controller, Headers, Post } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { RefundInputDto } from './dto/refund-input.dto';
import { type Refund, RefundsService } from './refunds.service';

/** Spec wallet-payments «Ручной возврат»: admins only; the accountant sees money, does not move it. */
@Controller('admin/refunds')
@Roles('admin')
export class RefundsController {
  constructor(private readonly refunds: RefundsService) {}

  @Post()
  create(
    @CurrentUser() admin: AuthUser,
    @Headers('idempotency-key') key: string | undefined,
    @Body() body: RefundInputDto,
  ): Promise<Refund> {
    return this.refunds.create(admin.id, key, body);
  }
}
