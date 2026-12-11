import { Injectable } from '@nestjs/common';
import type { DevicePlatform } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

@Injectable()
export class PushRepository {
  constructor(private readonly prisma: PrismaService) {}

  /** Same token again → touched; a token of another account moves to this one. */
  async register(userId: string, token: string, platform: DevicePlatform): Promise<void> {
    await this.prisma.device.upsert({
      where: { token },
      create: { token, userId, platform },
      update: { userId, platform },
    });
  }

  /** Own tokens only: a foreign or unknown token is a no-op. */
  async unregister(userId: string, token: string): Promise<void> {
    await this.prisma.device.deleteMany({ where: { token, userId } });
  }

  async drop(token: string): Promise<void> {
    await this.prisma.device.deleteMany({ where: { token } });
  }

  async tokens(userId: string): Promise<string[]> {
    const rows = await this.prisma.device.findMany({ where: { userId }, select: { token: true } });
    return rows.map((r) => r.token);
  }
}
