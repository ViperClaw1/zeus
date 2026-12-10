/**
 * Commands over the bus, as the API sends them (ADR-0012): ocpp.commands →
 * adapter → SteVe → station, answer in ocpp.command-results. The adapter
 * registers the idTag itself. Setup and run: see harness.ts.
 */
import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';
import { Scenario, status } from './harness.ts';

const s = new Scenario('CMD');
const TAG = `T${Date.now().toString(36)}`; // not in SteVe yet: the adapter creates it

describe(`commands via ocpp.commands (${s.stationId})`, () => {
  before(() => s.boot());
  after(() => s.close());

  it('RemoteStart with an unknown tag → Accepted, connector Charging', async () => {
    const r = await s.command({ type: 'RemoteStartTransaction', connectorId: 1, idTag: TAG });
    assert.equal(r.status, 'Accepted', r.reason);
    await s.expectEvent(status(1, 'Charging'));
  });

  it('same tag again while charging → Failed: SteVe allows one transaction per tag', async () => {
    const r = await s.command({ type: 'RemoteStartTransaction', connectorId: 2, idTag: TAG });
    assert.equal(r.status, 'Failed');
    assert.match(r.reason ?? '', /not eligible/);
  });

  it('another tag on the busy connector → Rejected by the station', async () => {
    const r = await s.command({ type: 'RemoteStartTransaction', connectorId: 1, idTag: `${TAG}B` });
    assert.equal(r.status, 'Rejected');
  });

  it('RemoteStop → Accepted, connector Available', async () => {
    const [transactionId] = s.station.activeTransactions;
    const r = await s.command({ type: 'RemoteStopTransaction', transactionId: transactionId! });
    assert.equal(r.status, 'Accepted', r.reason);
    await s.expectEvent(status(1, 'Available'));
  });

  it('RemoteStop of an inactive transaction → Failed: SteVe refused', async () => {
    const r = await s.command({ type: 'RemoteStopTransaction', transactionId: 999_999 });
    assert.equal(r.status, 'Failed');
    assert.match(r.reason ?? '', /not active/);
  });

  it('command older than 60 s → Failed expired, the station is not asked', async () => {
    const issuedAt = new Date(Date.now() - 61_000).toISOString();
    const r = await s.command({ type: 'RemoteStartTransaction', connectorId: 2, idTag: TAG, issuedAt });
    assert.deepEqual([r.status, r.reason], ['Failed', 'expired']);
    assert.deepEqual(s.station.activeTransactions, []);
  });
});
