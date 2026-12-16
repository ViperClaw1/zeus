-- Manual payouts to partners (spec partner-mode): accounting transfers, the admin records them.
ALTER TYPE "LedgerKind" ADD VALUE 'partner_payout';

CREATE TABLE "partner_payouts" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "partner_id" UUID NOT NULL,
  "amount" BIGINT NOT NULL,
  -- Bank payment order number: one payout per order and partner.
  "reference" TEXT NOT NULL,
  "paid_on" DATE NOT NULL,
  "created_by" UUID NOT NULL,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "partner_payouts_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "partner_payouts_partner_id_fkey" FOREIGN KEY ("partner_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "partner_payouts_amount_positive" CHECK ("amount" > 0)
);
CREATE UNIQUE INDEX "partner_payouts_partner_id_reference_key" ON "partner_payouts"("partner_id", "reference");
