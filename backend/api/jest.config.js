/** Unit tests: src/**\/*.spec.ts, no database. E2E: test/jest-e2e.config.js. */
module.exports = {
  rootDir: 'src',
  testRegex: '\\.spec\\.ts$',
  transform: { '^.+\\.ts$': 'ts-jest' },
  testEnvironment: 'node',
};
