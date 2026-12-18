-- Spec admin-panel: the accountant role and blocking a user. Expand only: nothing reads them before this release.
ALTER TYPE "Role" ADD VALUE 'accountant';
ALTER TABLE "users" ADD COLUMN "blocked_at" TIMESTAMPTZ;
