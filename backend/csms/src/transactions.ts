import { createHash } from 'node:crypto';
import type { OcppEvent } from '@zeus/ocpp-contracts';
import type { MeterSample, TxRow } from './steve.ts';

export interface OpenTx {
  stationId: string;
  connectorId: number;
  /** Last published sample. */
  meterAt?: string;
}

/** Published transaction state, kept in Redis next to the connector snapshot. */
export interface TxState {
  /** Highest transactionId published as started: the read cursor. */
  maxId: number;
  /** Started and not yet stopped. */
  open: Map<number, OpenTx>;
}

const id = (...parts: (string | number)[]) => createHash('sha256').update(parts.join('|')).digest('hex').slice(0, 32);

/** Transactions whose latest sample is worth reading: open now or open in SteVe. */
export const meterIds = (prev: TxState, rows: TxRow[]): number[] => [
  ...new Set([...prev.open.keys(), ...rows.filter((r) => !r.stoppedAt).map((r) => r.transactionId)]),
];

/**
 * Pure: SteVe rows vs published state → events. Per transaction, in order:
 * started, latest sample (only while open, only if newer), stopped. Ids are
 * deterministic, so a replay after a crash dedupes in the API.
 */
export function diffTransactions(prev: TxState, rows: TxRow[], samples: MeterSample[]): OcppEvent[] {
  const latest = new Map(samples.map((s) => [s.transactionId, s]));
  return [...rows]
    .sort((a, b) => a.transactionId - b.transactionId)
    .flatMap((r) => {
      const tracked = prev.open.get(r.transactionId);
      // New = never published: above the cursor, or open in SteVe but untracked (committed out of order).
      const isNew = !tracked && (r.transactionId > prev.maxId || !r.stoppedAt);
      if (!tracked && !isNew) return []; // stopped long ago, already published
      return [
        ...(isNew ? [started(r)] : []),
        ...(r.stoppedAt ? [] : meter(r, tracked?.meterAt, latest.get(r.transactionId))),
        ...(r.stoppedAt ? [stopped(r, r.stoppedAt)] : []),
      ];
    });
}

const started = (r: TxRow): OcppEvent => ({
  type: 'TransactionStarted',
  eventId: id('tx-start', r.stationId, r.transactionId),
  stationId: r.stationId,
  transactionId: r.transactionId,
  occurredAt: r.startedAt,
  connectorId: r.connectorId,
  idTag: r.idTag,
  meterStartWh: r.meterStartWh,
});

/** Only a sample newer than the last published one. */
function meter(r: TxRow, publishedAt: string | undefined, sample: MeterSample | undefined): OcppEvent[] {
  if (!sample || (publishedAt && sample.sampledAt <= publishedAt)) return [];
  const { sampledAt, energyWh, powerW, socPercent } = sample;
  return [
    {
      type: 'MeterValuesReceived',
      eventId: id('meter', r.stationId, r.transactionId, sampledAt),
      stationId: r.stationId,
      transactionId: r.transactionId,
      occurredAt: sampledAt,
      connectorId: r.connectorId,
      ...(energyWh === undefined ? {} : { energyWh }),
      ...(powerW === undefined ? {} : { powerW }),
      ...(socPercent === undefined ? {} : { socPercent }),
    },
  ];
}

const stopped = (r: TxRow, stoppedAt: string): OcppEvent => ({
  type: 'TransactionStopped',
  eventId: id('tx-stop', r.stationId, r.transactionId),
  stationId: r.stationId,
  transactionId: r.transactionId,
  occurredAt: stoppedAt,
  meterStopWh: r.meterStopWh ?? r.meterStartWh,
  ...(r.stopReason ? { reason: r.stopReason } : {}),
});

/** State after `events` were published. */
export function applyTransactions(prev: TxState, events: OcppEvent[]): TxState {
  const state: TxState = { maxId: prev.maxId, open: new Map(prev.open) };
  for (const e of events) {
    if (e.type === 'TransactionStarted') {
      state.maxId = Math.max(state.maxId, e.transactionId);
      state.open.set(e.transactionId, { stationId: e.stationId, connectorId: e.connectorId });
    } else if (e.type === 'MeterValuesReceived') {
      const tx = state.open.get(e.transactionId);
      if (tx) state.open.set(e.transactionId, { ...tx, meterAt: e.occurredAt });
    } else if (e.type === 'TransactionStopped') state.open.delete(e.transactionId);
  }
  return state;
}
