import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { type MeterDbRow, type TxRow, toSamples } from './steve.ts';
import { applyTransactions, diffTransactions, meterIds, type TxState } from './transactions.ts';

const empty = (): TxState => ({ maxId: 0, open: new Map() });
const row = (transactionId: number, over: Partial<TxRow> = {}): TxRow => ({
  transactionId,
  stationId: 'ST-1',
  connectorId: 1,
  idTag: 'T1',
  startedAt: '2026-12-10T12:00:00.000Z',
  meterStartWh: 1000,
  ...over,
});
const stop = { stoppedAt: '2026-12-10T12:30:00.000Z', meterStopWh: 21_000, stopReason: 'Remote' };
const sample = (transactionId: number, sampledAt: string, energyWh = 5000) => ({ transactionId, sampledAt, energyWh });
const types = (events: { type: string }[]) => events.map((e) => e.type);

describe('diffTransactions', () => {
  it('new open transaction → started + its latest sample; state tracks it', () => {
    const events = diffTransactions(empty(), [row(7)], [sample(7, '2026-12-10T12:01:00.000Z')]);
    assert.deepEqual(types(events), ['TransactionStarted', 'MeterValuesReceived']);
    assert.ok(events[0]?.type === 'TransactionStarted' && events[0].meterStartWh === 1000 && events[0].idTag === 'T1');
    const state = applyTransactions(empty(), events);
    assert.equal(state.maxId, 7);
    assert.deepEqual(state.open.get(7), { stationId: 'ST-1', connectorId: 1, meterAt: '2026-12-10T12:01:00.000Z' });
  });

  it('same sample again → nothing; newer sample → one meter event', () => {
    const state = applyTransactions(
      empty(),
      diffTransactions(empty(), [row(7)], [sample(7, '2026-12-10T12:01:00.000Z')]),
    );
    assert.deepEqual(diffTransactions(state, [row(7)], [sample(7, '2026-12-10T12:01:00.000Z')]), []);
    const next = diffTransactions(state, [row(7)], [sample(7, '2026-12-10T12:01:30.000Z', 6000)]);
    assert.deepEqual(types(next), ['MeterValuesReceived']);
    assert.ok(next[0]?.type === 'MeterValuesReceived' && next[0].energyWh === 6000);
  });

  it('tracked transaction stopped → stopped with meter and reason, removed from open', () => {
    const state = applyTransactions(empty(), diffTransactions(empty(), [row(7)], []));
    const events = diffTransactions(state, [row(7, stop)], [sample(7, '2026-12-10T12:29:00.000Z')]);
    assert.deepEqual(types(events), ['TransactionStopped']);
    assert.ok(
      events[0]?.type === 'TransactionStopped' && events[0].meterStopWh === 21_000 && events[0].reason === 'Remote',
    );
    assert.equal(applyTransactions(state, events).open.size, 0);
  });

  it('started and stopped between two polls (or while the adapter was down) → both events', () => {
    assert.deepEqual(types(diffTransactions(empty(), [row(9, stop)], [])), [
      'TransactionStarted',
      'TransactionStopped',
    ]);
  });

  it('old closed transaction below the cursor → ignored; open one committed out of order → started', () => {
    const state: TxState = { maxId: 10, open: new Map() };
    assert.deepEqual(diffTransactions(state, [row(4, stop)], []), []);
    assert.deepEqual(types(diffTransactions(state, [row(8)], [])), ['TransactionStarted']);
  });

  it('event ids are deterministic: a replay after a crash dedupes', () => {
    const a = diffTransactions(empty(), [row(7, stop)], []);
    const b = diffTransactions(empty(), [row(7, stop)], []);
    assert.deepEqual(
      a.map((e) => e.eventId),
      b.map((e) => e.eventId),
    );
  });

  it('meterIds: tracked open + open in SteVe, no duplicates', () => {
    const state = applyTransactions(empty(), diffTransactions(empty(), [row(7)], []));
    assert.deepEqual(meterIds(state, [row(7), row(8), row(9, stop)]), [7, 8]);
  });
});

describe('toSamples', () => {
  const r = (measurand: string | null, value: string, unit: string | null, phase: string | null = null) =>
    ({ transactionId: 7, sampledAt: new Date('2026-12-10T12:00:00Z'), measurand, unit, value, phase }) as MeterDbRow;

  it('energy, power, SoC; kWh/kW scaled; per-phase and unknown measurands ignored', () => {
    const [s] = toSamples([
      r(null, '12.345', 'kWh'), // default measurand = energy register
      r('Power.Active.Import', '50', 'kW'),
      r('Power.Active.Import', '1', 'kW', 'L1'),
      r('SoC', '42', 'Percent'),
      r('Current.Import', '100', 'A'),
    ]);
    assert.deepEqual(s, {
      transactionId: 7,
      sampledAt: '2026-12-10T12:00:00.000Z',
      energyWh: 12_345,
      powerW: 50_000,
      socPercent: 42,
    });
  });

  it('garbage values are dropped, not forwarded', () => {
    const [s] = toSamples([r('SoC', '150', 'Percent'), r(null, 'abc', 'Wh'), r('Power.Active.Import', '-5', 'W')]);
    assert.deepEqual(s, { transactionId: 7, sampledAt: '2026-12-10T12:00:00.000Z' });
  });
});
