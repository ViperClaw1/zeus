import { Body, Controller, Delete, Get, Headers, HttpCode, Param, ParseUUIDPipe, Post } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { TopupInputDto } from './dto/topup-input.dto';
import { type SavedCard, type Topup, TopupsService } from './topups.service';

/** Spec wallet-payments: card top-ups and saved cards. Own only: the id comes from the JWT; foreign → 404. */
@Controller('wallet')
@Roles('client')
export class TopupsController {
  constructor(private readonly topups: TopupsService) {}

  @Post('topups')
  create(
    @CurrentUser() user: AuthUser,
    @Headers('idempotency-key') key: string | undefined,
    @Body() body: TopupInputDto,
  ): Promise<Topup> {
    return this.topups.create(user.id, key, body);
  }

  @Get('topups/:topupId')
  get(@CurrentUser() user: AuthUser, @Param('topupId', ParseUUIDPipe) id: string): Promise<Topup> {
    return this.topups.get(user.id, id);
  }

  @Get('cards')
  cards(@CurrentUser() user: AuthUser): Promise<SavedCard[]> {
    return this.topups.cards(user.id);
  }

  @Delete('cards/:cardId')
  @HttpCode(204)
  deleteCard(@CurrentUser() user: AuthUser, @Param('cardId', ParseUUIDPipe) id: string): Promise<void> {
    return this.topups.deleteCard(user.id, id);
  }
}
