import { Controller, Delete, HttpCode } from '@nestjs/common';
import { CurrentUser, Roles, type AuthUser } from '../auth/auth.decorators';
import { UsersService } from './users.service';

@Controller('me')
export class UsersController {
  constructor(private readonly users: UsersService) {}

  @Delete()
  @HttpCode(204)
  @Roles('client')
  deleteMe(@CurrentUser() user: AuthUser): Promise<void> {
    return this.users.deleteMe(user.id);
  }
}
