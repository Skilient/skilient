# syntax=docker/dockerfile:1
# Multi-stage Next.js standalone image for Azure Container Apps (`skilient-web`).
# Build from the repository root:
#   docker build -f apps/web/Dockerfile \
#     --build-arg NEXT_PUBLIC_APP_URL=https://skilient.com \
#     --build-arg NEXT_PUBLIC_MEDIA_URL=https://skilientsttohnfutbiqx5a.blob.core.windows.net \
#     --build-arg NEXT_PUBLIC_REALTIME_URL=https://<realtime-fqdn> \
#     --build-arg NEXT_PUBLIC_TURNSTILE_SITE_KEY=<site-key> \
#     --build-arg NEXT_PUBLIC_VAPID_PUBLIC_KEY=<vapid-public-key> \
#     -t ghcr.io/skilient/web:<commit> .

FROM node:22.22.0-bookworm-slim AS build
WORKDIR /src
RUN corepack enable

ARG NEXT_PUBLIC_APP_URL=https://skilient.com
ARG NEXT_PUBLIC_MEDIA_URL=https://skilientsttohnfutbiqx5a.blob.core.windows.net
ARG NEXT_PUBLIC_REALTIME_URL=""
ARG NEXT_PUBLIC_TURNSTILE_SITE_KEY=""
ARG NEXT_PUBLIC_VAPID_PUBLIC_KEY=""
ARG NEXT_PUBLIC_POSTHOG_KEY=""
ARG NEXT_PUBLIC_POSTHOG_HOST=/ingest
ARG NEXT_PUBLIC_SENTRY_DSN=""

ENV DOCKER_BUILD=1 \
    NEXT_TELEMETRY_DISABLED=1 \
    NEXT_PUBLIC_APP_URL=$NEXT_PUBLIC_APP_URL \
    NEXT_PUBLIC_MEDIA_URL=$NEXT_PUBLIC_MEDIA_URL \
    NEXT_PUBLIC_REALTIME_URL=$NEXT_PUBLIC_REALTIME_URL \
    NEXT_PUBLIC_TURNSTILE_SITE_KEY=$NEXT_PUBLIC_TURNSTILE_SITE_KEY \
    NEXT_PUBLIC_VAPID_PUBLIC_KEY=$NEXT_PUBLIC_VAPID_PUBLIC_KEY \
    NEXT_PUBLIC_POSTHOG_KEY=$NEXT_PUBLIC_POSTHOG_KEY \
    NEXT_PUBLIC_POSTHOG_HOST=$NEXT_PUBLIC_POSTHOG_HOST \
    NEXT_PUBLIC_SENTRY_DSN=$NEXT_PUBLIC_SENTRY_DSN

COPY . .
RUN pnpm install --frozen-lockfile --filter "web..." \
 && pnpm --filter web build

# Bookworm slim (non-root) so @sparticuz/chromium can unpack its bundled binary for CV/Record/invoice PDFs.
FROM node:22.22.0-bookworm-slim AS runner
WORKDIR /app
ENV NODE_ENV=production \
    NEXT_TELEMETRY_DISABLED=1 \
    PORT=3000 \
    HOSTNAME=0.0.0.0

# @sparticuz/chromium brings its own libraries for Amazon Linux; on Debian it also needs NSS and expat
# (checked by launching it and printing a PDF inside this image).
RUN apt-get update \
 && apt-get install -y --no-install-recommends libnss3 libexpat1 \
 && rm -rf /var/lib/apt/lists/*

COPY --from=build --chown=node:node /src/apps/web/.next/standalone ./
COPY --from=build --chown=node:node /src/apps/web/.next/static ./apps/web/.next/static
COPY --from=build --chown=node:node /src/apps/web/public ./apps/web/public

USER node
EXPOSE 3000
CMD ["node", "apps/web/server.js"]
