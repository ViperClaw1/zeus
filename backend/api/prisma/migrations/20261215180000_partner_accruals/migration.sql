-- Partner share per station and calendar month (spec partner-mode «Расчёт выплат партнёру»).
ALTER TYPE "LedgerKind" ADD VALUE 'partner_share';

-- Monthly station expenses by item (maintenance, upkeep, advertising; no electricity), tiyn.
CREATE TABLE "station_opex" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "station_id" UUID NOT NULL,
  "month" DATE NOT NULL,
  "item" TEXT NOT NULL,
  "amount" BIGINT NOT NULL,
  "created_by" UUID NOT NULL,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "station_opex_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "station_opex_station_id_fkey" FOREIGN KEY ("station_id") REFERENCES "stations"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "station_opex_amount_positive" CHECK ("amount" > 0),
  CONSTRAINT "station_opex_month_first_day" CHECK (EXTRACT(DAY FROM "month") = 1)
);
CREATE INDEX "station_opex_station_id_month_idx" ON "station_opex"("station_id", "month");

-- A closed month: the numbers as they were at closing; the share is posted revenue → partner_payable.
CREATE TABLE "partner_accruals" (
  "station_id" UUID NOT NULL,
  "month" DATE NOT NULL,
  "partner_id" UUID NOT NULL,
  "revenue" BIGINT NOT NULL,
  "opex" BIGINT NOT NULL,
  "rate_bp" INTEGER NOT NULL,
  "share" BIGINT NOT NULL,
  "closed_by" UUID NOT NULL,
  "closed_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "partner_accruals_pkey" PRIMARY KEY ("station_id", "month"),
  CONSTRAINT "partner_accruals_station_id_fkey" FOREIGN KEY ("station_id") REFERENCES "stations"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "partner_accruals_partner_id_fkey" FOREIGN KEY ("partner_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "partner_accruals_share_range" CHECK ("share" >= 0 AND "rate_bp" BETWEEN 0 AND 10000),
  CONSTRAINT "partner_accruals_month_first_day" CHECK (EXTRACT(DAY FROM "month") = 1)
);
CREATE INDEX "partner_accruals_partner_id_idx" ON "partner_accruals"("partner_id");
