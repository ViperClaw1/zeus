import type { CommandResult, OcppCommand } from '@zeus/ocpp-contracts';
import type { SteveClient } from './steve.ts';

/**
 * Older commands are answered `Failed: expired`, never sent: the API gives a
 * RemoteStart 60 s (spec charging-session), after that the session is failed
 * and a late start would charge with nobody paying.
 */
export const COMMAND_TTL_MS = 60_000;

type Steve = Pick<SteveClient, 'ensureTag' | 'operation'>;

/** One command → its result. Never throws: every failure is a `Failed` result. */
export async function execute(steve: Steve, cmd: OcppCommand, now: () => Date): Promise<CommandResult> {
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
    const out = await steve.operation(cmd.type, { ...target, transactionId: cmd.transactionId });
    return result(out.status, out.reason);
  } catch (e) {
    return result('Failed', e instanceof Error && e.name === 'TimeoutError' ? 'timeout' : String(e));
  }
}
