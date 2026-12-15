import { HttpStatus } from '@nestjs/common';
import { ProblemException } from '../common/problem';
import type Redis from 'ioredis';
import type { StationRow, StationsRepository } from './stations.repository';
import { StationsService } from './stations.service';

const row = (over: Partial<StationRow> = {}): StationRow => ({
  id: 's1',
  number: 24,
  name: 'Манаса',
  address: 'пр. Манаса, 101',
  lat: 43.23,
  lon: 76.9,
  ocppId: 'SIM-1',
  online: true,
  offlineSince: null,
  enabled: true,
  pricePerKwh: 12_000n,
  idleFeePerMinute: null,
  photos: [],
  hasBarrier: false,
  barrierPhones: [],
  partnerId: null,
  partnerRateBp: null,
  createdAt: new Date(0),
  connectors: [
    {
      id: 'c1',
      stationId: 's1',
      ocppConnectorId: 1,
      type: 'CCS2',
      currentType: 'DC',
      powerKw: 60,
      status: 'available',
      statusAt: new Date(0),
    },
    {
      id: 'c2',
      stationId: 's1',
      ocppConnectorId: 2,
      type: 'TYPE2',
      currentType: 'AC',
      powerKw: 22,
      status: 'occupied',
      statusAt: new Date(0),
    },
  ],
  ...over,
});

function service(rows: StationRow[], csmsAlive = true): StationsService {
  const repo = {
    list: () => Promise.resolve(rows),
    find: (id: string) => Promise.resolve(rows.find((r) => r.id === id) ?? null),
  } as unknown as StationsRepository;
  const redis = { exists: () => Promise.resolve(csmsAlive ? 1 : 0) } as unknown as Redis;
  return new StationsService(repo, redis);
}

describe('StationsService', () => {
  it('summary: number label, max power, free connectors', async () => {
    const [s] = await service([row()]).list();
    expect(s).toMatchObject({
      number: 'ZEUS #24',
      maxPowerKw: 60,
      availableConnectors: 1,
      totalConnectors: 2,
    });
    // The map filters need type, power, AC/DC and live status per connector.
    expect(s?.connectors[0]).toMatchObject({ type: 'CCS2', currentType: 'DC', powerKw: 60, status: 'available' });
  });

  it('offline station: nothing free, connectors offline', async () => {
    const svc = service([row({ online: false })]);
    expect((await svc.list())[0]).toMatchObject({ availableConnectors: 0, connectors: [{ status: 'offline' }, {}] });
    const station = await svc.get('s1');
    expect(station.connectors.map((c) => c.status)).toEqual(['offline', 'offline']);
  });

  it('disabled in the admin panel: online but nothing free, connectors unavailable', async () => {
    const s = (await service([row({ enabled: false })]).list())[0];
    expect(s).toMatchObject({ online: true, enabled: false, availableConnectors: 0 });
    expect(s?.connectors.map((c) => c.status)).toEqual(['unavailable', 'unavailable']);
  });

  it('CSMS silent > 2 min (no csms:alive) → every station offline', async () => {
    const svc = service([row()], false);
    expect((await svc.list())[0]).toMatchObject({ online: false, availableConnectors: 0 });
    expect((await svc.get('s1')).connectors.every((c) => c.status === 'offline')).toBe(true);
  });

  it('card: tariff in tiyn as integer, no idle fee when unset', async () => {
    const station = await service([row()]).get('s1');
    expect(station.tariff).toEqual({ pricePerKwh: 12_000 });
  });

  it('card: barrierPhones null without a barrier, [] while the number is unknown', async () => {
    const get = async (over: Partial<StationRow>) => (await service([row(over)]).get('s1')).barrierPhones;
    expect(await get({})).toBeNull();
    expect(await get({ hasBarrier: true })).toEqual([]);
    expect(await get({ hasBarrier: true, barrierPhones: ['+77001234567'] })).toEqual(['+77001234567']);
    // Phones left after the barrier was switched off are not shown.
    expect(await get({ barrierPhones: ['+77001234567'] })).toBeNull();
  });

  it('unknown id → 404 not_found', async () => {
    await expect(service([]).get('nope')).rejects.toMatchObject(
      new ProblemException(HttpStatus.NOT_FOUND, 'not_found'),
    );
  });
});
