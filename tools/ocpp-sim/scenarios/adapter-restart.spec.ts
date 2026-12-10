/**
 * The CSMS adapter goes down mid-charge and the transaction ends while it is away.
 * After restart it resumes from the state in Redis: TransactionStopped arrives once,
 * with no replayed TransactionStarted. Needs CSMS_STOP_CMD / CSMS_START_CMD
 * (CI: docker compose stop/start csms); skipped without them. Setup: see harness.ts.
 */
import assert from 'node:assert/strict';
import { execSync } from 'node:child_process';
import { after, before, describe, it } from 'node:test';
import { Scenario, status } from './harness.ts';

const STOP = process.env['CSMS_STOP_CMD'];
const START = process.env['CSMS_START_CMD'];
const s = new Scenario('ARST');
const ID_TAG = s.stationId;

describe(`adapter restart mid-charge (${s.stationId})`, { skip: !STOP || !START }, () => {
  before(async () => {
    await s.createTag(ID_TAG);
    await s.boot();
  });
  after(() => s.close());

  it('stop while adapter is down → after restart exactly one TransactionStopped, no replayed start', async () => {
    await s.remoteStart(1, ID_TAG);
    await s.expectEvent((e) => e.type === 'TransactionStarted');
    await s.expectEvent((e) => e.type === 'MeterValuesReceived');

    execSync(STOP!, { stdio: 'inherit' });
    try {
      const [transactionId] = s.station.activeTransactions;
      await s.remoteStop(transactionId!); // SteVe → station directly, the adapter does not see it
      await new Promise((r) => setTimeout(r, 3000));
    } finally {
      execSync(START!, { stdio: 'inherit' });
    }

    const next = await s.expectEvent((e) => e.type === 'TransactionStarted' || e.type === 'TransactionStopped', 60_000);
    assert.equal(next.type, 'TransactionStopped');
    assert.ok(next.type === 'TransactionStopped' && next.reason === 'Remote');
    await s.expectEvent(status(1, 'Available'));
    await assert.rejects(
      s.expectEvent((e) => e.type === 'TransactionStopped', 5000),
      /no matching event/,
      'TransactionStopped published twice',
    );
  });
});
