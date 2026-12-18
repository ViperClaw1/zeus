import { Module } from '@nestjs/common';
import { AdminModule } from '../admin/admin.module';
import { UsersController } from './users.controller';
import { UsersRepository } from './users.repository';
import { UsersService } from './users.service';

@Module({ imports: [AdminModule], controllers: [UsersController], providers: [UsersService, UsersRepository] })
export class UsersModule {}
