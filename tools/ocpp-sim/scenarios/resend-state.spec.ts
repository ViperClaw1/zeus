/**
 * The station was connected before the admin created it: its events were dropped
 * by the API. ResendState brings the link and every connector status again;
 * for a station that is off it must not say «connected».
 */
import assert from 'node:assert/strict';
import { after, before, describe, it } from 'node:test';
import { Scenario, status } from './harness.ts';

const s = new Scenario('RSND');

describe(`resend state (${s.stationId})`, () => {
  before(() => s.boot());
  after(() => s.close());

  it('online → StationConnected and both connectors again', async () => {
    await s.resendState();
    await s.expectEvent((e) => e.type === 'StationConnected');
    const pending = new Set([1, 2]);
    while (pending.size) {
      const e = await s.expectEvent((ev) => [...pending].some((c) => status(c, 'Available')(ev)));
      if (e.type === 'ConnectorStatusChanged') pending.delete(e.connectorId);
    }
  });

  it('offline → statuses only, not connected', async () => {
    s.station.shutdown();
    await s.expectEvent((e) => e.type === 'StationDisconnected');
    await s.resendState();
    await s.expectEvent(status(1, 'Available'));
    await assert.rejects(
      s.expectEvent((e) => e.type === 'StationConnected', 5000),
      /no matching event/,
    );
  });
});
