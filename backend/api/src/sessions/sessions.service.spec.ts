import { Logger } from '@nestjs/common';
import type Redis from 'ioredis';
import type { LedgerService } from '../ledger/ledger.service';
import type { PushService } from '../push/push.service';
import type { RealtimeService } from '../realtime/realtime.service';
import type { OcppCommands } from './ocpp-commands';
import type { SessionsRepository } from './sessions.repository';
import { pushKind, SessionsService } from './sessions.service';

const ID = '7b1f0f4e-8a4c-4a56-9b8e-2f9d6c1a3e10';

function setup(over: Partial<Record<keyof SessionsRepository, jest.Mock>> = {}) {
  const repo = {
    started: jest.fn(async () => ID as string | null),
    byId: jest.fn(async () => null),
    meter: jest.fn(async () => null),
    failedByTransaction: jest.fn(async () => null as string | null),
    stopped: jest.fn(async () => [] as { id: string; unpaid: bigint }[]),
    settle: jest.fn(async () => true),
    adoptLateStart: jest.fn(async () => null),
    transition: jest.fn(async () => 1),
    findByKey: jest.fn(async () => null),
    ...over,
  };
  const ledger = { balance: jest.fn(async () => 0n) };
  const commands = { send: jest.fn(async () => undefined) };
  const notifications = { notify: jest.fn(async () => undefined) };
  const s = new SessionsService(
    repo as unknown as SessionsRepository,
    commands as unknown as OcppCommands,
    ledger as unknown as LedgerService,
    { publish: jest.fn(async () => undefined), walletChanged: jest.fn() } as unknown as RealtimeService,
    notifications as unknown as PushService,
    {} as Redis,
  );
  return { repo, commands, ledger, notifications, s };
}

const event = { stationId: 'S', occurredAt: new Date(), transactionId: 7 };
const start = { ...event, type: 'TransactionStarted' as const, connectorId: 1, idTag: 'T', meterStartWh: 0 };

