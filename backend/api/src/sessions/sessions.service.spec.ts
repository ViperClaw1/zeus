import type { SessionsRepository } from './sessions.repository';
import { SessionsService } from './sessions.service';

describe('SessionsService.onTransactionEvent', () => {
  const event = { stationId: 'S', occurredAt: new Date(), transactionId: 7 };
  const service = (startedRows: number) => {
    const repo = {
      started: jest.fn(async () => startedRows),
      meter: jest.fn(async () => 1),
      stopped: jest.fn(async () => 1),
    };
    return { repo, s: new SessionsService(repo as unknown as SessionsRepository) };
  };

  it('routes each event to its transition', async () => {
    const { repo, s } = service(1);
    await s.onTransactionEvent({ ...event, type: 'TransactionStarted', connectorId: 1, idTag: 'T', meterStartWh: 0 });
    await s.onTransactionEvent({ ...event, type: 'MeterValuesReceived', energyWh: 10 });
    await s.onTransactionEvent({ ...event, type: 'TransactionStopped', meterStopWh: 20 });
    expect([repo.started, repo.meter, repo.stopped].map((f) => f.mock.calls.length)).toEqual([1, 1, 1]);
  });

  it('a start that matches no session does not throw (station-side start, replay)', async () => {
    const { s } = service(0);
    await expect(
      s.onTransactionEvent({ ...event, type: 'TransactionStarted', connectorId: 1, idTag: 'X', meterStartWh: 0 }),
    ).resolves.toBeUndefined();
  });
});
