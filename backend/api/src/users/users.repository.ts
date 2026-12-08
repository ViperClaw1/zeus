import { Injectable } from '@nestjs/common';
import { PrismaService } from '../infra/infra.module';

@Injectable()
export class UsersRepository {
  constructor(private readonly prisma: PrismaService) {}

  async delete(id: string): Promise<void> {
    await this.prisma.user.deleteMany({ where: { id } });
  }
}
