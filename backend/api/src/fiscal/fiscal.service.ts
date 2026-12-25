import { Inject, Injectable, Logger, type OnApplicationBootstrap, type OnModuleDestroy } from '@nestjs/common';
import { FiscalRepository, type TestReceipt } from './fiscal.repository';
import { FiscalProvider } from './providers/fiscal.provider';

export type { TestReceipt };

const SWEEP_MS = 30_000;
const BATCH = 20;

/**
 * Spec wallet-payments «Фискальный чек»: every paid session gets a receipt,
 * found by a sweep — no job to lose when the API restarts or the provider is down.
 * ponytail: an in-process timer like the sessions sweep; a BullMQ repeatable job once backend/workers exists.
 */
@Injectable()
export class FiscalService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(FiscalService.name);
  private timer: NodeJS.Timeout | undefined;

  constructor(
    private readonly repo: FiscalRepository,
    /** null: no provider configured — receipts wait (production until the Webkassa contract). */
    @Inject(FiscalProvider) private readonly provider: FiscalProvider | null,
  ) {}

  onApplicationBootstrap(): void {
    if (!this.provider) return;
    this.timer = setInterval(() => void this.sweep().catch((e: unknown) => this.logger.error(e)), SWEEP_MS);
  }

  onModuleDestroy(): void {
    clearInterval(this.timer);
  }

  /** One batch; a failed session is tried again after RETRY_AFTER_SEC, at most MAX_ATTEMPTS times. */
  async sweep(): Promise<void> {
    if (!this.provider) return;
    for (const r of await this.repo.claim(BATCH)) {
      try {
        await this.repo.issued(r.sessionId, await this.provider.issue(r));
      } catch (e) {
        const message = e instanceof Error ? e.message : String(e);
        this.logger.warn(`receipt for session ${r.sessionId} failed: ${message}`);
        await this.repo.failed(r.sessionId, message);
      }
    }
  }

  /** The test receipt page's data: only with the fake provider, only once issued. */
  testReceipt(sessionId: string): Promise<TestReceipt | null> {
    return this.provider?.name === 'fake' ? this.repo.testReceipt(sessionId) : Promise.resolve(null);
  }
}
