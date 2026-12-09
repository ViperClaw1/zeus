-- CreateEnum
CREATE TYPE "ConnectorType" AS ENUM ('CCS2', 'TYPE2', 'GBT', 'CHADEMO');

-- CreateEnum
CREATE TYPE "CurrentType" AS ENUM ('AC', 'DC');

-- CreateEnum
CREATE TYPE "ConnectorStatus" AS ENUM ('available', 'occupied', 'charging', 'faulted', 'unavailable', 'offline');

-- CreateTable
CREATE TABLE "stations" (
    "id" UUID NOT NULL,
    "number" INTEGER NOT NULL,
    "name" TEXT NOT NULL,
    "address" TEXT,
    "lat" DOUBLE PRECISION NOT NULL,
    "lon" DOUBLE PRECISION NOT NULL,
    "ocpp_id" TEXT NOT NULL,
    "online" BOOLEAN NOT NULL DEFAULT false,
    "price_per_kwh" BIGINT NOT NULL,
    "idle_fee_per_minute" BIGINT,
    "photos" TEXT[],
    "partner_id" UUID,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "stations_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "connectors" (
    "id" UUID NOT NULL,
    "station_id" UUID NOT NULL,
    "ocpp_connector_id" INTEGER NOT NULL,
    "type" "ConnectorType" NOT NULL,
    "current_type" "CurrentType" NOT NULL,
    "power_kw" DOUBLE PRECISION NOT NULL,
    "status" "ConnectorStatus" NOT NULL DEFAULT 'unavailable',

    CONSTRAINT "connectors_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "stations_number_key" ON "stations"("number");

-- CreateIndex
CREATE UNIQUE INDEX "stations_ocpp_id_key" ON "stations"("ocpp_id");

-- CreateIndex
CREATE INDEX "stations_partner_id_idx" ON "stations"("partner_id");

-- CreateIndex
CREATE UNIQUE INDEX "connectors_station_id_ocpp_connector_id_key" ON "connectors"("station_id", "ocpp_connector_id");

-- AddForeignKey
ALTER TABLE "stations" ADD CONSTRAINT "stations_partner_id_fkey" FOREIGN KEY ("partner_id") REFERENCES "users"("id") ON DELETE SET NULL ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "connectors" ADD CONSTRAINT "connectors_station_id_fkey" FOREIGN KEY ("station_id") REFERENCES "stations"("id") ON DELETE CASCADE ON UPDATE CASCADE;
