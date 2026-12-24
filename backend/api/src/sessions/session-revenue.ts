import { Prisma } from '@prisma/client';

/**
 * Condition on ledger transaction `t` for session `s`: its settlement
 * (`session:<id>:settle`) and its manual refunds (`refund:<refund id>`). Every
 * revenue sum by session uses it, so month close, the partner home, the report
 * and the admin's numbers agree. Both keys hit the unique index.
 */
export const SESSION_MONEY = Prisma.sql`t.idempotency_key IN (
  SELECT 'session:' || s.id || ':settle'
  UNION ALL SELECT 'refund:' || r.id FROM session_refunds r WHERE r.session_id = s.id)`;

/** Ledger key of a manual refund. */
export const refundKey = (refundId: string): string => `refund:${refundId}`;
