-- AlterTable
ALTER TABLE "charging_sessions" ADD COLUMN     "hold_amount" BIGINT NOT NULL DEFAULT 0,
ADD COLUMN     "price_per_kwh" BIGINT NOT NULL DEFAULT 0,
ADD COLUMN     "settled_at" TIMESTAMPTZ,
ADD COLUMN     "stop_reason" TEXT;
