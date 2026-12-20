import { Prisma } from '@prisma/client';
import type { OcppCommands } from '../sessions/ocpp-commands';
import type { AdminStationsRepository } from './admin-stations.repository';
import { AdminStationsService } from './admin-stations.service';
import type { StationInputDto } from './dto/station-input.dto';
import type { StationsRepository } from './stations.repository';
import type { StationsService } from './stations.service';

const connector = { ocppConnectorId: 1, type: 'CCS2', currentType: 'DC', powerKw: 60 } as const;
const input = (over: Partial<StationInputDto> = {}) =>
  ({
    stationNo: 1,
    name: 'S',
    lat: 0,
    lon: 0,
    ocppId: 'S',
    tariff: { pricePerKwh: 1 },
    connectors: [connector],
    ...over,
  }) as StationInputDto;

function service(repo: Partial<AdminStationsRepository>, commands = {} as OcppCommands): AdminStationsService {
  return new AdminStationsService(
    { isPartner: () => Promise.resolve(true), ...repo } as AdminStationsRepository,
    {} as StationsRepository,
    {} as StationsService,
    commands,
  );
}

describe('AdminStationsService', () => {
  it('duplicate ocppConnectorId → duplicate_connector, nothing written', async () => {
    const create = jest.fn();
    await expect(service({ create }).create('a', input({ connectors: [connector, connector] }))).rejects.toMatchObject({
      code: 'duplicate_connector',
    });
    expect(create).not.toHaveBeenCalled();
  });

  it('partnerId of a non-partner → partner_not_found', async () => {
    const svc = service({ isPartner: () => Promise.resolve(false) });
    await expect(svc.create('a', input({ partnerId: 'p', partnerRateBp: 7000 }))).rejects.toMatchObject({
      code: 'partner_not_found',
    });
  });

  it('rate set iff partner → otherwise partner_rate_mismatch', async () => {
    const svc = service({ isPartner: () => Promise.resolve(true) });
    for (const bad of [{ partnerId: 'p' }, { partnerId: null, partnerRateBp: 7000 }]) {
      await expect(svc.create('a', input(bad))).rejects.toMatchObject({ code: 'partner_rate_mismatch' });
    }
  });

  it('Redis down → the station is saved, not an error', async () => {
    const resendState = jest.fn().mockRejectedValue(new Error('redis down'));
    const svc = service({ create: () => Promise.resolve({ ocppId: 'S' } as never) }, {
      resendState,
    } as unknown as OcppCommands);
    jest.spyOn(svc as never, 'one').mockResolvedValue({ id: 'id' } as never);
    await expect(svc.create('a', input())).resolves.toEqual({ id: 'id' });
    expect(resendState).toHaveBeenCalledWith('S');
  });

  it('unique violation → 409 station_exists; unknown id on update → 404', async () => {
    const p2002 = new Prisma.PrismaClientKnownRequestError('dup', { code: 'P2002', clientVersion: 'x' });
    await expect(service({ create: () => Promise.reject(p2002) }).create('a', input())).rejects.toMatchObject({
      code: 'station_exists',
    });
    await expect(service({ update: () => Promise.resolve(null) }).update('a', 'id', input())).rejects.toMatchObject({
      code: 'not_found',
    });
  });
});