describe('SessionsService', () => {
  it('routes station events to their transitions', async () => {
    const { repo, s } = setup();
    await s.onTransactionEvent(start);
    await s.onTransactionEvent({ ...event, type: 'MeterValuesReceived', energyWh: 10 });
    await s.onTransactionEvent({ ...event, type: 'TransactionStopped', meterStopWh: 20 });
    expect([repo.started, repo.meter, repo.stopped].map((f) => f.mock.calls.length)).toEqual([1, 1, 1]);
  });

  it('start for a session that already failed → RemoteStop of that transaction', async () => {
    const { commands, s } = setup({ started: jest.fn(async () => null), adoptLateStart: jest.fn(async () => ID) });
    await s.onTransactionEvent(start);
    expect(commands.send).toHaveBeenCalledWith(ID, { type: 'RemoteStopTransaction', stationId: 'S', transactionId: 7 });
  });

  it('start that matches nothing (RFID at the station) → no command, no throw', async () => {
    const { commands, s } = setup({ started: jest.fn(async () => null) });
    await s.onTransactionEvent(start);
    expect(commands.send).not.toHaveBeenCalled();
  });

  it.each([
    ['Rejected', 'station_rejected'],
    ['Failed', 'station_unreachable'],
  ] as const)('RemoteStart %s → failed (%s), connector freed', async (status, reason) => {
    const { repo, s } = setup();
    await s.onCommandResult({ correlationId: ID, type: 'RemoteStartTransaction', status });
    expect(repo.transition).toHaveBeenCalledWith(
      ID,
      ['pending', 'authorized'],
      expect.objectContaining({ status: 'failed', failureReason: reason, activeConnectorId: null }),
    );
  });

  it('RemoteStop refused → back to charging; Accepted and garbage ids change nothing', async () => {
    const { repo, s } = setup();
    await s.onCommandResult({ correlationId: ID, type: 'RemoteStopTransaction', status: 'Failed' });
    expect(repo.transition).toHaveBeenCalledWith(ID, ['stopping'], { status: 'charging' });
    await s.onCommandResult({ correlationId: ID, type: 'RemoteStartTransaction', status: 'Accepted' });
    await s.onCommandResult({ correlationId: 'nope', type: 'RemoteStartTransaction', status: 'Rejected' });
    expect(repo.transition).toHaveBeenCalledTimes(1);
  });

  it('about 100 ₸ left after a sample → stopping (low_balance) + RemoteStop', async () => {
    const row = {
      id: ID,
      status: 'charging',
      userId: 'u1',
      holdAmount: 0n,
      cost: 95n,
      prevCost: 90n,
      socPercent: null,
      gapMs: null,
      intervalMs: null,
    };
    const { repo, commands, ledger, s } = setup({ meter: jest.fn(async () => row) });
    ledger.balance.mockResolvedValue(10_100n);
    await s.onTransactionEvent({ ...event, type: 'MeterValuesReceived', energyWh: 10 });
    expect(repo.transition).toHaveBeenCalledWith(ID, ['charging'], { status: 'stopping', stopReason: 'low_balance' });
    expect(commands.send).toHaveBeenCalledWith(ID, { type: 'RemoteStopTransaction', stationId: 'S', transactionId: 7 });
  });

  it('sample of a session that has failed → RemoteStop: the station came back still charging', async () => {
    const { commands, repo, s } = setup({ failedByTransaction: jest.fn(async () => ID) });
    await s.onTransactionEvent({ ...event, type: 'MeterValuesReceived', energyWh: 10 });
    expect(commands.send).toHaveBeenCalledWith(ID, { type: 'RemoteStopTransaction', stationId: 'S', transactionId: 7 });
    expect(repo.transition).not.toHaveBeenCalled();
  });

  it('sample that matches nothing → no command', async () => {
    const { commands, s } = setup();
    await s.onTransactionEvent({ ...event, type: 'MeterValuesReceived', energyWh: 10 });
    expect(commands.send).not.toHaveBeenCalled();
  });

  it('final transitions settle the session: stop event, refused start', async () => {
    const { repo, s } = setup({ stopped: jest.fn(async () => [{ id: ID, unpaid: 0n }]) });
    await s.onTransactionEvent({ ...event, type: 'TransactionStopped', meterStopWh: 20 });
    await s.onCommandResult({ correlationId: ID, type: 'RemoteStartTransaction', status: 'Rejected' });
    expect(repo.settle).toHaveBeenCalledTimes(2);
  });

  it.each([
    [15_000n, 1],
    [0n, 0],
  ])('late stop with %s tiyn unpaid → %s warning(s)', async (unpaid, warnings) => {
    const warn = jest.spyOn(Logger.prototype, 'warn').mockImplementation();
    const { s } = setup({ stopped: jest.fn(async () => [{ id: ID, unpaid }]) });
    await s.onTransactionEvent({ ...event, type: 'TransactionStopped', meterStopWh: 20 });
    expect(warn).toHaveBeenCalledTimes(warnings);
    if (warnings) expect(warn).toHaveBeenCalledWith(expect.stringContaining(`${ID}: 15000 tiyn`));
    warn.mockRestore();
  });

  it('start: no or bad Idempotency-Key → 400 before any lookup', async () => {
    const { repo, s } = setup();
    for (const key of [undefined, 'not-a-uuid']) {
      await expect(s.start('u', key, { connectorId: ID })).rejects.toMatchObject({ code: 'validation_failed' });
    }
    expect(repo.findByKey).not.toHaveBeenCalled();
  });

  it('a session update also notifies, keyed by session and state (dedup is in PushService)', async () => {
    const row = { id: ID, userId: 'u1', status: 'charging', stopReason: null, ocppTransactionId: 7 };
    const { notifications, s } = setup({
      byId: jest.fn(async () => ({ ...row, startedAt: new Date(), cost: 0n, holdAmount: 0n })),
    });
    await s.onTransactionEvent(start);
    expect(notifications.notify).toHaveBeenCalledWith(
      'u1',
      { kind: 'charging_started', sessionId: ID },
      `session.${ID}.charging_started`,
    );
  });

  it('push kinds: start, low balance, end; no push for a start that never happened', () => {
    const k = (status: string, stopReason: string | null = null, ocppTransactionId: number | null = 7) =>
      pushKind({ status, stopReason, ocppTransactionId } as Parameters<typeof pushKind>[0]);
    expect(k('charging')).toBe('charging_started');
    expect(k('stopping')).toBeNull(); // stopped by the client: the completed push follows
    expect(k('stopping', 'low_balance')).toBe('charging_low_balance');
    expect(k('stopping', 'battery_full')).toBeNull(); // the completed push follows
    expect(k('completed')).toBe('charging_completed');
    expect(k('failed', null, 7)).toBe('charging_failed');
    expect(k('failed', null, null)).toBeNull(); // rejected / timed out before the start
    expect(k('authorized', null, null)).toBeNull();
  });
});
