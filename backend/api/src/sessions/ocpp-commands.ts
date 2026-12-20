import { Inject, Injectable } from '@nestjs/common';
import { randomUUID } from 'node:crypto';
import type Redis from 'ioredis';
import { REDIS } from '../infra/infra.module';

/**
 * `ocpp.commands` / `ocpp.command-results` of `@zeus/ocpp-contracts` (same
 * reason for the copy as in stations/station-events.ts). For session commands
 * correlationId = the session id: a result finds its session without a lookup table.
 */
export type OcppCommand =
  | { type: 'RemoteStartTransaction'; stationId: string; connectorId: number; idTag: string }
  | { type: 'RemoteStopTransaction'; stationId: string; transactionId: number }
  | { type: 'Reset'; stationId: string; resetType: 'Soft' | 'Hard' }
  | { type: 'UnlockConnector'; stationId: string; connectorId: number };

/** For the adapter, not the station: publish its link and connector statuses again. Has no result. */
type ResendState = { type: 'ResendState'; stationId: string };

export interface CommandResult {
  correlationId: string;
  type: OcppCommand['type'];
  status: 'Accepted' | 'Rejected' | 'Failed';
  reason?: string;
}

const STREAM_MAXLEN = 100_000;
/** The adapter gives SteVe 30 s for the station's answer; plus its poll and the stream hops. */
export const REQUEST_TIMEOUT_MS = 40_000;

@Injectable()
export class OcppCommands {
  /** ponytail: in-process waiters; with several API replicas the result may land on another one — then a Redis reply key per request. */
  private readonly waiting = new Map<string, (r: CommandResult) => void>();

  constructor(@Inject(REDIS) private readonly redis: Redis) {}

  /** Never talks to the station: the CSMS adapter executes it (rule 4, ADR-0012). */
  async send(correlationId: string, cmd: OcppCommand | ResendState): Promise<void> {
    const command = { ...cmd, correlationId, issuedAt: new Date().toISOString() };
    await this.redis.xadd('ocpp.commands', 'MAXLEN', '~', STREAM_MAXLEN, '*', 'command', JSON.stringify(command));
  }

  resendState(stationId: string): Promise<void> {
    return this.send(randomUUID(), { type: 'ResendState', stationId });
  }

  /** Send and wait for the station's answer; no answer in time → `Failed: timeout`. */
  async request(cmd: OcppCommand, timeoutMs = REQUEST_TIMEOUT_MS): Promise<CommandResult> {
    const correlationId = randomUUID();
    let timer: NodeJS.Timeout | undefined;
    const answer = new Promise<CommandResult>((resolve) => {
      this.waiting.set(correlationId, resolve);
      timer = setTimeout(
        () => resolve({ correlationId, type: cmd.type, status: 'Failed', reason: 'timeout' }),
        timeoutMs,
      );
    });
    try {
      await this.send(correlationId, cmd);
      return await answer;
    } finally {
      clearTimeout(timer);
      this.waiting.delete(correlationId);
    }
  }

  /** From the results consumer; true when a `request()` was waiting for it. */
  resolve(r: CommandResult): boolean {
    const waiter = this.waiting.get(r.correlationId);
    waiter?.(r);
    return waiter !== undefined;
  }
}

const TYPES: unknown[] = ['RemoteStartTransaction', 'RemoteStopTransaction', 'Reset', 'UnlockConnector'];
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
