import { Inject, Injectable, Logger, type OnApplicationBootstrap, type OnModuleDestroy } from '@nestjs/common';
import { PushService } from '../push/push.service';
import { AcquirerProvider } from './providers/acquirer.provider';
import { MISMATCH_KINDS, type Mismatch, type MismatchKind, ReconcileRepository } from './reconcile.repository';
import { TopupsService } from './topups.service';

/** A topup the acquirer has not answered for this long is asked again. */
export const STALE_AFTER_MS = 15 * 60_000;
const SWEEP_MS = 5 * 60_000;
const BATCH = 50;
/** Dawn of the project: «all time» for the metric. */
const EPOCH = new Date(0);

/**
 * Spec wallet-payments «Сверка»: stuck `pending` topups are settled with the
 * acquirer's answer; what is still wrong is reported (CLI) and counted (metric → alert).
 * ponytail: an in-process timer like the fiscal sweep; a BullMQ repeatable job once backend/workers exists.
 */
@Injectable()
export class ReconcileService implements OnApplicationBootstrap, OnModuleDestroy {
  private readonly logger = new Logger(ReconcileService.name);
  private timer: NodeJS.Timeout | undefined;

  constructor(
    private readonly repo: ReconcileRepository,
    private readonly topups: TopupsService,
    private readonly push: PushService,
    @Inject(AcquirerProvider) private readonly acquirer: AcquirerProvider | null,
  ) {}

  onApplicationBootstrap(): void {
    if (!this.acquirer) return;
    this.timer = setInterval(() => void this.settlePending().catch((e: unknown) => this.logger.error(e)), SWEEP_MS);
  }

  onModuleDestroy(): void {
    clearInterval(this.timer);
  }

  /** Asks the acquirer about each stale `pending` topup; returns how many got their outcome. */
  async settlePending(now = new Date()): Promise<number> {
    if (!this.acquirer) return 0;
    let settled = 0;
    for (const row of await this.repo.stalePending(new Date(now.getTime() - STALE_AFTER_MS), BATCH)) {
      try {
        const outcome = await this.acquirer.status({ topupId: row.id, amount: row.amount });
        const after = await this.topups.settle(row, outcome);
        if (after.status !== 'pending') settled++;
        // Spec notifications «Ошибка оплаты»: the client left the screen long ago, only a push tells them.
        // A failure answered in the request itself is shown on the screen, no push.
        if (after.status === 'failed' && after.userId)
          await this.push.notify(
            after.userId,
            { kind: 'payment_failed', topupId: after.id },
            `topup.${after.id}.failed`,
          );
      } catch (e) {
        this.logger.warn(`topup ${row.id} not reconciled: ${e instanceof Error ? e.message : String(e)}`);
      }
    }
    return settled;
  }

  report(from: Date, to: Date, now = new Date()): Promise<Mismatch[]> {
    return this.repo.mismatches(from, to, new Date(now.getTime() - STALE_AFTER_MS));
  }

  /** Open mismatches of all time by kind, for the metric. */
  async counts(now = new Date()): Promise<Record<MismatchKind, number>> {
    const counts = Object.fromEntries(MISMATCH_KINDS.map((k) => [k, 0])) as Record<MismatchKind, number>;
    for (const m of await this.report(EPOCH, now, now)) counts[m.kind]++;
    return counts;
  }
}
