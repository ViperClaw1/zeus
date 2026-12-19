-- Spec charging-session (2026-12-19): no limit and no hold, money is taken from the wallet at the end.
-- limit_* and hold_amount stay for sessions started before this release.
ALTER TABLE "charging_sessions" DROP CONSTRAINT "charging_sessions_one_limit";

-- One wallet, one charging at a time. Partial: Prisma cannot express it and ignores it in `migrate diff`.
CREATE UNIQUE INDEX "charging_sessions_one_active_per_user" ON "charging_sessions"("user_id")
  WHERE "active_connector_id" IS NOT NULL;

-- Settlement no longer skips sessions without a hold: the old ones (before the ledger) must not be charged now.
UPDATE "charging_sessions" SET "settled_at" = now()
  WHERE "hold_amount" = 0 AND "settled_at" IS NULL AND "status" IN ('completed', 'failed');
