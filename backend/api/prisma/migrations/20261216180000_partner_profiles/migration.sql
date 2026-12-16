-- Partner company details, payout bank account and contract (spec partner-mode «Профиль»); entered by the admin.
CREATE TABLE "partner_profiles" (
  "user_id" UUID NOT NULL,
  "tax_id" TEXT NOT NULL,
  "contact_name" TEXT,
  "email" TEXT,
  "bank_name" TEXT NOT NULL,
  "bank_account" TEXT NOT NULL,
  "contract_number" TEXT NOT NULL,
  "contract_from" DATE NOT NULL,
  "contract_to" DATE,
  "updated_by" UUID NOT NULL,
  "updated_at" TIMESTAMPTZ NOT NULL DEFAULT now(),
  CONSTRAINT "partner_profiles_pkey" PRIMARY KEY ("user_id"),
  CONSTRAINT "partner_profiles_user_id_fkey" FOREIGN KEY ("user_id") REFERENCES "users"("id") ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT "partner_profiles_contract_dates" CHECK ("contract_to" IS NULL OR "contract_to" >= "contract_from")
);
