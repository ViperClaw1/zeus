-- Spec support-chat: the author edits or deletes own messages (expand only).
-- AlterTable
ALTER TABLE "support_messages" ADD COLUMN     "deleted_at" TIMESTAMPTZ,
ADD COLUMN     "edited_at" TIMESTAMPTZ;
