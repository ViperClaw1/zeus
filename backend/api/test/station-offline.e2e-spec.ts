import type { NestExpressApplication } from '@nestjs/platform-express';
import { Test } from '@nestjs/testing';
import type Redis from 'ioredis';
import { AppModule } from '../src/app.module';
import { configureApp } from '../src/app.setup';
import { PrismaService, REDIS } from '../src/infra/infra.module';
import { FakePushProvider, PushProvider } from '../src/push/providers/push.provider';
import { CSMS_ALIVE_KEY } from '../src/stations/station-events';
import { StationOfflineService } from '../src/stations/station-offline.service';

/** Spec notifications «Станция офлайн > 5 мин»: one push per outage, to the owning partner only. */
describe('station offline push (e2e)', () => {
  let app: NestExpressApplication;
  let prisma: PrismaService;
  let redis: Redis;
  let fake: FakePushProvider;
  let service: StationOfflineService;
  let number = 300;
  const minutesAgo = (m: number) => new Date(Date.now() - m * 60_000);
  const station = (partnerId: string | null, online: boolean, offlineSince: Date | null, enabled = true) =>
    prisma.station.create({
      data: {
        number: number++,
        name: 'S',
        lat: 43.2,
        lon: 76.9,
        ocppId: `OFF-${number}`,
        pricePerKwh: 10_000n,
        online,
        enabled,
        offlineSince,
        ...(partnerId ? { partnerId, partnerRateBp: 7000 } : {}),
      },
    });
  const sent = async (count: number) => {
    for (let i = 0; i < 50 && fake.sent.length < count; i++) await new Promise((r) => setTimeout(r, 100));
    await new Promise((r) => setTimeout(r, 300)); // a duplicate would show up here
    return fake.sent.map((s) => `${s.msg.kind}:${s.msg.stationId ?? ''}@${s.token}`).sort();
  };

  beforeAll(async () => {
    const moduleRef = await Test.createTestingModule({ imports: [AppModule] }).compile();
    app = moduleRef.createNestApplication<NestExpressApplication>({ logger: false });
    configureApp(app);
    redis = moduleRef.get(REDIS);
    await redis.flushdb();
    await app.init();
    prisma = app.get(PrismaService);
    fake = app.get(PushProvider) as FakePushProvider;
    service = app.get(StationOfflineService);
    await prisma.$executeRawUnsafe('TRUNCATE stations, users CASCADE');
  });

  afterAll(() => app.close());

  it('owner gets one push per outage; fresh drops, online, disabled and foreign stations do not push', async () => {
    const owner = await prisma.user.create({ data: { phone: '+77005570001', role: 'partner' } });
    const other = await prisma.user.create({ data: { phone: '+77005570002', role: 'partner' } });
    await prisma.device.create({ data: { userId: owner.id, token: 'OWNER:phone', platform: 'android' } });
    await prisma.device.create({ data: { userId: other.id, token: 'OTHER:phone', platform: 'android' } });
    const down = await station(owner.id, false, minutesAgo(6));
    await station(owner.id, false, minutesAgo(2)); // blinking link: not yet
    await station(owner.id, true, null);
    await station(owner.id, false, minutesAgo(30), false); // disabled by the admin
    await station(owner.id, false, minutesAgo(3 * 24 * 60)); // dead for days: not pushed again
    await station(null, false, minutesAgo(10)); // ZEUS's own station: no partner
    await station(other.id, false, minutesAgo(1));

    // Adapter down: online flags say nothing.
    expect(await service.notify()).toBe(0);

    await redis.set(CSMS_ALIVE_KEY, '1', 'EX', 120);
    expect(await service.notify()).toBe(1);
    expect(await service.notify()).toBe(1); // the next sweep: dropped by the eventId
    expect(await sent(1)).toEqual([`station_offline:${down.id}@OWNER:phone`]);

    // Reconnect and a new outage → a new push.
    await prisma.station.update({ where: { id: down.id }, data: { offlineSince: minutesAgo(5.5) } });
    await service.notify();
    expect(await sent(2)).toEqual([`station_offline:${down.id}@OWNER:phone`, `station_offline:${down.id}@OWNER:phone`]);
  });
});
