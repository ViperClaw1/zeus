# CSMS adapter image (SteVe <-> Redis Streams, ADR-0005). Build context: repo root.
# No build step: Node 24 runs the TypeScript sources directly (type stripping).
# SteVe itself runs from its own image (infra/compose/*.yml), not from this one.
FROM node:24-alpine
RUN npm i -g pnpm@9.15.0
ENV NODE_ENV=production
WORKDIR /repo
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml tsconfig.base.json ./
COPY backend/csms/package.json backend/csms/
COPY backend/libs/ocpp-contracts/package.json backend/libs/ocpp-contracts/
RUN pnpm install --frozen-lockfile --prod --filter csms... && pnpm store prune
COPY backend/libs/ocpp-contracts/src backend/libs/ocpp-contracts/src
COPY backend/csms/src backend/csms/src
WORKDIR /repo/backend/csms
USER node
EXPOSE 8181
HEALTHCHECK --interval=10s --timeout=3s --retries=5 CMD wget -qO- http://localhost:8181/health || exit 1
CMD ["node", "src/main.ts"]
