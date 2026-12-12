import type Redis from 'ioredis';
import { OcppCommands } from './ocpp-commands';

describe('OcppCommands.request', () => {
  const sent: Record<string, unknown>[] = [];
  const redis = {
    xadd: (...args: string[]) => (
      sent.push(JSON.parse(args.at(-1)!) as Record<string, unknown>),
      Promise.resolve('1-0')
    ),
  } as unknown as Redis;
  const cmd = { type: 'Reset', stationId: 'ST-1', resetType: 'Soft' } as const;

  beforeEach(() => (sent.length = 0));

  it('resolves with the result carrying its correlationId; unrelated results are not consumed', async () => {
    const c = new OcppCommands(redis);
    const pending = c.request(cmd, 5_000);
    await new Promise((r) => setImmediate(r));
    const correlationId = sent[0]!.correlationId as string;
    expect(sent[0]).toMatchObject({ ...cmd, correlationId });
    expect(c.resolve({ correlationId: 'other', type: 'Reset', status: 'Accepted' })).toBe(false);
    expect(c.resolve({ correlationId, type: 'Reset', status: 'Rejected', reason: 'x' })).toBe(true);
    await expect(pending).resolves.toEqual({ correlationId, type: 'Reset', status: 'Rejected', reason: 'x' });
    expect(c.resolve({ correlationId, type: 'Reset', status: 'Accepted' })).toBe(false); // waiter gone
  });

  it('no answer in time → Failed timeout', async () => {
    const r = await new OcppCommands(redis).request(cmd, 10);
    expect(r).toMatchObject({ status: 'Failed', reason: 'timeout' });
  });
});
