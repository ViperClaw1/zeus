import assert from 'node:assert/strict';
import { describe, it } from 'node:test';
import { apply, diff, forget, type State } from './diff.ts';
import type { ConnectorState, Snapshot } from './steve.ts';

const NOW = new Date('2026-12-09T12:00:00Z');
const empty = (): State => ({ connected: new Set(), connectors: new Map() });
const conn = (connectorId: number, status: string, over: Partial<ConnectorState> = {}): ConnectorState => ({
  stationId: 'ST-1',
  connectorId,
  status,
  errorCode: 'NoError',
  statusTimestamp: '2026-12-09T11:59:58.000Z',
  ...over,
});
const snap = (connected: string[], connectors: ConnectorState[]): Snapshot => ({
  connected: new Set(connected),
  connectors,
});

describe('diff', () => {
  it('first sight of a station: connected, then every connector status', () => {
    const events = diff(empty(), snap(['ST-1'], [conn(1, 'Available'), conn(2, 'Available')]), NOW);
    assert.deepEqual(
      events.map((e) => e.type),
      ['StationConnected', 'ConnectorStatusChanged', 'ConnectorStatusChanged'],
    );
  });

  it('nothing changed → no events (state survives restarts via Redis)', () => {
    const s = snap(['ST-1'], [conn(1, 'Available')]);
    const state = apply(empty(), diff(empty(), s, NOW));
    assert.deepEqual(diff(state, s, NOW), []);
  });

  it('forgotten station is published again, the others are not', () => {
    const s = snap(['ST-1', 'ST-10'], [conn(1, 'Available'), conn(1, 'Charging', { stationId: 'ST-10' })]);
    const state = apply(empty(), diff(empty(), s, NOW));
    assert.deepEqual(
      diff(forget(state, ['ST-1'], s), s, NOW).map((e) => [e.type, e.stationId]),
      [
        ['StationConnected', 'ST-1'],
        ['ConnectorStatusChanged', 'ST-1'],
      ],
    );
    // Gone between the request and the poll: the disconnect is not lost.
    const off = snap(['ST-10'], []);
    assert.deepEqual(
      diff(forget(state, ['ST-1'], off), off, NOW).map((e) => [e.type, e.stationId]),
      [['StationDisconnected', 'ST-1']],
    );
  });

  it('status change and vendor error code are forwarded', () => {
    const state = apply(empty(), diff(empty(), snap(['ST-1'], [conn(1, 'Available')]), NOW));
    const [e] = diff(
      state,
      snap(['ST-1'], [conn(1, 'Faulted', { errorCode: 'OtherError', vendorErrorCode: '612' })]),
      NOW,
    );
    assert.equal(e?.type, 'ConnectorStatusChanged');
    assert.deepEqual(e && 'status' in e ? [e.status, e.errorCode, e.vendorErrorCode] : [], [
      'Faulted',
      'OtherError',
      '612',
    ]);
  });

  it('station gone → disconnected, last connector statuses are kept', () => {
    const state = apply(empty(), diff(empty(), snap(['ST-1'], [conn(1, 'Charging')]), NOW));
    const events = diff(state, snap([], [conn(1, 'Charging')]), NOW);
    assert.deepEqual(
      events.map((e) => e.type),
      ['StationDisconnected'],
    );
  });

  it('unknown status values are dropped, never forwarded to the API', () => {
    assert.deepEqual(diff(empty(), snap([], [conn(1, 'Exploded')]), NOW), []);
  });

  it('event ids are deterministic for the same fact', () => {
    const s = snap(['ST-1'], [conn(1, 'Available')]);
    assert.deepEqual(
      diff(empty(), s, NOW).map((e) => e.eventId),
      diff(empty(), s, NOW).map((e) => e.eventId),
    );
  });
});
