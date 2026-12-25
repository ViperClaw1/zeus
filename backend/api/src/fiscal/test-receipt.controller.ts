import { Controller, Get, Header, HttpStatus, Param, ParseUUIDPipe } from '@nestjs/common';
import { Public } from '../auth/auth.decorators';
import { ProblemException } from '../common/problem';
import { kwh, tenge } from '../common/xlsx';
import { FiscalService, type TestReceipt } from './fiscal.service';

/**
 * The page FakeFiscal links to (ADR-0019): what the app opens as «Чек» on
 * dev/staging. Public, as an OFD receipt page is; no personal data on it.
 * 404 unless FISCAL_PROVIDER=fake.
 */
@Controller('test-receipts')
@Public()
export class TestReceiptController {
  constructor(private readonly fiscal: FiscalService) {}

  @Get(':sessionId')
  @Header('Content-Type', 'text/html; charset=utf-8')
  async page(@Param('sessionId', ParseUUIDPipe) id: string): Promise<string> {
    const r = await this.fiscal.testReceipt(id);
    if (!r) throw new ProblemException(HttpStatus.NOT_FOUND, 'not_found');
    return receiptHtml(r);
  }
}

/** Asia/Almaty is UTC+5 (no DST since 2024), as in partners/month.ts. */
const almaty = (d: Date): string => new Date(d.getTime() + 5 * 3600_000).toISOString().slice(0, 16).replace('T', ' ');

export function receiptHtml(r: TestReceipt): string {
  const rows: [string, string][] = [
    ['Чек', r.number ?? ''],
    ['Станция', `ZEUS #${r.stationNumber}${r.address ? `, ${r.address}` : ''}`],
    ['Дата', r.settledAt ? almaty(r.settledAt) : ''],
    ['Энергия', `${kwh(BigInt(r.energyWh))} кВт·ч`],
    ['Тариф', `${tenge(r.pricePerKwh)} ₸ за кВт·ч`],
    ['Итого', `${tenge(r.cost)} ₸`],
  ];
  const body = rows.map(([k, v]) => `<tr><th>${k}</th><td>${escape(v)}</td></tr>`).join('');
  return (
    '<!doctype html><html lang="ru"><head><meta charset="utf-8">' +
    '<meta name="viewport" content="width=device-width,initial-scale=1"><title>Тестовый чек ZEUS</title>' +
    '<style>body{font-family:sans-serif;max-width:420px;margin:24px auto;padding:0 16px}' +
    'th{text-align:left;padding:4px 16px 4px 0;color:#666}p{color:#b00}</style></head><body>' +
    `<h1>ZEUS</h1><p>Тестовый чек: не фискальный документ</p><table>${body}</table></body></html>`
  );
}

const escape = (s: string): string =>
  s.replace(/[<>&"]/g, (c) => ({ '<': '&lt;', '>': '&gt;', '&': '&amp;', '"': '&quot;' })[c]!);
