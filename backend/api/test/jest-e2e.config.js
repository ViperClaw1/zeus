/** E2E against real Postgres + Redis (infra/compose/dev.yml or CI services). */
module.exports = {
  rootDir: '.',
  testRegex: '\\.e2e-spec\\.ts$',
  transform: { '^.+\\.ts$': 'ts-jest' },
  testEnvironment: 'node',
  globalSetup: '<rootDir>/global-setup.js',
};
