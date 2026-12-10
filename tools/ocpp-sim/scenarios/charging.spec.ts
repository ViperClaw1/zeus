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

  it('RemoteStart → Charging; TransactionStarted with idTag, then meter samples', async () => {
    const res = await s.remoteStart(1, ID_TAG);
    assert.equal(res.successResponses[0]?.response, 'Accepted');
    // Stream order = station order: StartTransaction, then the Charging status.
    const started = await s.expectEvent((e) => e.type === 'TransactionStarted');
    assert.ok(started.type === 'TransactionStarted' && started.idTag === ID_TAG && started.connectorId === 1);
    await s.expectEvent(status(1, 'Charging'));
    const meter = await s.expectEvent((e) => e.type === 'MeterValuesReceived');
    assert.ok(
      meter.type === 'MeterValuesReceived' && meter.energyWh! > started.meterStartWh && meter.powerW === 160_000,
    );
  });

  it('network drop mid-transaction → Disconnected, then Connected; transaction survives', async () => {
    const drop = s.station.dropFor(8);
    await s.expectEvent((e) => e.type === 'StationDisconnected');
    await drop;
    await s.expectEvent((e) => e.type === 'StationConnected');
    assert.equal(s.station.activeTransactions.length, 1);
    await s.expectEvent((e) => e.type === 'MeterValuesReceived'); // samples flow again
  });

  it('RemoteStop → TransactionStopped (Remote) and Available; SteVe has the transaction with energy', async () => {
    const [transactionId] = s.station.activeTransactions;
    await s.remoteStop(transactionId!);
    const stopped = await s.expectEvent((e) => e.type === 'TransactionStopped');
    assert.ok(stopped.type === 'TransactionStopped' && stopped.transactionId === transactionId);
    assert.equal(stopped.reason, 'Remote');
    await s.expectEvent(status(1, 'Available'));
    const [tx] = await s.transactions();
    assert.equal(tx?.stopReason, 'Remote');
    assert.ok(Number(tx.stopValue) > Number(tx.startValue), 'energy was metered');
  });
});
