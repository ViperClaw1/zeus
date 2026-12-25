-- Spec wallet-payments «Фискальный чек»: receipt of a paid session (expand only).
-- AlterTable
ALTER TABLE "charging_sessions" ADD COLUMN     "receipt_attempts" INTEGER NOT NULL DEFAULT 0,
ADD COLUMN     "receipt_error" TEXT,
ADD COLUMN     "receipt_number" TEXT,
ADD COLUMN     "receipt_tried_at" TIMESTAMPTZ,
ADD COLUMN     "receipt_url" TEXT;


-- The fiscal sweep scans for paid sessions without a receipt.
CREATE INDEX "charging_sessions_receipt_pending_idx" ON "charging_sessions" ("settled_at") WHERE "receipt_url" IS NULL AND "cost" > 0 AND "settled_at" IS NOT NULL;
