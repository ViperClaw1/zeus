import { HttpStatus } from '@nestjs/common';
import { ProblemException } from '../common/problem';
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
  pricePerKwh: 12_000n,
  idleFeePerMinute: null,
  photos: [],
  partnerId: null,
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
    },
    {
      id: 'c2',
      stationId: 's1',
      ocppConnectorId: 2,
      type: 'TYPE2',
      currentType: 'AC',
      powerKw: 22,
      status: 'occupied',
    },
  ],
  ...over,
});

function service(rows: StationRow[]): StationsService {
  const repo = {
    list: () => Promise.resolve(rows),
    find: (id: string) => Promise.resolve(rows.find((r) => r.id === id) ?? null),
  } as unknown as StationsRepository;
  return new StationsService(repo);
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
  });

  it('offline station: nothing free, connectors offline', async () => {
    const svc = service([row({ online: false })]);
    expect((await svc.list())[0]?.availableConnectors).toBe(0);
    const station = await svc.get('s1');
    expect(station.connectors.map((c) => c.status)).toEqual(['offline', 'offline']);
  });

  it('card: tariff in tiyn as integer, no idle fee when unset', async () => {
    const station = await service([row()]).get('s1');
    expect(station.tariff).toEqual({ pricePerKwh: 12_000 });
  });

  it('unknown id → 404 not_found', async () => {
    await expect(service([]).get('nope')).rejects.toMatchObject(
      new ProblemException(HttpStatus.NOT_FOUND, 'not_found'),
    );
  });
});
