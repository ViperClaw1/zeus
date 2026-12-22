-- Spec wallet-payments: card top-ups and saved card tokens. New tables only (expand).
-- CreateEnum
CREATE TYPE "TopupStatus" AS ENUM ('pending', 'succeeded', 'failed');

-- CreateEnum
CREATE TYPE "CardBrand" AS ENUM ('visa', 'mastercard', 'unionpay', 'other');

-- CreateTable
CREATE TABLE "topups" (
    "id" UUID NOT NULL,
    "user_id" UUID,
    "idempotency_key" TEXT NOT NULL,
    "amount" BIGINT NOT NULL,
    "saved_card_id" UUID,
    "save_card" BOOLEAN NOT NULL DEFAULT false,
    "status" "TopupStatus" NOT NULL DEFAULT 'pending',
    "provider" TEXT NOT NULL,
    "provider_ref" TEXT,
    "redirect_url" TEXT,
    "failure_code" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "completed_at" TIMESTAMPTZ,

    CONSTRAINT "topups_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "saved_cards" (
    "id" UUID NOT NULL,
    "user_id" UUID NOT NULL,
    "provider" TEXT NOT NULL,
    "token" TEXT NOT NULL,
    "brand" "CardBrand" NOT NULL,
    "last4" TEXT NOT NULL,
    "bank_name" TEXT,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "saved_cards_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "topups_user_id_idempotency_key_key" ON "topups"("user_id", "idempotency_key");

-- CreateIndex
CREATE UNIQUE INDEX "topups_provider_provider_ref_key" ON "topups"("provider", "provider_ref");

-- CreateIndex
CREATE INDEX "saved_cards_user_id_created_at_idx" ON "saved_cards"("user_id", "created_at");

-- AddForeignKey
ALTER TABLE "topups" ADD CONSTRAINT "topups_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "topups" ADD CONSTRAINT "topups_saved_card_id_fkey" FOREIGN KEY ("saved_card_id") REFERENCES "saved_cards"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "saved_cards" ADD CONSTRAINT "saved_cards_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE CASCADE ON UPDATE CASCADE;
