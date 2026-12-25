-- Spec wallet-payments «Kaspi»: one row per Kaspi pay txn_id (expand only).
-- CreateTable
CREATE TABLE "kaspi_payments" (
    "id" BIGSERIAL NOT NULL,
    "txn_id" TEXT NOT NULL,
    "user_id" UUID,
    "account" TEXT NOT NULL,
    "amount" BIGINT NOT NULL,
    "txn_date" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "kaspi_payments_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "kaspi_payments_txn_id_key" ON "kaspi_payments"("txn_id");

-- AddForeignKey
ALTER TABLE "kaspi_payments" ADD CONSTRAINT "kaspi_payments_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;


ALTER TABLE "kaspi_payments" ADD CONSTRAINT "kaspi_payments_amount_positive" CHECK ("amount" > 0);
