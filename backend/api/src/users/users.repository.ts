import { Injectable } from '@nestjs/common';
import { PrismaService } from '../infra/infra.module';

@Injectable()
export class UsersRepository {
  constructor(private readonly prisma: PrismaService) {}

  findById(id: string): Promise<{ id: string; phone: string; role: string } | null> {
    return this.prisma.user.findUnique({ where: { id }, select: { id: true, phone: true, role: true } });
  }

  async delete(id: string): Promise<void> {
    await this.prisma.user.deleteMany({ where: { id } });
  }
}
