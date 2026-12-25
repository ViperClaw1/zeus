import type { FiscalRepository } from './fiscal.repository';
import { FiscalService } from './fiscal.service';
import { FAKE_FISCAL_FAILS, FakeFiscal, type ReceiptRequest } from './providers/fiscal.provider';
import { receiptHtml } from './test-receipt.controller';

const S1 = '7b1f0f4e-8a4c-4a56-9b8e-2f9d6c1a3e10';
const S2 = '1c2d3e4f-0000-4a56-9b8e-2f9d6c1a3e10';
const req = (sessionId: string, total: bigint): ReceiptRequest => ({
  sessionId,
  total,
  energyWh: 12_345,
  pricePerKwh: 9_000n,
  paidAt: new Date(0),
});

function setup(batch: ReceiptRequest[]) {
  const repo = {
    claim: jest.fn(async () => batch),
    issued: jest.fn(async () => undefined),
    failed: jest.fn(async () => undefined),
  };
  return {
    repo,
    service: (p = new FakeFiscal('https://zeus.kz/api')) => new FiscalService(repo as unknown as FiscalRepository, p),
  };
}

describe('FiscalService (spec wallet-payments «Фискальный чек»)', () => {
  it('issues each claimed session; a failing one is recorded and does not stop the batch', async () => {
    const { repo, service } = setup([req(S1, FAKE_FISCAL_FAILS), req(S2, 50_000n)]);
    await service().sweep();
    expect(repo.failed).toHaveBeenCalledWith(S1, 'fake fiscal: provider unavailable');
    expect(repo.issued).toHaveBeenCalledWith(S2, {
      number: 'TEST-1C2D3E4F',
      url: `https://zeus.kz/api/v1/test-receipts/${S2}`,
    });
  });

  it('no provider configured: nothing is claimed, sessions wait', async () => {
    const { repo } = setup([req(S1, 50_000n)]);
    await new FiscalService(repo as unknown as FiscalRepository, null).sweep();
    expect(repo.claim).not.toHaveBeenCalled();
  });

  it('test receipt page: marked as not fiscal, exact sums, Almaty time, text escaped', () => {
    const html = receiptHtml({
      number: 'TEST-1',
      stationNumber: 24,
      address: 'пр. Абая <1>',
      energyWh: 12_345,
      pricePerKwh: 9_000n,
      cost: 111_105n,
      settledAt: new Date('2026-12-25T10:00:00Z'),
    });
    expect(html).toContain('не фискальный документ');
    expect(html).toContain('ZEUS #24, пр. Абая &lt;1&gt;');
    expect(html).toContain('12.345 кВт·ч');
    expect(html).toContain('90.00 ₸ за кВт·ч');
    expect(html).toContain('1111.05 ₸');
    expect(html).toContain('2026-12-25 15:00');
  });
});
