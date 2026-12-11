import type Redis from 'ioredis';
import type { RealtimeService } from '../realtime/realtime.service';
import type { SessionsService } from '../sessions/sessions.service';
import { StationEventsConsumer } from './station-events.consumer';
import type { StationsRepository } from './stations.repository';
import type { StationsService } from './stations.service';

function consumer() {
  const calls: string[] = [];
  const repo = {
    setOnline: (id: string, online: boolean) => (calls.push(`online ${id} ${online}`), Promise.resolve(id !== 'X')),
    setConnectorStatus: (id: string, n: number, s: string) => (
      calls.push(`conn ${id}/${n} ${s}`),
      Promise.resolve(true)
    ),
  } as unknown as StationsRepository;
  const sessions = {
    onTransactionEvent: (e: { type: string; transactionId: number }) => (
      calls.push(`${e.type} ${e.transactionId}`),
      Promise.resolve()
    ),
  } as unknown as SessionsService;
  const stations = {
    summaryByOcppId: (id: string) => Promise.resolve({ id: `uuid-${id}` }),
  } as unknown as StationsService;
  const realtime = {
    publish: (_c: string, m: { type: string; station: { id: string } }) => (
      calls.push(`${m.type} ${m.station.id}`),
      Promise.resolve()
    ),
  } as unknown as RealtimeService;
  return { c: new StationEventsConsumer({} as Redis, repo, sessions, stations, realtime), calls };
}

const json = (e: object) => JSON.stringify({ eventId: 'e', occurredAt: '2026-12-09T00:00:00Z', ...e });

describe('StationEventsConsumer.handle', () => {
  it('connect / disconnect set online', async () => {
    const { c, calls } = consumer();
    await c.handle(json({ type: 'StationConnected', stationId: 'SIM-1' }));
    await c.handle(json({ type: 'StationDisconnected', stationId: 'SIM-1' }));
    expect(calls).toEqual([
      'online SIM-1 true',
      'station.status uuid-SIM-1',
      'online SIM-1 false',
      'station.status uuid-SIM-1',
    ]);
  });

  it('OCPP statuses map to API statuses', async () => {
    const { c, calls } = consumer();
    for (const status of ['Available', 'Preparing', 'Charging', 'Faulted', 'Unavailable']) {
      await c.handle(
        json({ type: 'ConnectorStatusChanged', stationId: 'S', connectorId: 1, status, errorCode: 'NoError' }),
      );
    }
    expect(calls.filter((c) => c.startsWith('conn'))).toEqual([
      'conn S/1 available',
      'conn S/1 occupied',
      'conn S/1 charging',
      'conn S/1 faulted',
      'conn S/1 unavailable',
    ]);
    expect(calls.filter((c) => c === 'station.status uuid-S')).toHaveLength(5);
  });

  it('transaction events go to sessions; malformed ones are skipped', async () => {
    const { c, calls } = consumer();
    const base = { stationId: 'S', transactionId: 7 };
    await c.handle(json({ ...base, type: 'TransactionStarted', connectorId: 1, idTag: 'T', meterStartWh: 10 }));
    await c.handle(json({ ...base, type: 'MeterValuesReceived', connectorId: 1, energyWh: 500 }));
    await c.handle(json({ ...base, type: 'TransactionStopped', meterStopWh: 900 }));
    await c.handle(json({ ...base, type: 'TransactionStarted', connectorId: 1, meterStartWh: 10 })); // no idTag
    await c.handle(json({ ...base, type: 'TransactionStopped', meterStopWh: 1.5 }));
    expect(calls).toEqual(['TransactionStarted 7', 'MeterValuesReceived 7', 'TransactionStopped 7']);
  });

  it('connector 0, unknown types and garbage are skipped, not thrown', async () => {
    const { c, calls } = consumer();
    await c.handle(
      json({ type: 'ConnectorStatusChanged', stationId: 'S', connectorId: 0, status: 'Faulted', errorCode: 'x' }),
    );
    await c.handle(json({ type: 'Heartbeat', stationId: 'S' }));
    await c.handle('not json');
    await c.handle(json({ type: 'StationConnected', stationId: 'X' })); // unknown station: logged
    expect(calls).toEqual(['online X true']); // unknown station: nothing pushed
  });
});
