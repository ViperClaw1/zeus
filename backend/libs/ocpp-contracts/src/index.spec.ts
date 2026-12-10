import assert from 'node:assert/strict';
import { test } from 'node:test';
import { CommandResult, OcppCommand, OcppEvent } from './index.ts';

const at = '2026-12-10T10:00:00+05:00';

void test('transaction events parse', () => {
  const started = { eventId: 'tx:SIM-1:7:start', stationId: 'SIM-1', occurredAt: at, type: 'TransactionStarted' };
  assert.ok(
    OcppEvent.safeParse({ ...started, connectorId: 1, transactionId: 7, idTag: 'Z1', meterStartWh: 0 }).success,
  );
  assert.ok(
    OcppEvent.safeParse({ ...started, type: 'MeterValuesReceived', connectorId: 1, transactionId: 7, energyWh: 1500 })
      .success,
  );
  assert.ok(
    OcppEvent.safeParse({ ...started, type: 'TransactionStopped', transactionId: 7, meterStopWh: 2100 }).success,
  );
});

void test('rejects what OCPP 1.6 forbids', () => {
  const start = {
    correlationId: 's1',
    stationId: 'SIM-1',
    issuedAt: at,
    type: 'RemoteStartTransaction',
    connectorId: 1,
  };
  assert.ok(OcppCommand.safeParse({ ...start, idTag: 'Z1' }).success);
  assert.ok(!OcppCommand.safeParse({ ...start, idTag: 'x'.repeat(21) }).success, 'idTag is CiString20');
  assert.ok(!OcppCommand.safeParse({ ...start, connectorId: 0, idTag: 'Z1' }).success, 'connector 0 = station');
  assert.ok(
    !OcppEvent.safeParse({
      eventId: 'm',
      stationId: 'SIM-1',
      occurredAt: at,
      type: 'MeterValuesReceived',
      connectorId: 1,
      transactionId: 7,
      socPercent: 101,
    }).success,
  );
});

void test('command result', () => {
  const r = { correlationId: 's1', stationId: 'SIM-1', type: 'RemoteStartTransaction', occurredAt: at };
  assert.ok(CommandResult.safeParse({ ...r, status: 'Failed', reason: 'station offline' }).success);
  assert.ok(!CommandResult.safeParse({ ...r, status: 'Timeout' }).success);
});
