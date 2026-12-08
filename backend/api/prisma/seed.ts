// `pnpm --filter api prisma db seed`. Phones: comma-separated +7XXXXXXXXXX.
import { PrismaClient, Role } from '@prisma/client';

const prisma = new PrismaClient();

function phones(name: string): string[] {
  return (process.env[name] ?? '')
    .split(',')
    .map((p) => p.trim())
    .filter((p) => /^\+7\d{10}$/.test(p));
}

async function main(): Promise<void> {
  const rows = [
    ...phones('SEED_ADMIN_PHONE').map((phone) => ({ phone, role: Role.admin })),
    ...phones('SEED_PARTNER_PHONE').map((phone) => ({ phone, role: Role.partner })),
  ];
  for (const row of rows) {
    await prisma.user.upsert({
      where: { phone_role: row },
      create: row,
      update: {},
    });
  }
  process.stdout.write(`seeded ${rows.length} users\n`);
}

main()
  .catch((e: unknown) => {
    process.stderr.write(`${String(e)}\n`);
    process.exitCode = 1;
  })
  .finally(() => void prisma.$disconnect());
