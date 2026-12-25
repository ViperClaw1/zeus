/** A paid charging session to fiscalise (spec wallet-payments «Фискальный чек»). Money in tiyn. */
export interface ReceiptRequest {
  /** Our id, sent as the provider's external number: a retry of the same session is the same receipt. */
  sessionId: string;
  /** What the wallet paid. */
  total: bigint;
  energyWh: number;
  pricePerKwh: bigint;
  paidAt: Date;
}

export interface IssuedReceipt {
  /** Fiscal number of the receipt. */
  number: string;
  /** Where the client opens it (the OFD's page for a real provider). */
  url: string;
}

/** A provider that keeps failing gives up after this many tries: the session shows up as stuck (alert). */
export const MAX_ATTEMPTS = 20;

/** Fiscal provider (Webkassa after the contract, ADR-0019). Throws on any failure: the sweep retries. */
export abstract class FiscalProvider {
  abstract readonly name: string;
  abstract issue(r: ReceiptRequest): Promise<IssuedReceipt>;
}

/** 1 313 ₸ always fails: the retry path and the alert can be seen on staging (same sum as FakeAcquirer). */
export const FAKE_FISCAL_FAILS = 131_300n;

/**
 * dev/staging until the Webkassa contract: the receipt is our own test page
 * GET /v1/test-receipts/{sessionId}, marked as not fiscal.
 */
export class FakeFiscal extends FiscalProvider {
  readonly name = 'fake';

  constructor(private readonly publicApiUrl: string) {
    super();
  }

  issue(r: ReceiptRequest): Promise<IssuedReceipt> {
    if (r.total === FAKE_FISCAL_FAILS) return Promise.reject(new Error('fake fiscal: provider unavailable'));
    return Promise.resolve({
      number: `TEST-${r.sessionId.slice(0, 8).toUpperCase()}`,
      url: `${this.publicApiUrl}/v1/test-receipts/${r.sessionId}`,
    });
  }
}
