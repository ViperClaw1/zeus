-- CreateTable
CREATE TABLE "session_refunds" (
    "id" UUID NOT NULL,
    "session_id" UUID NOT NULL,
    "idempotency_key" TEXT NOT NULL,
    "amount" BIGINT NOT NULL,
    "reason" TEXT NOT NULL,
    "actor_id" UUID NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "session_refunds_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "session_refunds_idempotency_key_key" ON "session_refunds"("idempotency_key");

-- CreateIndex
CREATE INDEX "session_refunds_session_id_idx" ON "session_refunds"("session_id");

-- AddForeignKey
ALTER TABLE "session_refunds" ADD CONSTRAINT "session_refunds_session_id_fkey" FOREIGN KEY ("session_id") REFERENCES "charging_sessions"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
