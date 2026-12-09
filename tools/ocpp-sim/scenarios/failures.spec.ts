/**
 * Failure paths the API must handle (docs/specs/charging-session.md). Two sources of errors:
 * - SteVe refuses a command itself (HTTP 400) — nothing reaches the station;
 * - the station refuses or faults — visible as a command response or a ConnectorStatusChanged event.
 * Setup and run: see harness.ts.
 */
import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';
import { Scenario, status } from './harness.ts';

const s = new Scenario('FAIL');
const TAG = s.stationId;
const BLOCKED = `${s.stationId}-B`;
const start = (connectorId: number, idTag: string) => ({ chargeBoxIdList: [s.stationId], connectorId, idTag });

describe(`failures on SteVe (${s.stationId})`, () => {
  before(async () => {
    await s.createTag(TAG);
    await s.createTag(BLOCKED, 0);
    await s.boot();
  });
  after(() => s.close());

  it('blocked idTag → SteVe refuses RemoteStart (400), the station is not asked', async () => {
    const message = await s.steveRefuses('/operations/RemoteStartTransaction', start(1, BLOCKED));
    assert.match(message, /not eligible/);
    assert.deepEqual(s.station.activeTransactions, []);
  });

  it('faulted connector: Faulted with vendor code; RemoteStart on it → Rejected by the station', async () => {
    await s.station.fault(2, '612');
    const faulted = await s.expectEvent(status(2, 'Faulted'));
    assert.ok(faulted.type === 'ConnectorStatusChanged');
    assert.equal(faulted.errorCode, 'OtherError');
    assert.equal(faulted.vendorErrorCode, '612');

    const res = await s.remoteStart(2, TAG);
    assert.equal(res.successResponses[0]?.response, 'Rejected');

    await s.station.recover(2);
    const back = await s.expectEvent(status(2, 'Available'));
    assert.ok(back.type === 'ConnectorStatusChanged' && back.vendorErrorCode === undefined, 'vendor code cleared');
  });

  it('emergency stop while charging: transaction closed as EmergencyStop, connector Faulted', async () => {
    await s.remoteStart(1, TAG);
    await s.expectEvent(status(1, 'Charging'));
    const [transactionId] = s.station.activeTransactions;

    await s.station.fault(1, '601');
    const faulted = await s.expectEvent(status(1, 'Faulted'));
    assert.ok(faulted.type === 'ConnectorStatusChanged' && faulted.vendorErrorCode === '601');

    const tx = (await s.transactions()).find((t) => t.id === transactionId);
    assert.equal(tx?.stopReason, 'EmergencyStop');
    assert.ok(Number(tx.stopValue) >= Number(tx.startValue), 'meter stop recorded');

    await s.station.recover(1);
    await s.expectEvent(status(1, 'Available'));
  });

  it('RemoteStop for a transaction that is not active → SteVe refuses (400)', async () => {
    const message = await s.steveRefuses('/operations/RemoteStopTransaction', {
      chargeBoxIdList: [s.stationId],
      transactionId: 999_999,
    });
    assert.match(message, /not active/);
  });

  it('station offline: Disconnected event; RemoteStart refused by SteVe (400), then the station is back', async () => {
    const drop = s.station.dropFor(10);
    await s.expectEvent((e) => e.type === 'StationDisconnected');

    const message = await s.steveRefuses('/operations/RemoteStartTransaction', start(1, TAG));
    assert.match(message, /online/);

    await drop;
    await s.expectEvent((e) => e.type === 'StationConnected');
  });
});
