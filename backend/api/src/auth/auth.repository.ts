import { Injectable } from '@nestjs/common';
import { Role } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

@Injectable()
export class AuthRepository {
  constructor(private readonly prisma: PrismaService) {}

  findUser(phone: string, role: Role) {
    return this.prisma.user.findUnique({ where: { phone_role: { phone, role } } });
  }

  /** First successful client login creates the account (spec auth). */
  upsertClient(phone: string) {
    const where = { phone_role: { phone, role: Role.client } };
    return this.prisma.user.upsert({ where, create: where.phone_role, update: {} });
  }

  createRefreshToken(data: { userId: string; tokenHash: string; familyId: string; expiresAt: Date }) {
    return this.prisma.refreshToken.create({ data });
  }

  findRefreshToken(tokenHash: string) {
    return this.prisma.refreshToken.findUnique({ where: { tokenHash }, include: { user: true } });
  }

  /** Atomic: `false` if someone else revoked it first (concurrent reuse). */
  async revokeRefreshToken(id: string): Promise<boolean> {
    const { count } = await this.prisma.refreshToken.updateMany({
      where: { id, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    return count === 1;
  }

  revokeFamily(familyId: string) {
    return this.prisma.refreshToken.updateMany({
      where: { familyId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }

  revokeByHash(tokenHash: string) {
    return this.prisma.refreshToken.updateMany({
      where: { tokenHash, revokedAt: null },
      data: { revokedAt: new Date() },
    });
  }
}
