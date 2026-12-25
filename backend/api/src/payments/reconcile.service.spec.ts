import type { Topup } from '@prisma/client';
import type { AcquirerProvider, ChargeResult } from './providers/acquirer.provider';
import type { Mismatch, ReconcileRepository } from './reconcile.repository';
import { ReconcileService, STALE_AFTER_MS } from './reconcile.service';
import type { TopupsService } from './topups.service';

describe('ReconcileService', () => {
  const now = new Date('2026-12-25T12:00:00Z');
  const row = (id: string) => ({ id, amount: 100_000n, status: 'pending' }) as Topup;

  it('asks the acquirer about each stale topup, settles it; a failing one does not stop the rest', async () => {
    let before: Date | undefined;
    const repo = {
      stalePending: async (b: Date) => ((before = b), [row('a'), row('b'), row('c')]),
    } as unknown as ReconcileRepository;
    const answers: Record<string, ChargeResult | Error> = {
      a: { status: 'succeeded', providerRef: 'r-a' },
      b: new Error('acquirer down'),
      c: { status: 'pending', providerRef: 'r-c', redirectUrl: 'https://3ds' },
    };
    const acquirer = {
      status: async ({ topupId }: { topupId: string }) => {
        const a = answers[topupId]!;
        if (a instanceof Error) throw a;
        return a;
      },
    } as unknown as AcquirerProvider;
    const settled: string[] = [];
    const topups = {
      settle: async (r: Topup, o: ChargeResult) => (settled.push(r.id), { ...r, status: o.status }),
    } as unknown as TopupsService;

    expect(await new ReconcileService(repo, topups, acquirer).settlePending(now)).toBe(1);
    expect(before).toEqual(new Date(now.getTime() - STALE_AFTER_MS));
    expect(settled).toEqual(['a', 'c']);
  });

  it('no acquirer → nothing asked; counts every kind, zero included', async () => {
    const found: Mismatch[] = [
      { kind: 'kaspi_unposted', ref: '1', amount: 1n, at: now },
      { kind: 'kaspi_unposted', ref: '2', amount: 1n, at: now },
      { kind: 'topup_pending', ref: 'x', amount: 1n, at: now },
    ];
    const repo = {
      stalePending: () => Promise.reject(new Error('must not be called')),
      mismatches: async () => found,
    } as unknown as ReconcileRepository;
    const service = new ReconcileService(repo, {} as TopupsService, null);
    expect(await service.settlePending(now)).toBe(0);
    expect(await service.counts(now)).toEqual({
      unbalanced: 0,
      topup_pending: 1,
      topup_unposted: 0,
      kaspi_unposted: 2,
    });
  });
});
