import { Injectable } from '@nestjs/common';
import type { Camera } from '@prisma/client';
import { PrismaService } from '../infra/infra.module';

@Injectable()
export class CamerasRepository {
  constructor(private readonly prisma: PrismaService) {}

  list(): Promise<Camera[]> {
    return this.prisma.camera.findMany({ orderBy: [{ station: { number: 'asc' } }, { name: 'asc' }, { id: 'asc' }] });
  }

  async exists(id: string): Promise<boolean> {
    return (await this.prisma.camera.count({ where: { id } })) > 0;
  }
}
