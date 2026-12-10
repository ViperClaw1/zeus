import { Body, Controller, Get, Headers, HttpCode, Param, ParseUUIDPipe, Post, Query } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { StartSessionDto } from './dto/start-session.dto';
import { type ChargingSession, SessionsService } from './sessions.service';

/** Spec charging-session. A client sees only own sessions; a foreign id is 404. */
@Controller('sessions')
@Roles('client')
export class SessionsController {
  constructor(private readonly sessions: SessionsService) {}

  @Post()
  start(
    @CurrentUser() user: AuthUser,
    @Headers('idempotency-key') key: string | undefined,
    @Body() body: StartSessionDto,
  ): Promise<ChargingSession> {
    return this.sessions.start(user.id, key, body);
  }

  @Get()
  list(@CurrentUser() user: AuthUser, @Query('cursor') cursor?: string) {
    return this.sessions.list(user.id, cursor);
  }

  @Get(':sessionId')
  get(@CurrentUser() user: AuthUser, @Param('sessionId', ParseUUIDPipe) id: string): Promise<ChargingSession> {
    return this.sessions.get(user.id, id);
  }

  @Post(':sessionId/stop')
  @HttpCode(202)
  stop(@CurrentUser() user: AuthUser, @Param('sessionId', ParseUUIDPipe) id: string): Promise<void> {
    return this.sessions.stop(user.id, id);
  }
}
