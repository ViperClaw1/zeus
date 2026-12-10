/**
 * SteVe goes down mid-charge and the station faults (EmergencyStop) while it is away.
 * The station reconnects by itself, flushes the queued StopTransaction, and the adapter
 * survives the outage: TransactionStopped(EmergencyStop) once, then Faulted.
 * Needs STEVE_STOP_CMD / STEVE_START_CMD (start must wait until SteVe is healthy;
 * CI: docker compose stop / up --wait steve); skipped without them. Setup: see harness.ts.
 */
import assert from 'node:assert/strict';
import { execSync } from 'node:child_process';
import { after, before, describe, it } from 'node:test';
import type { OcppEvent } from '@zeus/ocpp-contracts';
import { Scenario, status } from './harness.ts';

const STOP = process.env['STEVE_STOP_CMD'];
const START = process.env['STEVE_START_CMD'];
const s = new Scenario('SRST');
const ID_TAG = s.stationId;

describe(`SteVe restart mid-charge (${s.stationId})`, { skip: !STOP || !START }, () => {
  before(async () => {
    await s.createTag(ID_TAG);
    await s.boot();
  });
  after(() => s.close());

  it('fault while SteVe is down → after restart the queued stop arrives once', { timeout: 300_000 }, async () => {
    await s.remoteStart(1, ID_TAG);
    const started = await s.expectEvent((e) => e.type === 'TransactionStarted');
    await s.expectEvent((e) => e.type === 'MeterValuesReceived');

    execSync(STOP!, { stdio: 'inherit' });
    let fault: Promise<void> = Promise.resolve();
    try {
      // The adapter is blind while SteVe is down (it may never see this disconnect). Queued, not sent: resolves only after reconnect, so it is not awaited before START.
      fault = s.station.fault(1, '612').catch(() => undefined);
    } finally {
      execSync(START!, { stdio: 'inherit' });
    }

    // Reconnect backoff is up to 30 s, then the adapter's first poll. The station reports
    // statuses before flushing its queue, so Faulted may come before or after the stop.
    let stopped: OcppEvent | undefined;
    for (let faulted = false; !stopped || !faulted;) {
      const e = await s.expectEvent((ev) => ev.type === 'TransactionStopped' || status(1, 'Faulted')(ev), 120_000);
      if (e.type === 'TransactionStopped') stopped = e;
      else faulted = true;
    }
    assert.ok(stopped.type === 'TransactionStopped' && started.type === 'TransactionStarted');
    assert.equal(stopped.transactionId, started.transactionId);
    assert.equal(stopped.reason, 'EmergencyStop');
    await fault;
    await assert.rejects(
      s.expectEvent((e) => e.type === 'TransactionStopped', 5000),
      /no matching event/,
    );
  });
});
