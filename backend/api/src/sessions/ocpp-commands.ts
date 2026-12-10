import { Inject, Injectable } from '@nestjs/common';
import type Redis from 'ioredis';
import { REDIS } from '../infra/infra.module';

/**
 * `ocpp.commands` / `ocpp.command-results` of `@zeus/ocpp-contracts` (same
 * reason for the copy as in stations/station-events.ts). correlationId = the
 * session id: a result finds its session without a lookup table.
 */
export type OcppCommand =
  | { type: 'RemoteStartTransaction'; stationId: string; connectorId: number; idTag: string }
  | { type: 'RemoteStopTransaction'; stationId: string; transactionId: number };

export interface CommandResult {
  correlationId: string;
  type: OcppCommand['type'];
  status: 'Accepted' | 'Rejected' | 'Failed';
  reason?: string;
}

const STREAM_MAXLEN = 100_000;

@Injectable()
export class OcppCommands {
  constructor(@Inject(REDIS) private readonly redis: Redis) {}

  /** Never talks to the station: the CSMS adapter executes it (rule 4, ADR-0012). */
  async send(sessionId: string, cmd: OcppCommand): Promise<void> {
    const command = { ...cmd, correlationId: sessionId, issuedAt: new Date().toISOString() };
    await this.redis.xadd('ocpp.commands', 'MAXLEN', '~', STREAM_MAXLEN, '*', 'command', JSON.stringify(command));
  }
}

const TYPES: unknown[] = ['RemoteStartTransaction', 'RemoteStopTransaction'];
const STATUSES: unknown[] = ['Accepted', 'Rejected', 'Failed'];

export function parseCommandResult(r: Partial<Record<string, unknown>>): CommandResult | null {
  if (typeof r.correlationId !== 'string' || !TYPES.includes(r.type) || !STATUSES.includes(r.status)) return null;
  return {
    correlationId: r.correlationId,
    type: r.type as CommandResult['type'],
    status: r.status as CommandResult['status'],
    ...(typeof r.reason === 'string' ? { reason: r.reason } : {}),
  };
}
