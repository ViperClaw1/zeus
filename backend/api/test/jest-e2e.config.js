/** E2E against real Postgres + Redis (infra/compose/dev.yml or CI services). */
module.exports = {
  rootDir: '.',
  testRegex: '\\.e2e-spec\\.ts$',
  transform: { '^.+\\.ts$': 'ts-jest' },
  testEnvironment: 'node',
  globalSetup: '<rootDir>/global-setup.js',
  // Hooks boot a full app (Prisma + several Redis connections); 5 s flaked on slow machines.
  testTimeout: 20_000,
};
