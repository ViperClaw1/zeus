-- Admin toggle «Вкл» (design.md, вопрос 11): a disabled station stays on the map as «Недоступна» and refuses starts.
ALTER TABLE "stations" ADD COLUMN "enabled" BOOLEAN NOT NULL DEFAULT true;

-- Partner company name for the admin panel (вопрос 13); null → the phone is shown.
ALTER TABLE "users" ADD COLUMN "name" TEXT;
