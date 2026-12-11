-- Partner's share of session revenue, basis points (expand-only: nullable, no backfill).
ALTER TABLE "stations" ADD COLUMN "partner_rate_bp" INTEGER;
ALTER TABLE "stations" ADD CONSTRAINT "stations_partner_rate_bp_range"
  CHECK ("partner_rate_bp" BETWEEN 0 AND 10000);
