# syntax=docker/dockerfile:1
# In-VNet load-runner image for Azure Container Apps (`skilprev-load-runner` in skilient-preview-rg).
# Bundles Node 22, psql, pinned k6 v0.57.0, the load seeder/k6 suite, and a zero-dependency
# Managed Identity Azure Blob uploader. Build from the repository root:
#   docker build -f tools/load/Dockerfile -t ghcr.io/skilient/load-runner:<tag> .

FROM node:22.22.0-bookworm-slim AS deps
WORKDIR /src
RUN corepack enable
COPY . .
# Deploy @skilient/identity's production closure (postgres, hash-wasm, bcryptjs, jose, @skilient/platform,
# @skilient/contracts) into /deps so seed.mjs has its runtime dependencies without Next.js/Playwright/Chromium.
RUN pnpm install --frozen-lockfile --prod --filter "@skilient/identity..." \
 && pnpm --filter @skilient/identity deploy --prod --legacy /deps

FROM node:22.22.0-bookworm-slim AS runner
WORKDIR /app

ARG K6_VERSION=0.57.0
ARG K6_SHA256=49b1072c29d3682a1ea2ec98df9d17f2bd1cfabb27c1c5e01050766848925c74

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl postgresql-client \
 && rm -rf /var/lib/apt/lists/* \
 && curl -fsSL "https://github.com/grafana/k6/releases/download/v${K6_VERSION}/k6-v${K6_VERSION}-linux-amd64.tar.gz" -o /tmp/k6.tar.gz \
 && echo "${K6_SHA256}  /tmp/k6.tar.gz" | sha256sum -c - \
 && tar -xzf /tmp/k6.tar.gz -C /tmp \
 && install -m 0755 "/tmp/k6-v${K6_VERSION}-linux-amd64/k6" /usr/local/bin/k6 \
 && rm -rf /tmp/k6.tar.gz "/tmp/k6-v${K6_VERSION}-linux-amd64" \
 && k6 version

COPY --chown=node:node package.json ./
COPY --from=deps --chown=node:node /deps/node_modules ./node_modules
COPY --chown=node:node apps/web/scripts/load ./apps/web/scripts/load
COPY --chown=node:node apps/web/tests/load ./apps/web/tests/load
COPY --chown=node:node tools/load/entrypoint.sh tools/load/upload-results.mjs ./tools/load/

RUN chmod 0755 /app/tools/load/entrypoint.sh

ENV NODE_ENV=production \
    LOAD_FIXTURES=/tmp/fixtures.json

USER node
ENTRYPOINT ["/app/tools/load/entrypoint.sh"]
