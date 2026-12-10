/**
 * A station that stays silent about its connectors after a reconnect (some
 * real ones do): the adapter asks with TriggerMessage, so a fault that
 * happened while offline still reaches ocpp.events. Setup and run: see harness.ts.
 */
import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';
import { Scenario, status } from './harness.ts';

const s = new Scenario('RECON', { statusOnReconnect: false });

describe(`statuses after reconnect (${s.stationId})`, () => {
  before(() => s.boot());
  after(() => s.close());

  it('fault while offline → after reconnect the adapter triggers StatusNotification → Faulted arrives', async () => {
    const drop = s.station.dropFor(6);
    await s.expectEvent((e) => e.type === 'StationDisconnected');
    await s.station.fault(2, '612'); // offline: the station only changes its own state
    await drop;
    await s.expectEvent((e) => e.type === 'StationConnected');
    const faulted = await s.expectEvent(status(2, 'Faulted'));
    assert.ok(faulted.type === 'ConnectorStatusChanged' && faulted.vendorErrorCode === '612');
  });
});
