import {
  Body,
  Controller,
  Delete,
  Get,
  HttpCode,
  HttpStatus,
  Param,
  ParseUUIDPipe,
  Post,
  Put,
  Query,
} from '@nestjs/common';
import { Role } from '@prisma/client';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { ProblemException } from '../common/problem';
import type { SessionPage } from '../sessions/sessions.service';
import { AdminUsersService, type AdminUser, type AdminUserCard, type AdminUserPage } from './admin-users.service';
import { AdminUserInputDto, AdminUserUpdateDto } from './dto/admin-user.dto';

const ROLES: readonly string[] = Object.values(Role);

/** `undefined` → fallback; anything but an integer in [min, max] → 400. */
function int(raw: string | undefined, fallback: number, min: number, max: number): number {
  if (raw === undefined) return fallback;
  const n = Number(raw);
  if (!Number.isInteger(n) || n < min || n > max || !/^\d+$/.test(raw)) {
    throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
  }
  return n;
}

/** Spec admin-panel «Пользователи». Admins only: the accountant sees finances, not accounts. */
@Controller('admin/users')
@Roles('admin')
export class AdminUsersController {
  constructor(private readonly users: AdminUsersService) {}

  @Get()
  list(
    @Query('role') role?: string,
    @Query('q') q?: string,
    @Query('offset') offset?: string,
    @Query('limit') limit?: string,
  ): Promise<AdminUserPage> {
    if ((role !== undefined && !ROLES.includes(role)) || (q?.length ?? 0) > 100) {
      throw new ProblemException(HttpStatus.BAD_REQUEST, 'validation_failed');
    }
    const filter = { ...(role ? { role: role as Role } : {}), ...(q ? { q } : {}) };
    return this.users.list(filter, int(offset, 0, 0, 1_000_000), int(limit, 20, 1, 100));
  }

  @Post()
  create(@CurrentUser() admin: AuthUser, @Body() body: AdminUserInputDto): Promise<AdminUser> {
    return this.users.create(admin.id, body);
  }

  @Get(':userId')
  card(@Param('userId', ParseUUIDPipe) id: string): Promise<AdminUserCard> {
    return this.users.card(id);
  }

  @Put(':userId')
  update(
    @CurrentUser() admin: AuthUser,
    @Param('userId', ParseUUIDPipe) id: string,
    @Body() body: AdminUserUpdateDto,
  ): Promise<AdminUser> {
    return this.users.update(admin.id, id, body);
  }

  @Delete(':userId')
  @HttpCode(204)
  delete(@CurrentUser() admin: AuthUser, @Param('userId', ParseUUIDPipe) id: string): Promise<void> {
    return this.users.delete(admin.id, id);
  }

  @Get(':userId/sessions')
  sessions(@Param('userId', ParseUUIDPipe) id: string, @Query('cursor') cursor?: string): Promise<SessionPage> {
    return this.users.sessionsOf(id, cursor);
  }
}
