import { JwtService } from '@nestjs/jwt';
import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService } from '../src/infra/infra.module';
import { FakePhotoStorage, PHOTO_STORAGE } from '../src/stations/providers/photo-storage';

const PNG = Buffer.from('89504e470d0a1a0a', 'hex');

describe('station photos (e2e, spec docs/specs/admin-panel.md)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  const storage = new FakePhotoStorage();
  let admin: string;
  let stationId: string;
  const upload = (body: Buffer, type: string, id = stationId) =>
    request(app.getHttpServer())
      .post(`/v1/admin/stations/${id}/photos`)
      .set('Authorization', `Bearer ${admin}`)
      .attach('file', body, { filename: 'p', contentType: type });

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(PHOTO_STORAGE)
      .useValue(storage)
      .compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    await app.init();
    prisma = app.get(PrismaService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users, audit_log CASCADE');
    const adminId = (await prisma.user.create({ data: { phone: '+77005550001', role: 'admin' } })).id;
    admin = await app.get(JwtService).signAsync({ sub: adminId, role: 'admin' });
    stationId = (
      await prisma.station.create({
        data: { number: 1, name: 'S', lat: 43.2, lon: 76.9, ocppId: 'PH-1', pricePerKwh: 1n },
      })
    ).id;
  });

  afterAll(() => app.close());

  it('upload → URL in photos, object stored, audited; delete → gone', async () => {
    const { photos } = (await upload(PNG, 'image/png').expect(201)).body as { photos: string[] };
    expect(photos).toHaveLength(1);
    const key = photos[0]!.replace('fake://', '');
    expect(key).toMatch(new RegExp(`^stations/${stationId}/[0-9a-f-]{36}\\.png$`));
    expect(storage.objects.get(key)).toEqual(PNG);
    expect(await prisma.auditLog.count({ where: { entityId: stationId, action: 'station.photo.add' } })).toBe(1);

    const photoId = key.split('/').pop()!;
    await request(app.getHttpServer())
      .delete(`/v1/admin/stations/${stationId}/photos/${photoId}`)
      .set('Authorization', `Bearer ${admin}`)
      .expect(204);
    expect((await prisma.station.findUniqueOrThrow({ where: { id: stationId } })).photos).toEqual([]);
    expect(storage.objects.size).toBe(0);
  });

  it('rejects wrong type, too big, unknown station and photo', async () => {
    expect((await upload(Buffer.from('x'), 'text/plain').expect(400)).body.code).toBe('unsupported_photo');
    expect((await upload(Buffer.alloc(5 * 1024 * 1024 + 1), 'image/jpeg').expect(413)).body.code).toBe(
      'payload_too_large',
    );
    await upload(PNG, 'image/png', crypto.randomUUID()).expect(404);
    await request(app.getHttpServer())
      .delete(`/v1/admin/stations/${stationId}/photos/nope.png`)
      .set('Authorization', `Bearer ${admin}`)
      .expect(404);
    expect(storage.objects.size).toBe(0);
  });
});
