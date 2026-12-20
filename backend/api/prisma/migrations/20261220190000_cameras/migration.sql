-- Spec cameras: the id is also the stream's path in MediaMTX (ADR-0009). The RTSP source comes with the recorders.
CREATE TABLE "cameras" (
    "id" UUID NOT NULL,
    "station_id" UUID NOT NULL,
    "name" TEXT NOT NULL,
    "created_at" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "cameras_pkey" PRIMARY KEY ("id")
);
CREATE INDEX "cameras_station_id_idx" ON "cameras"("station_id");
ALTER TABLE "cameras" ADD CONSTRAINT "cameras_station_id_fkey"
  FOREIGN KEY ("station_id") REFERENCES "stations"("id") ON DELETE CASCADE ON UPDATE CASCADE;
