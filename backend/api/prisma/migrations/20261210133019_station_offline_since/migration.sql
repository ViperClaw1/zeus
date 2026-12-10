-- AlterTable
ALTER TABLE "stations" ADD COLUMN     "offline_since" TIMESTAMPTZ;

-- Backfill: stations already offline start their 10 minutes now.
UPDATE "stations" SET "offline_since" = now() WHERE NOT "online";
