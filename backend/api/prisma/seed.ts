// `pnpm --filter api prisma db seed`. Phones: comma-separated +7XXXXXXXXXX.
import { ConnectorStatus, ConnectorType, PrismaClient, Role } from '@prisma/client';

const prisma = new PrismaClient();

function phones(name: string): string[] {
  return (process.env[name] ?? '')
    .split(',')
    .map((p) => p.trim())
    .filter((p) => /^(\+7\d{10}|\+996\d{9})$/.test(p));
}

async function main(): Promise<void> {
  const rows = [
    ...phones('SEED_ADMIN_PHONE').map((phone) => ({ phone, role: Role.admin })),
    ...phones('SEED_PARTNER_PHONE').map((phone) => ({ phone, role: Role.partner })),
  ];
  for (const row of rows) {
    const name = row.role === Role.partner ? 'ТОО «Тестовый партнёр»' : null;
    await prisma.user.upsert({
      where: { phone_role: row },
      create: { ...row, name },
      update: { name },
    });
  }
  process.stdout.write(`seeded ${rows.length} users\n`);
  const [partnerPhone] = phones('SEED_PARTNER_PHONE');
  const partner = partnerPhone
    ? await prisma.user.findUnique({ where: { phone_role: { phone: partnerPhone, role: Role.partner } } })
    : null;
  await seedStations(partner?.id ?? null);
}

type SeedConnector = [type: ConnectorType, current: 'AC' | 'DC', powerKw: number, status: ConnectorStatus];
type SeedStation = [number, string, string, number, number, string, boolean, SeedConnector[]];

/** Demo stations in Almaty; `SIM-1` is the tools/ocpp-sim default station id. */
const STATIONS: SeedStation[] = [
  [
    1,
    'Манаса',
    'пр. Манаса, 101',
    43.2329,
    76.9051,
    'SIM-1',
    true,
    [
      ['CCS2', 'DC', 60, 'available'],
      ['TYPE2', 'AC', 22, 'occupied'],
    ],
  ],
  [
    2,
    'Mega Alma-Ata',
    'ул. Розыбакиева, 247а',
    43.2018,
    76.8924,
    'ZEUS-0002',
    true,
    [
      ['CCS2', 'DC', 120, 'charging'],
      ['GBT', 'DC', 120, 'charging'],
    ],
  ],
  [3, 'Esentai Mall', 'пр. Аль-Фараби, 77/8', 43.218, 76.9277, 'ZEUS-0003', true, [['TYPE2', 'AC', 22, 'available']]],
  [4, 'Медеу', 'ул. Горная, 465', 43.1575, 77.0587, 'ZEUS-0004', false, [['CCS2', 'DC', 50, 'available']]],
];

/** Demo barriers, one per sheet state (spec stations-map): one number, several, «number later». */
const BARRIERS: Record<number, string[]> = {
  1: ['+77000000001'],
  2: ['+77000000002', '+77000000003'],
  3: [],
};

/** Stations № 1–2 belong to the first seed partner (if any): partner mode has data. */
async function seedStations(partnerId: string | null): Promise<void> {
  for (const [number, name, address, lat, lon, ocppId, online, connectors] of STATIONS) {
    const data = {
      name,
      address,
      lat,
      lon,
      ocppId,
      online,
      pricePerKwh: 12_000n,
      partnerId: number <= 2 ? partnerId : null,
      partnerRateBp: number <= 2 && partnerId ? 7000 : null,
      hasBarrier: number in BARRIERS,
      barrierPhones: BARRIERS[number] ?? [],
    };
    const station = await prisma.station.upsert({ where: { number }, create: { number, ...data }, update: data });
    for (const [i, [type, currentType, powerKw, status]] of connectors.entries()) {
      const key = { stationId: station.id, ocppConnectorId: i + 1 };
      const row = { type, currentType, powerKw, status };
      await prisma.connector.upsert({
        where: { stationId_ocppConnectorId: key },
        create: { ...key, ...row },
        update: row,
      });
    }
  }
  process.stdout.write(`seeded ${STATIONS.length} stations\n`);
}

main()
  .catch((e: unknown) => {
    process.stderr.write(`${String(e)}\n`);
    process.exitCode = 1;
  })
  .finally(() => void prisma.$disconnect());
