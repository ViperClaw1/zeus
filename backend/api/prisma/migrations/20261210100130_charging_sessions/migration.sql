-- CreateEnum
CREATE TYPE "SessionStatus" AS ENUM ('pending', 'authorized', 'charging', 'stopping', 'completed', 'failed');

-- CreateTable
CREATE TABLE "charging_sessions" (
    "id" UUID NOT NULL,
    "user_id" UUID,
    "station_id" UUID NOT NULL,
    "connector_id" UUID NOT NULL,
    "active_connector_id" UUID,
    "status" "SessionStatus" NOT NULL DEFAULT 'pending',
    "idempotency_key" TEXT NOT NULL,
    "limit_amount" BIGINT,
    "limit_energy_wh" INTEGER,
    "id_tag" TEXT NOT NULL,
    "ocpp_transaction_id" INTEGER,
    "meter_start_wh" INTEGER,
    "energy_wh" INTEGER NOT NULL DEFAULT 0,
    "power_w" INTEGER NOT NULL DEFAULT 0,
    "soc_percent" INTEGER,
    "last_meter_at" TIMESTAMPTZ,
    "cost" BIGINT NOT NULL DEFAULT 0,
    "failure_reason" TEXT,
    "started_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "ended_at" TIMESTAMPTZ,

    CONSTRAINT "charging_sessions_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "charging_sessions_active_connector_id_key" ON "charging_sessions"("active_connector_id");

-- CreateIndex
CREATE INDEX "charging_sessions_user_id_started_at_idx" ON "charging_sessions"("user_id", "started_at");

-- CreateIndex
CREATE UNIQUE INDEX "charging_sessions_user_id_idempotency_key_key" ON "charging_sessions"("user_id", "idempotency_key");

-- CreateIndex
CREATE UNIQUE INDEX "charging_sessions_station_id_ocpp_transaction_id_key" ON "charging_sessions"("station_id", "ocpp_transaction_id");

-- AddForeignKey
ALTER TABLE "charging_sessions" ADD CONSTRAINT "charging_sessions_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "charging_sessions" ADD CONSTRAINT "charging_sessions_station_id_fkey" FOREIGN KEY ("station_id") REFERENCES "stations"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "charging_sessions" ADD CONSTRAINT "charging_sessions_connector_id_fkey" FOREIGN KEY ("connector_id") REFERENCES "connectors"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- Invariants Prisma cannot express (prisma migrate diff ignores CHECKs).
ALTER TABLE "charging_sessions"
  ADD CONSTRAINT "charging_sessions_one_limit" CHECK (("limit_amount" IS NULL) <> ("limit_energy_wh" IS NULL)),
  ADD CONSTRAINT "charging_sessions_active_connector" CHECK ("active_connector_id" IS NULL OR "active_connector_id" = "connector_id");
