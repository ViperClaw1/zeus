# ZEUS

An EV-charging network in Almaty: a mobile app for drivers and partners, a web admin panel, and a backend that controls the stations over OCPP.

| | |
| --- | --- |
| Products | iOS/Android mobile app (roles "client" and "partner"), web admin panel (Flutter Web), backend (API + CSMS) |
| Integrations | OCPP 1.6J stations, Kaspi, acquiring bank, Webkassa/OFD (fiscal data operator), 2GIS, SMS, FCM/APNs, security cameras (RTSP), LED controllers |
| MVP timeline | 14 weeks × 40 h, acceptance gates D10 · D30 · D52 · D70 · D86 · D100 |
| Team | F — Flutter (548 h), B — Backend/DevOps (560 h) |
| Status | Plan and architecture agreed; development follows [implementation_plan.md](docs/implementation_plan.md) |

**Features:**

- **Client** — SMS login, station map (2GIS), filters by connector and power, start charging by QR, real-time progress, wallet with top-up via Kaspi and card, fiscal receipts, history, support chat, push notifications.
- **Partner** (same app, separate login) — own stations, statuses, revenue and share, payouts, Excel reports.
- **Admin** (web, 2–3 users) — stations and remote commands, tariffs, users, finance and manual refunds, support, security cameras (live and NVR archive), LED screens (playlist, schedule).

## Architecture

```mermaid
flowchart LR
  subgraph Clients["Flutter · single Dart codebase"]
    APP["Mobile app<br/>client / partner"]
    ADM["Web admin"]
  end
  subgraph Server["Server in KZ · Docker Compose"]
    API["API · NestJS<br/>REST + WebSocket"]
    WRK["Workers · BullMQ"]
    CSMS["CSMS · OCPP 1.6J"]
    VID["MediaMTX"]
    PG[("PostgreSQL 16")]
    RD[("Redis 7.2<br/>queues, streams")]
  end
  ST["Stations"] <-- OCPP / WSS --> CSMS
  APP & ADM -- HTTPS / WSS --> API
  ADM -- WebRTC / HLS --> VID
  VID <-- RTSP --> NVR["NVR, cameras"]
  API <--> PG
  API <--> RD
  CSMS <-- ocpp.events / ocpp.commands --> RD
  WRK <--> RD
  WRK --> EXT["Kaspi, acquirer, Webkassa,<br/>SMS, FCM/APNs, LED cloud"]
  EXT -- Kaspi check / pay --> API
```

- **One Flutter codebase** for the mobile app and the web admin: shared UI kit (`zeus_ui`), models and auth (`zeus_core`), API client generated from OpenAPI (`zeus_api`).
- **API** — business logic, roles, wallet, partner shares, chat, admin operations. **Workers** — everything that calls external systems (payments, receipts, SMS, push, LED), with retries and idempotency.
- **CSMS** holds the WebSocket connections to stations. It talks to the API only via Redis Streams, so a failure on one side does not take down the other.
- **Money** — double-entry ledger in integer tiyn; balance = sum of entries.

Details: [docs/architecture.md](docs/architecture.md) — components, data model, charging and payment flows, environments, security, observability.

```text
apps/mobile          Flutter: client + partner
apps/admin           Flutter Web: admin panel
packages/            zeus_ui · zeus_core · zeus_api (generated)
backend/api          NestJS API
backend/workers      BullMQ workers
backend/csms         CSMS (OCPP 1.6J)
backend/libs/        ledger · ocpp-contracts · observability
infra/               compose · docker · mediamtx · monitoring
tools/ocpp-sim       station simulator for CI
docs/                plan, architecture, ADRs, specs, runbooks
```

## Key engineering decisions

| Decision | Why | ADR |
| --- | --- | --- |
| Monorepo: Flutter (melos) + Node (pnpm) | One API change = one PR with contract, backend and client | [0001](docs/adr/0001-monorepo.md) |
| Flutter for both mobile and admin | One frontend developer, shared UI kit and API client | [0002](docs/adr/0002-flutter-mobile-and-admin.md) |
| One app with client/partner roles | One build, one store release, shared map and stations | [0003](docs/adr/0003-single-app-with-roles.md) |
| NestJS + PostgreSQL + Redis | Typing, modularity, transactions for money, queues and bus in a single Redis | [0004](docs/adr/0004-backend-stack.md) |
| Open-source CSMS (CitrineOS or SteVe) | Ready protocol implementation instead of writing one from scratch; choice made by a spike in W1 | [0005](docs/adr/0005-csms-open-source-base.md) |
| Contract-first OpenAPI | Client is generated; CI catches front/back drift | [0006](docs/adr/0006-openapi-contract-first.md) |
| Ledger, tiyn, idempotency | No float money, a repeated Kaspi callback never credits twice, reconciliation in minutes | [0007](docs/adr/0007-wallet-ledger.md) |
| Hosting in Kazakhstan | KZ personal data law, low latency to stations | [0008](docs/adr/0008-hosting-kazakhstan.md) |
| Cameras via MediaMTX, archive on NVR | RTSP → WebRTC/HLS without our own video server or storage | [0009](docs/adr/0009-video-mediamtx.md) |
| LED via vendor cloud, admin only | No custom controller protocol; partners have no LED | [0010](docs/adr/0010-led-vendor-cloud.md) |
| Riverpod + feature-first in Flutter | Predictable state, testability, uniform feature structure | [0011](docs/adr/0011-flutter-architecture.md) |
| Redis Streams between API and CSMS, WebSocket to clients | Decoupling, command retries, live charging progress | [0012](docs/adr/0012-realtime-and-csms-bus.md) |
| iOS builds in Codemagic | No macOS on the team | [0013](docs/adr/0013-ios-builds-codemagic.md) |

