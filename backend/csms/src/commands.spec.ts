import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import type { OcppCommand } from '@zeus/ocpp-contracts';
import { execute, refreshStatuses } from './commands.ts';
import type { OperationOutcome } from './steve.ts';

const NOW = new Date('2026-12-10T12:00:00Z');
const now = () => NOW;
const start: OcppCommand = {
  type: 'RemoteStartTransaction',
  correlationId: 'sess-1',
  stationId: 'ST-1',
  issuedAt: '2026-12-10T11:59:59Z',
  connectorId: 2,
  idTag: 'TAG1',
};

function fakeSteve(outcome: OperationOutcome | Error) {
  const calls: unknown[][] = [];
  return {
    calls,
    ensureTag: (idTag: string) => (calls.push(['tag', idTag]), Promise.resolve()),
    operation: (name: string, body: object) => {
      calls.push([name, body]);
      return outcome instanceof Error ? Promise.reject(outcome) : Promise.resolve(outcome);
    },
  };
}

describe('execute', () => {
  it('RemoteStart: registers the tag, then starts; result echoes correlationId', async () => {
    const steve = fakeSteve({ status: 'Accepted' });
    const r = await execute(steve, start, now);
    assert.deepEqual(steve.calls, [
      ['tag', 'TAG1'],
      ['RemoteStartTransaction', { chargeBoxIdList: ['ST-1'], connectorId: 2, idTag: 'TAG1' }],
    ]);
    assert.deepEqual(r, {
      correlationId: 'sess-1',
      stationId: 'ST-1',
      type: 'RemoteStartTransaction',
      status: 'Accepted',
      occurredAt: NOW.toISOString(),
    });
  });

  it('RemoteStop sends the transactionId; station Rejected passes through', async () => {
    const steve = fakeSteve({ status: 'Rejected' });
    const stop: OcppCommand = { ...start, type: 'RemoteStopTransaction', transactionId: 7 };
    assert.equal((await execute(steve, stop, now)).status, 'Rejected');
    assert.deepEqual(steve.calls, [['RemoteStopTransaction', { chargeBoxIdList: ['ST-1'], transactionId: 7 }]]);
  });

  it('Reset sends resetType, UnlockConnector the connectorId', async () => {
    const steve = fakeSteve({ status: 'Accepted' });
    await execute(steve, { ...start, type: 'Reset', resetType: 'Soft' }, now);
    await execute(steve, { ...start, type: 'UnlockConnector', connectorId: 2 }, now);
    assert.deepEqual(steve.calls, [
      ['Reset', { chargeBoxIdList: ['ST-1'], resetType: 'Soft' }],
      ['UnlockConnector', { chargeBoxIdList: ['ST-1'], connectorId: 2 }],
    ]);
  });

  it('older than 60 s → Failed expired, SteVe is not called', async () => {
    const steve = fakeSteve({ status: 'Accepted' });
    const r = await execute(steve, { ...start, issuedAt: '2026-12-10T11:58:59Z' }, now);
    assert.equal(r.status, 'Failed');
    assert.equal(r.reason, 'expired');
    assert.deepEqual(steve.calls, []);
  });

  it('SteVe refusal and timeout → Failed with a reason, never throws', async () => {
    const refused = await execute(fakeSteve({ status: 'Failed', reason: 'not online' }), start, now);
    assert.deepEqual([refused.status, refused.reason], ['Failed', 'not online']);
    const timeout = Object.assign(new Error('aborted'), { name: 'TimeoutError' });
    const r = await execute(fakeSteve(timeout), start, now);
    assert.deepEqual([r.status, r.reason], ['Failed', 'timeout']);
  });
});

describe('refreshStatuses', () => {
  const at = '2026-12-10T12:00:00Z';
  it('TriggerMessage StatusNotification for each connected station only; failures logged, not thrown', async () => {
    const calls: unknown[] = [];
    const logs: string[] = [];
    const steve = {
      ensureTag: () => Promise.resolve(),
      operation: (name: string, body: { chargeBoxIdList: string[] }) => {
        calls.push([name, body]);
        return body.chargeBoxIdList[0] === 'B'
          ? Promise.reject(new Error('down'))
          : Promise.resolve({ status: 'Accepted' as const });
      },
    };
    await refreshStatuses(
      steve,
      [
        { type: 'StationConnected', eventId: '1', stationId: 'A', occurredAt: at },
        { type: 'StationDisconnected', eventId: '2', stationId: 'C', occurredAt: at },
        { type: 'StationConnected', eventId: '3', stationId: 'B', occurredAt: at },
      ],
      (m) => logs.push(m),
    );
    assert.deepEqual(calls, [
      ['TriggerMessage', { chargeBoxIdList: ['A'], triggerMessage: 'StatusNotification' }],
      ['TriggerMessage', { chargeBoxIdList: ['B'], triggerMessage: 'StatusNotification' }],
    ]);
    assert.deepEqual(logs, ['TriggerMessage B → Failed (Error: down)']);
  });
});
