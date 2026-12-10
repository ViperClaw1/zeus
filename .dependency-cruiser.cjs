/**
 * Dependency rules for backend TypeScript (step `boundaries` of /verify; CI: structure.yml).
 * Flutter import rules: tools/verify/dart_boundaries.py.
 * Run: npx depcruise backend tools/ocpp-sim --config .dependency-cruiser.cjs
 * @type {import('dependency-cruiser').IConfiguration}
 */
module.exports = {
  forbidden: [
    // ── Hygiene ──────────────────────────────────────────────────────────
    {
      name: 'no-circular',
      severity: 'error',
      comment: 'Циклы между модулями ломают DI NestJS и тесты.',
      from: {},
      to: { circular: true },
    },
    {
      name: 'no-orphans',
      severity: 'warn',
      comment: 'Файл никто не импортирует — удалить или подключить.',
      from: {
        orphan: true,
        pathNot: [
          '\\.d\\.ts$',
          '(^|/)tsconfig\\.json$',
          '\\.(spec|e2e-spec)\\.ts$',
          '(^|/)main\\.ts$',
          '(^|/)test/',
          'eslint\\.config',
          'jest\\.config',
          'prisma/seed\\.ts$',
        ],
      },
      to: {},
    },
    { name: 'not-to-unresolvable', severity: 'error', from: {}, to: { couldNotResolve: true } },
    {
      name: 'not-to-test-from-src',
      severity: 'error',
      comment: 'Прод-код не импортирует тесты и фикстуры.',
      from: { pathNot: ['\\.(spec|e2e-spec)\\.ts$', '(^|/)test/'] },
      to: { path: ['\\.(spec|e2e-spec)\\.ts$', '(^|/)test/'] },
    },
    {
      name: 'not-to-dev-dep',
      severity: 'error',
      comment: 'devDependencies только в тестах и инструментах.',
      from: { path: '^backend/[^/]+/src', pathNot: ['\\.(spec|e2e-spec)\\.ts$'] },
      to: { dependencyTypes: ['npm-dev'], pathNot: ['node_modules/@types/'] },
    },
    {
      name: 'no-deprecated-core',
      severity: 'warn',
      from: {},
      to: { dependencyTypes: ['core'], path: '^(punycode|domain|constants|sys|_linklist|_stream_wrap)$' },
    },

    // ── Service boundaries (ADR-0012) ────────────────────────────────────
    {
      name: 'api-not-to-csms',
      severity: 'error',
      comment: 'API общается с CSMS только через Redis Streams.',
      from: { path: '^backend/(api|workers)/' },
      to: { path: '^backend/csms/' },
    },
    {
      name: 'csms-not-to-api',
      severity: 'error',
      comment: 'CSMS не знает о бизнес-логике API.',
      from: { path: '^backend/csms/' },
      to: { path: '^backend/(api|workers)/' },
    },
    {
      name: 'workers-not-to-api-http',
      severity: 'error',
      comment: 'Воркеры используют сервисы, не HTTP-слой.',
      from: { path: '^backend/workers/' },
      to: { path: '^backend/api/.*\\.(controller|guard|dto)\\.ts$' },
    },
    {
      name: 'libs-are-leaves',
      severity: 'error',
      comment: 'libs/* не зависят от приложений.',
      from: { path: '^backend/libs/' },
      to: { path: '^backend/(api|workers|csms)/' },
    },
    {
      name: 'sim-only-contracts',
      severity: 'error',
      comment: 'Симулятор знает только протокол.',
      from: { path: '^tools/ocpp-sim/' },
      to: { path: '^backend/(api|workers|csms)/' },
    },

    // ── Layers inside api (backend/CLAUDE.md) ────────────────────────────
    {
      name: 'controller-no-prisma',
      severity: 'error',
      comment: 'Контроллер → сервис → репозиторий. Prisma только в репозиториях.',
      from: { path: '\\.controller\\.ts$' },
      to: { path: ['@prisma/client', '(^|/)prisma\\.service\\.ts$', '\\.repository\\.ts$'] },
    },
    {
      name: 'no-foreign-repository',
      severity: 'error',
      comment: 'Чужой домен — через его сервис, не через репозиторий.',
      from: { path: '^backend/api/src/([^/]+)/' },
      to: { path: '^backend/api/src/([^/]+)/.*\\.repository\\.ts$', pathNot: '^backend/api/src/$1/' },
    },
    {
      name: 'http-clients-only-in-providers',
      severity: 'error',
      comment: 'Внешние вызовы — только через provider-интерфейсы с fake-реализацией.',
      from: { pathNot: ['/providers/', '^backend/libs/observability/', '\\.(spec|e2e-spec)\\.ts$', '^tools/'] },
      to: { path: 'node_modules/(axios|undici|got|node-fetch|ky|@nestjs/axios)/' },
    },
    {
      name: 'ledger-writers',
      severity: 'error',
      comment: 'Деньги двигаются только из платёжных доменов (ADR-0007).',
      from: {
        path: '^backend/(api|workers)/',
        pathNot: [
          '^backend/(api|workers)/src/(wallet|payments|fiscal|partners|sessions|admin|ledger)/',
          '\\.(spec|e2e-spec)\\.ts$',
          '(^|/)app\\.module\\.ts$',
        ],
      },
      to: { path: ['^backend/libs/ledger/', '^backend/api/src/ledger/'] },
    },
    {
      name: 'partner-not-to-admin',
      severity: 'error',
      comment: 'Партнёрские эндпоинты не используют админские сервисы (изоляция данных).',
      from: { path: '^backend/api/src/partner/' },
      to: { path: '^backend/api/src/(admin|led|cameras)/' },
    },
  ],
  options: {
    doNotFollow: { path: 'node_modules' },
    exclude: { path: ['(^|/)dist/', '(^|/)node_modules/', 'prisma/migrations/', '(^|/)generated/'] },
    tsPreCompilationDeps: true,
    tsConfig: { fileName: 'tsconfig.base.json' },
    enhancedResolveOptions: { exportsFields: ['exports'], conditionNames: ['import', 'require', 'node', 'default'] },
    reporterOptions: { text: { highlightFocused: true } },
  },
};
