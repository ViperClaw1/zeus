import { hostname } from 'node:os';
import type { Logger } from '@nestjs/common';
import type Redis from 'ioredis';

/**
 * Consumer-group loop over one Redis stream (ADR-0012). Own pending entries
 * first (a crash before XACK), then new ones; acked after `handle` resolves.
 * A new group starts at the stream head. A blocking read needs its own
 * connection: call `start` with a duplicate. `handle` must not throw for bad
 * input (log and return); a thrown error is logged and the entry is retried
 * after a restart.
 */
export class StreamConsumer {
  private readonly consumer = `${hostname()}-${process.pid}`;
  private running = false;
  private loop: Promise<void> | undefined;
  private conn: Redis | undefined;

  constructor(
    private readonly stream: string,
    private readonly group: string,
    private readonly handle: (json: string) => Promise<void>,
    private readonly logger: Logger,
  ) {}

  async start(conn: Redis): Promise<void> {
    this.conn = conn;
    await this.createGroup();
    this.running = true;
    this.loop = this.run();
  }

  async stop(): Promise<void> {
    this.running = false;
    this.conn?.disconnect();
    await this.loop;
  }

  private async run(): Promise<void> {
    const conn = this.conn!;
    let cursor = '0';
    while (this.running) {
      try {
        const res = (await conn.xreadgroup(
          'GROUP',
          this.group,
          this.consumer,
          'COUNT',
          100,
          'BLOCK',
          5000,
          'STREAMS',
          this.stream,
          cursor,
        )) as [string, [string, string[]][]][] | null;
        const entries = res?.[0]?.[1] ?? [];
        if (cursor === '0' && entries.length === 0) cursor = '>';
        for (const [id, fields] of entries) {
          await this.handle(fields[1] ?? '');
          await conn.xack(this.stream, this.group, id);
        }
      } catch (e) {
        if (!this.running) return;
        // Stream or group gone (FLUSHDB, manual cleanup): recreate, start over.
        if (String(e).includes('NOGROUP')) {
          await this.createGroup().catch(() => undefined);
          cursor = '0';
          continue;
        }
        this.logger.error(e);
        await new Promise((r) => setTimeout(r, 1000));
      }
    }
  }

  private createGroup(): Promise<unknown> {
    return this.conn!.xgroup('CREATE', this.stream, this.group, '0', 'MKSTREAM').catch((e: unknown) => {
      if (!String(e).includes('BUSYGROUP')) throw e;
    });
  }
}

/** A stream entry's JSON object, or null for anything else. */
export function parseObject(json: string): Partial<Record<string, unknown>> | null {
  try {
    const v: unknown = JSON.parse(json);
    return v && typeof v === 'object' ? (v as Partial<Record<string, unknown>>) : null;
  } catch {
    return null;
  }
}
