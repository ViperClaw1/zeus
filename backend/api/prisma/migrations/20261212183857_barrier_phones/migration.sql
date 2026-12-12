-- AlterTable
ALTER TABLE "stations" ADD COLUMN     "barrier_phones" TEXT[] DEFAULT ARRAY[]::TEXT[],
ADD COLUMN     "has_barrier" BOOLEAN NOT NULL DEFAULT false;
