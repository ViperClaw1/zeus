import type { CommandResult, OcppCommand, OcppEvent } from '@zeus/ocpp-contracts';
import type { SteveClient } from './steve.ts';

/**
 * Older commands are answered `Failed: expired`, never sent: the API gives a
 * RemoteStart 60 s (spec charging-session), after that the session is failed
 * and a late start would charge with nobody paying.
 */
export const COMMAND_TTL_MS = 60_000;

/** What goes to the station; `ResendState` the adapter handles itself (main.ts). */
export type StationCommand = Exclude<OcppCommand, { type: 'ResendState' }>;

type Steve = Pick<SteveClient, 'ensureTag' | 'operation'>;

/** One command → its result. Never throws: every failure is a `Failed` result. */
export async function execute(steve: Steve, cmd: StationCommand, now: () => Date): Promise<CommandResult> {
  const result = (status: CommandResult['status'], reason?: string): CommandResult => ({
    correlationId: cmd.correlationId,
    stationId: cmd.stationId,
    type: cmd.type,
    status,
    ...(reason ? { reason } : {}),
    occurredAt: now().toISOString(),
  });
  if (now().getTime() - Date.parse(cmd.issuedAt) > COMMAND_TTL_MS) return result('Failed', 'expired');
  const target = { chargeBoxIdList: [cmd.stationId] };
  try {
    if (cmd.type === 'RemoteStartTransaction') {
      await steve.ensureTag(cmd.idTag);
      const out = await steve.operation(cmd.type, { ...target, connectorId: cmd.connectorId, idTag: cmd.idTag });
      return result(out.status, out.reason);
    }
    const params =
      cmd.type === 'RemoteStopTransaction'
        ? { transactionId: cmd.transactionId }
        : cmd.type === 'Reset'
          ? { resetType: cmd.resetType }
          : { connectorId: cmd.connectorId };
    const out = await steve.operation(cmd.type, { ...target, ...params });
    return result(out.status, out.reason);
  } catch (e) {
    return result('Failed', e instanceof Error && e.name === 'TimeoutError' ? 'timeout' : String(e));
  }
}

/**
 * After a (re)connect, ask the station to resend every connector status
 * (OCPP 1.6 TriggerMessage, no connectorId = all). A real station may not
 * send StatusNotification on reconnect, and the API would keep the statuses
 * from before the drop. The answer arrives as ordinary ConnectorStatusChanged
 * events; a failure is only logged — the next status change heals it.
 */
export async function refreshStatuses(steve: Steve, events: OcppEvent[], log: (msg: string) => void): Promise<void> {
  const stations = events.filter((e) => e.type === 'StationConnected').map((e) => e.stationId);
  await Promise.all(
    stations.map(async (stationId) => {
      const body = { chargeBoxIdList: [stationId], triggerMessage: 'StatusNotification' };
      const out = await steve
        .operation('TriggerMessage', body)
        .catch((e: unknown) => ({ status: 'Failed', reason: String(e) }));
      if (out.status !== 'Accepted')
        log(`TriggerMessage ${stationId} → ${out.status}${out.reason ? ` (${out.reason})` : ''}`);
    }),
  );
}
