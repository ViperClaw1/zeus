import type { OcppCommands } from '../sessions/ocpp-commands';
import type { AdminStationsRepository } from './admin-stations.repository';
import { StationCommandsService } from './station-commands.service';
import type { StationsRepository } from './stations.repository';
import type { StationsService } from './stations.service';

describe('StationCommandsService', () => {
  const row = {
    id: 'st',
    ocppId: 'ST-1',
    partnerId: 'pA',
    online: true,
    connectors: [{ id: 'c1', ocppConnectorId: 2 }],
  };
  const setup = (online = true) => {
    const requests: unknown[] = [];
    const audits: unknown[] = [];
    const service = new StationCommandsService(
      { find: (id: string) => Promise.resolve(id === 'st' ? row : null) } as unknown as StationsRepository,
      {
        live: (rows: (typeof row)[]) => Promise.resolve(rows.map((r) => ({ ...r, online }))),
      } as unknown as StationsService,
      {
        request: (cmd: unknown) => (
          requests.push(cmd),
          Promise.resolve({ correlationId: 'x', type: 'Reset', status: 'Rejected', reason: 'NotSupported' })
        ),
      } as unknown as OcppCommands,
      { audit: (e: unknown) => (audits.push(e), Promise.resolve()) } as unknown as AdminStationsRepository,
    );
    return { service, requests, audits };
  };

  it('reset: Soft to the station ocppId, lower-case outcome, audited', async () => {
    const { service, requests, audits } = setup();
    expect(await service.reset('adm', 'st')).toEqual({ status: 'rejected', reason: 'NotSupported' });
    expect(requests).toEqual([{ type: 'Reset', stationId: 'ST-1', resetType: 'Soft' }]);
    expect(audits).toEqual([
      {
        actorId: 'adm',
        action: 'station.reset',
        entityId: 'st',
        after: { status: 'rejected', reason: 'NotSupported' },
      },
    ]);
  });

  it('unlock sends the OCPP connector id', async () => {
    const { service, requests } = setup();
    await service.unlock('adm', 'st', 'c1');
    expect(requests).toEqual([{ type: 'UnlockConnector', stationId: 'ST-1', connectorId: 2 }]);
  });

  it('foreign partner / unknown station / unknown connector → 404, offline → 409; nothing sent', async () => {
    const { service, requests } = setup();
    await expect(service.reset('pB', 'st', 'pB')).rejects.toMatchObject({ status: 404 });
    await expect(service.reset('adm', 'nope')).rejects.toMatchObject({ status: 404 });
    await expect(service.unlock('adm', 'st', 'c9')).rejects.toMatchObject({ status: 404 });
    await expect(setup(false).service.reset('adm', 'st')).rejects.toMatchObject({ status: 409 });
    expect(requests).toEqual([]);
  });
});
