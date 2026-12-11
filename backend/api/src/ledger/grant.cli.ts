/**
 * Test money for dev/staging until top-ups exist (wallet-payments, Н7):
 *   pnpm --filter api ledger:grant +77001234567 5000        (₸, after `pnpm build` / start:dev)
 *   docker compose exec api node dist/ledger/grant.cli.js +77001234567 5000   (server)
 * Refused unless OTP_TEST_MODE=true, so it never runs against real money.
 */
import { randomUUID } from 'node:crypto';
import { Module } from '@nestjs/common';
import { NestFactory } from '@nestjs/core';
import { InfraModule, PrismaService } from '../infra/infra.module';
import { LedgerModule } from './ledger.module';
import { LedgerService } from './ledger.service';
import { account, grant } from './postings';

@Module({ imports: [InfraModule, LedgerModule] })
class GrantModule {}

async function main(): Promise<void> {
  const [phone, tenge] = process.argv.slice(2);
  if (process.env['OTP_TEST_MODE'] !== 'true') throw new Error('test money only where OTP_TEST_MODE=true');
  if (!phone || !tenge || !/^\d+$/.test(tenge)) throw new Error('usage: grant.cli <phone +7...> <tenge>');
  const app = await NestFactory.createApplicationContext(GrantModule, { logger: false });
  try {
    const user = await app.get(PrismaService).user.findFirst({ where: { phone, role: 'client' } });
    if (!user) throw new Error(`no client with phone ${phone} (log in once in the app first)`);
    const ledger = app.get(LedgerService);
    const amount = BigInt(tenge) * 100n;
    await ledger.post({ idempotencyKey: `grant:${randomUUID()}`, kind: 'adjustment', entries: grant(user.id, amount) });
    process.stdout.write(`${phone}: +${tenge} ₸, wallet ${(await ledger.balance(account.wallet(user.id))) / 100n} ₸\n`);
  } finally {
    await app.close();
  }
}

main().catch((e: unknown) => {
  process.stderr.write(`${e instanceof Error ? e.message : String(e)}\n`);
  process.exit(1);
});