## Quick start

**Requirements:** Flutter (stable) + Dart 3.8+, Node 22, pnpm 9, Docker, JDK 17 (Android). iOS is built in Codemagic.

```bash
git clone <repo-url> zeus && cd zeus
cp .env.example .env                              # fill in dev keys

# Infrastructure: PostgreSQL, Redis (+ MediaMTX: --profile video)
docker compose -f infra/compose/dev.yml up -d     # port 5432 taken by a local Postgres? PG_PORT=5433 + same port in DATABASE_URL

# Backend (scripts read the root .env)
pnpm install
pnpm --filter api prisma migrate dev
pnpm --filter api prisma db seed                  # admin/partner from SEED_ADMIN_PHONE, SEED_PARTNER_PHONE
pnpm --filter api start:dev                       # API on :3000, health: curl localhost:3000/health
pnpm --filter csms start:dev                      # CSMS on :8180 (ws://localhost:8180/ocpp)
pnpm --filter workers start:dev

# Flutter
dart pub global activate melos
melos bootstrap
melos run gen                                     # build_runner + zeus_api from OpenAPI
cd apps/mobile && flutter run --flavor staging -t lib/main_staging.dart --dart-define=DGIS_KEY=<key>
cd apps/admin  && flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:3000/v1

# Virtual station instead of a real one
pnpm --filter ocpp-sim start -- --station SIM-001 --connectors 2
```

In dev, `OTP_TEST_MODE=true`: the SMS code is `000000`.

**Checks before push** (same as CI) — `tools/verify/verify.sh`, or step by step:

```bash
melos run format:check && melos run analyze && melos run test
pnpm -r lint && pnpm -r typecheck && pnpm -r test
npx @stoplight/spectral-cli lint docs/specs/api/openapi.yaml
```

Working rules — [CONTRIBUTING.md](CONTRIBUTING.md). AI agents (Claude Code, Cursor) read [CLAUDE.md](CLAUDE.md), skills in `.claude/skills/`, rules in `.cursor/rules/`.

## Documentation

| Document | Contents |
| --- | --- |
| [implementation_plan.md](docs/implementation_plan.md) | Phases, weekly tasks, F/B hours, gates, customer dependencies, risks |
| [architecture.md](docs/architecture.md) | Components, stack, data model, key flows, environments, security |
| [adr/](docs/adr/README.md) | 13 architecture decisions and a template for new ones |
| [specs/](docs/specs/README.md) | 10 feature specs with acceptance criteria and hours |
| [specs/api/openapi.yaml](docs/specs/api/openapi.yaml) | API contract — the single source of truth |
| [runbooks/](docs/runbooks/README.md) | Deploy and rollback, station offline, payment reconciliation, backups, store release |
| [ci.md](docs/ci.md) | PR checks, delivery, secrets |
| [CONTRIBUTING.md](CONTRIBUTING.md) | Branches, commits, PRs, review |

## Results

The project is in development. What counts as the result at D100 (acceptance criteria are in the specs):

- The app is published in the App Store and Google Play; the web admin runs on the customer's domain.
- A real ZEUS station completes the full cycle: QR → start → live progress → stop → wallet charge → fiscal receipt.
- Top-up via Kaspi and card; repeated callbacks do not duplicate credits; the ledger matches bank statements.
- A partner sees only their own stations, revenue and share; the admin manages stations, tariffs, refunds, cameras and LED.
- Pilot on the customer's stations with no critical bugs; monitoring, alerts and backups work; access and documentation handed over.

## Known limitations & next steps

**Agreed MVP simplifications** (these are requirements, not gaps; [plan §7](docs/implementation_plan.md#7-согласованные-упрощения)):

- Open-source CSMS, OCPP 1.6J; OCPP 2.0.1 later.
- Cameras: archive stays on the NVR, the only alarm is "no signal", no video analytics.
- LED: admin only, via the vendor cloud, no display schedules/charts.
- Refunds are manual from the admin panel; partner payouts are transferred by accounting.
- Routing via an "Open in 2GIS" button; partner reports in Excel; single server; basic load test.

**Open questions:** CSMS choice after the spike (ADR-0005 — `Proposed`); camera and LED specs stay `Draft` until hardware APIs/models are received; customer answers on the acquirer, OFD and the legal entity for the stores.

**After D100** (separate estimate): video analytics, LED display charts, Live Activity (iOS), automatic refunds and payouts, OCPP 2.0.1, connector reservation.

## Further reading

- [OCPP 1.6J](https://openchargealliance.org/protocols/open-charge-point-protocol/) — Open Charge Alliance
- [CitrineOS](https://citrineos.github.io/) · [SteVe](https://github.com/steve-community/steve) — CSMS candidates
- [MediaMTX](https://github.com/bluenviron/mediamtx) — RTSP → WebRTC/HLS video gateway
- [2GIS SDK](https://docs.2gis.com/) · [Webkassa](https://webkassa.kz/)
- [Riverpod](https://riverpod.dev/) · [melos](https://melos.invertase.dev/) · [NestJS](https://docs.nestjs.com/) · [Prisma](https://www.prisma.io/docs)
- [ADR](https://adr.github.io/) — architecture decision record format

## Licence

Proprietary software, all rights reserved — see [LICENSE](LICENSE). Use, copying and distribution only under a written agreement with the rights holder.

Third-party components are distributed under their own licences — [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

## Copyright

© 2026 ZEUS Energy. All rights reserved.

Developed by team F (Flutter) and B (Backend/DevOps) under contract with ZEUS Energy. Exclusive rights to the code, documentation and build artifacts pass to the customer to the extent and within the time frames set by the contract.
