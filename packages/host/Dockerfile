# syntax=docker/dockerfile:1
# One image for every service and Container App Job (docs/azure/prd.md, "Stack": multi-stage, distroless Node).
# SERVICES picks what a container hosts; JOB picks which job runs (migrate, batch, render, harvest).
# Build from the repository root:
#   docker build -f packages/host/Dockerfile -t ghcr.io/skilient/services:<commit> .

FROM node:22.22.0-bookworm-slim AS build
WORKDIR /src
RUN corepack enable
COPY . .
RUN pnpm install --frozen-lockfile --prod --filter "@skilient/host..." \
 && pnpm --filter @skilient/host bundle \
 && mkdir -p /migrations/platform \
 && cp packages/platform/migrations/*.sql /migrations/platform/ \
 && for svc in identity people content notify trust media messaging work ranking community credentials market billing; do \
      mkdir -p "/migrations/$svc" && cp "services/$svc/migrations/"*.sql "/migrations/$svc/"; \
    done

FROM gcr.io/distroless/nodejs22-debian12:nonroot
WORKDIR /app
COPY --from=build /src/packages/host/dist/ ./
COPY --from=build /migrations/ ./migrations/
ENV NODE_ENV=production PORT=8080 HTTP1_PORT=8081 MIGRATIONS_DIR=/app/migrations
EXPOSE 8080 8081
CMD ["--enable-source-maps", "host.mjs"]
