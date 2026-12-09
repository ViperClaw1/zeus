/** Happy path: start, network drop mid-transaction, stop. Setup and run: see harness.ts. */
import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';
import { Scenario, status } from './harness.ts';

const s = new Scenario('SIM');
const ID_TAG = s.stationId; // fresh tag per run

describe(`charging on SteVe (${s.stationId})`, () => {
  before(() => s.createTag(ID_TAG));
  after(() => s.close());

  it('boot → StationConnected and Available on both connectors', () => s.boot());

  it('RemoteStart → Charging', async () => {
    const res = await s.remoteStart(1, ID_TAG);
    assert.equal(res.successResponses[0]?.response, 'Accepted');
    await s.expectEvent(status(1, 'Charging'));
  });

  it('network drop mid-transaction → Disconnected, then Connected; transaction survives', async () => {
    const drop = s.station.dropFor(8);
    await s.expectEvent((e) => e.type === 'StationDisconnected');
    await drop;
    await s.expectEvent((e) => e.type === 'StationConnected');
    assert.equal(s.station.activeTransactions.length, 1);
  });

  it('RemoteStop → Available; SteVe has the transaction with energy', async () => {
    const [transactionId] = s.station.activeTransactions;
    await s.remoteStop(transactionId!);
    await s.expectEvent(status(1, 'Available'));
    const [tx] = await s.transactions();
    assert.equal(tx?.stopReason, 'Remote');
    assert.ok(Number(tx.stopValue) > Number(tx.startValue), 'energy was metered');
  });
});
