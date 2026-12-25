// E2E never touches dev data: Postgres `<db>_test`, Redis database 15; never sends real pushes.
const { execSync } = require('node:child_process');

module.exports = async () => {
  const db = new URL(process.env.DATABASE_URL ?? 'postgresql://zeus:zeus@localhost:5432/zeus');
  if (!db.pathname.endsWith('_test')) db.pathname += '_test';
  process.env.DATABASE_URL = db.toString();

  const redis = new URL(process.env.REDIS_URL ?? 'redis://localhost:6379');
  redis.pathname = '/15';
  process.env.REDIS_URL = redis.toString();

  process.env.JWT_ACCESS_SECRET ||= 'e2e-secret'; // `||=`: an empty value from .env counts as unset
  process.env.OTP_TEST_MODE = 'true';
  process.env.NODE_ENV = 'test';
  process.env.PAYMENTS_ACQUIRER = 'fake'; // never a real acquirer from tests (ADR-0018)
  process.env.FISCAL_PROVIDER = 'fake'; // never real receipts from tests (ADR-0019)
  process.env.KASPI_ALLOWED_IPS = '127.0.0.1,::1'; // supertest calls from loopback; Kaspi's IP in prod
  // Never real pushes from tests, even with FCM keys in .env: the fake provider records them.
  for (const k of ['FCM_PROJECT_ID', 'FCM_CLIENT_EMAIL', 'FCM_PRIVATE_KEY']) delete process.env[k];

  execSync('node node_modules/prisma/build/index.js migrate deploy', { stdio: 'inherit', env: process.env });
};
