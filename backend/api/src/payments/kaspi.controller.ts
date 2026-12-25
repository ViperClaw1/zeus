import { Controller, Get, Header, HttpStatus, Inject, Query, Req } from '@nestjs/common';
import type { Request } from 'express';
import { Public } from '../auth/auth.decorators';
import { ProblemException } from '../common/problem';
import { ENV, type Env } from '../config/env';
import { type KaspiAnswer, KaspiService } from './kaspi.service';

/**
 * Kaspi provider protocol (spec wallet-payments «Kaspi»): no JWT, Kaspi's IPs
 * only. `req.ip` is the client as Caddy saw it (`trust proxy` in app.setup).
 */
@Controller('payments/kaspi')
@Public()
export class KaspiController {
  constructor(
    private readonly kaspi: KaspiService,
    @Inject(ENV) private readonly env: Env,
  ) {}

  /** `unknown` query: Kaspi may add data1…dataN, a DTO with forbidNonWhitelisted would reject them. */
  @Get()
  @Header('Content-Type', 'application/xml; charset=utf-8')
  async handle(@Req() req: Request, @Query() query: Record<string, unknown>): Promise<string> {
    const ip = (req.ip ?? '').replace(/^::ffff:/, '');
    if (!this.env.kaspiAllowedIps.includes(ip)) throw new ProblemException(HttpStatus.FORBIDDEN, 'forbidden');
    return toXml(await this.kaspi.handle(query));
  }
}

export function toXml(a: KaspiAnswer): string {
  const tag = (name: string, value: string | number | undefined) =>
    value === undefined ? '' : `<${name}>${escape(String(value))}</${name}>`;
  return (
    '<?xml version="1.0" encoding="UTF-8"?>' +
    `<response>${tag('txn_id', a.txnId)}${tag('prv_txn', a.prvTxn)}${tag('sum', a.sum)}` +
    `${tag('result', a.result)}${tag('comment', a.comment)}</response>`
  );
}

const escape = (s: string): string =>
  s.replace(/[<>&'"]/g, (c) => ({ '<': '&lt;', '>': '&gt;', '&': '&amp;', "'": '&apos;', '"': '&quot;' })[c]!);
