-- Partner contract PDFs (spec partner-mode «Договор и условия»): private S3 objects, served through the API.
CREATE TABLE "partner_documents" (
  "id" UUID NOT NULL DEFAULT gen_random_uuid(),
  "partner_id" UUID NOT NULL,
  "title" TEXT NOT NULL,
  -- `partners/<partnerId>/<uuid>.pdf`; outside the public `stations/` prefix.
  "object_key" TEXT NOT NULL,
  "size_bytes" INTEGER NOT NULL,
  "created_by" UUID NOT NULL,
  "created_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "partner_documents_pkey" PRIMARY KEY ("id"),
  CONSTRAINT "partner_documents_partner_id_fkey" FOREIGN KEY ("partner_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE INDEX "partner_documents_partner_id_idx" ON "partner_documents"("partner_id");
