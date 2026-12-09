import type Redis from 'ioredis';
import { StationEventsConsumer } from './station-events.consumer';
import type { StationsRepository } from './stations.repository';

function consumer() {
  const calls: string[] = [];
  const repo = {
    setOnline: (id: string, online: boolean) => (calls.push(`online ${id} ${online}`), Promise.resolve(id !== 'X')),
    setConnectorStatus: (id: string, n: number, s: string) => (
      calls.push(`conn ${id}/${n} ${s}`),
      Promise.resolve(true)
    ),
  } as unknown as StationsRepository;
  return { c: new StationEventsConsumer({} as Redis, repo), calls };
}

const json = (e: object) => JSON.stringify({ eventId: 'e', occurredAt: '2026-12-09T00:00:00Z', ...e });

describe('StationEventsConsumer.handle', () => {
  it('connect / disconnect set online', async () => {
    const { c, calls } = consumer();
    await c.handle(json({ type: 'StationConnected', stationId: 'SIM-1' }));
    await c.handle(json({ type: 'StationDisconnected', stationId: 'SIM-1' }));
    expect(calls).toEqual(['online SIM-1 true', 'online SIM-1 false']);
  });

  it('OCPP statuses map to API statuses', async () => {
    const { c, calls } = consumer();
    for (const status of ['Available', 'Preparing', 'Charging', 'Faulted', 'Unavailable']) {
      await c.handle(
        json({ type: 'ConnectorStatusChanged', stationId: 'S', connectorId: 1, status, errorCode: 'NoError' }),
      );
    }
    expect(calls).toEqual([
      'conn S/1 available',
      'conn S/1 occupied',
      'conn S/1 charging',
      'conn S/1 faulted',
      'conn S/1 unavailable',
    ]);
  });

  it('connector 0, unknown types and garbage are skipped, not thrown', async () => {
    const { c, calls } = consumer();
    await c.handle(
      json({ type: 'ConnectorStatusChanged', stationId: 'S', connectorId: 0, status: 'Faulted', errorCode: 'x' }),
    );
    await c.handle(json({ type: 'Heartbeat', stationId: 'S' }));
    await c.handle('not json');
    await c.handle(json({ type: 'StationConnected', stationId: 'X' })); // unknown station: logged
    expect(calls).toEqual(['online X true']);
  });
});
