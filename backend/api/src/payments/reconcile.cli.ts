/**
 * Payments reconciliation for one Asia/Almaty day (runbooks/payments-reconciliation.md):
 *   pnpm --filter api run ledger:reconcile -- --date=2026-12-25     (yesterday without --date)
 *   docker compose exec api node dist/payments/reconcile.cli.js --date=2026-12-25   (server)
 * First settles stale `pending` topups with the acquirer, then prints what is still wrong.
 * Exit code 2 when something is.
 */
import { Module } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { tenge } from '../common/xlsx';
import { InfraModule } from '../infra/infra.module';
import { PaymentsModule } from './payments.module';
import { ReconcileService } from './reconcile.service';

@Module({ imports: [InfraModule, PaymentsModule] })
class ReconcileModule {}

const DAY_MS = 86_400_000;

/** [00:00, 24:00) of the Almaty day (UTC+5, no DST), as in partners/month.ts. */
export function almatyDay(arg: string | undefined, now = new Date()): [Date, Date] {
  const date = arg ?? new Date(now.getTime() + 5 * 3600_000 - DAY_MS).toISOString().slice(0, 10);
  if (!/^\d{4}-\d{2}-\d{2}$/.test(date) || Number.isNaN(Date.parse(date))) throw new Error('usage: --date=YYYY-MM-DD');
  const from = new Date(`${date}T00:00:00+05:00`);
  return [from, new Date(from.getTime() + DAY_MS)];
}

async function main(): Promise<number> {
  const arg = process.argv.find((a) => a.startsWith('--date='))?.slice('--date='.length);
  const [from, to] = almatyDay(arg);
  const app = await NestFactory.createApplicationContext(ReconcileModule, { logger: ['error', 'warn'] });
  try {
    const service = app.get(ReconcileService);
    const settled = await service.settlePending();
    const found = await service.report(from, to);
    const out = [`${from.toISOString()} … ${to.toISOString()}: settled ${settled} pending topups`];
    for (const m of found) out.push(`${m.kind}\t${m.ref}\t${tenge(m.amount)} ₸\t${m.at.toISOString()}`);
    out.push(found.length ? `${found.length} mismatches` : 'no mismatches');
    process.stdout.write(`${out.join('\n')}\n`);
    return found.length ? 2 : 0;
  } finally {
    await app.close();
  }
}

if (require.main === module) {
  main().then(
    (code) => process.exit(code),
    (e: unknown) => {
      process.stderr.write(`${e instanceof Error ? e.message : String(e)}\n`);
      process.exit(1);
    },
  );
}
