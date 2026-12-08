# API image. Build context: repo root (deploy.yml, backend.yml, compose/ci.yml).
# Runs `pnpm prisma migrate deploy` (deploy.yml), so pnpm + prisma CLI stay in the image.
FROM node:22-alpine AS build
RUN apk add --no-cache openssl && npm i -g pnpm@9.15.0
WORKDIR /repo
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml tsconfig.base.json ./
COPY backend/api/package.json backend/api/
RUN pnpm install --frozen-lockfile --filter api...
COPY backend/api backend/api
WORKDIR /repo/backend/api
RUN pnpm prisma generate && pnpm build

FROM node:22-alpine
RUN apk add --no-cache openssl && npm i -g pnpm@9.15.0
ENV NODE_ENV=production
WORKDIR /repo
COPY package.json pnpm-lock.yaml pnpm-workspace.yaml ./
COPY backend/api/package.json backend/api/
RUN pnpm install --frozen-lockfile --prod --filter api... && pnpm store prune
COPY backend/api/prisma backend/api/prisma
COPY --from=build /repo/backend/api/dist backend/api/dist
WORKDIR /repo/backend/api
RUN pnpm prisma generate
# Root-owned files are world-readable; the app writes nothing to disk.
USER node
EXPOSE 3000
HEALTHCHECK --interval=10s --timeout=3s --retries=5 CMD wget -qO- http://localhost:3000/health || exit 1
CMD ["node", "dist/main.js"]
