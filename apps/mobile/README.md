# Skilient Mobile (Flutter Android)

Native Android client for Skilient ("Prove it. Don't claim it."), built with Flutter, Riverpod 3, GoRouter, and Skilient's Obsidian & Cool Alabaster Liquid Glass design system.

## Architecture

- `lib/core/` — Theme tokens & typography (`Space Grotesk`, `Spectral`, `JetBrains Mono`, `Barlow`), immutable Proto3 JSON domain models, Bearer-authenticated `SkilientRpcClient` (10-min JWT auto-refresh with async lock, `X-Request-Id`, `Idempotency-Key`), `RealtimeSocket` (`user:`, `thread:`, `feed:`, `event:`, typing, live presence), native Android WebP `MediaUploader`, Bearer `PdfDownloader`, `GateState` evaluator, `OfflineCache` (QR tickets, chat drafts, Verified CV & Record snapshots), and shared Liquid Glass widgets.
- `lib/app/` — Root `SkilientApp`, `GoRouter` gate redirector, and 5-tab `ShellScaffold` (`Home`, `Openings`, `Ventures`, `Chat`, `Me`).
- `lib/features/` — Modular student features:
  - `auth` — Sign-in (password / 6-digit email OTP), Sign-up (live HEC domain detection + 6-digit verify), MFA TOTP + backup codes, User Agreement, 6-step Onboarding, Deleting-account lock.
  - `feed` — Ranked University/Global Feed, live `feed:` new-posts pill, Post Composer (WebP photos / polls / events), 1-level Comments, micro-survey (`SurveyStrip`), Leaderboard.
  - `openings` — Openings bento hub, Project Ideas (global list, up/down voting, comments, start venture from idea), Explore, PYMK.
  - `ventures` — Browse/My Ventures, Create Venture, Venture Workspace (Overview, Team + roles + Endorse, Contributions, Deliverables, Updates, Manage), Requests.
  - `chat` — Inbox (filters, max-3 pins, archive, search) and live Conversations (DMs + requests, Venture/Event/Society chats, typing, presence, receipts, reactions, swipe-to-reply, WebP images, drafts).
  - `events` — Societies directory & management, Events discovery/detail/creation, Offline QR Tickets (`qr_flutter`), and CameraX QR Check-in Console (`mobile_scanner` + live `event:` headcount).
  - `profile` — Me Hub, Student Profiles, Skills & Evidence, The Record (sealed entries, email claim, PDF), Credentials, Score & Tier ladder, Signed Verified CV + public `/verify/:code` checker, Friends, Notifications, Settings/Security/Chat/GitHub, Feedback, Appeals.

## Prerequisites

- Flutter `3.47+` / Dart `3.13+`
- OpenJDK `21` (`JAVA_HOME=/usr/lib/jvm/java-21-openjdk`)
- Android SDK (`ANDROID_HOME=/home/aeternum/Android/Sdk`, platform `android-37.0`, `build-tools 36.0.0`)

## Configuration (`--dart-define`)

All endpoints are configurable at compile/run time via `--dart-define`:

| Variable | Default (Android Emulator Local) | Production Value |
| --- | --- | --- |
| `API_BASE_URL` | `http://10.0.2.2:3000` | `https://skilient.com` |
| `REALTIME_URL` | `ws://10.0.2.2:18111/realtime` | `wss://realtime.skilient.com/realtime` |
| `MEDIA_BASE_URL` | `http://10.0.2.2:58100` | `https://skilientsttohnfutbiqx5a.blob.core.windows.net` |

## Running Locally Against `apps/web` + `@skilient/e2e-stack`

1. From the monorepo root, start the backend stack and web BFF (which hosts `/api/mobile/*`):
   ```bash
   pnpm --filter @skilient/e2e-stack serve
   pnpm --filter web dev
   ```
2. Run the app on an Android emulator (uses `10.0.2.2` defaults automatically, with cleartext HTTP enabled in `android/app/src/debug/AndroidManifest.xml`):
   ```bash
   cd apps/mobile
   flutter pub get
   flutter run
   ```
3. Or point at production / staging:
   ```bash
   flutter run \
     --dart-define=API_BASE_URL=https://skilient.com \
     --dart-define=REALTIME_URL=wss://realtime.skilient.com/realtime \
     --dart-define=MEDIA_BASE_URL=https://media.skilient.com
   ```

## Static Analysis & Tests

```bash
cd apps/mobile
flutter analyze
flutter test
```

## Building Android APKs

`android/gradle.properties` configures low-memory Gradle defaults (`-Xmx1024m -XX:MaxMetaspaceSize=384m`, `org.gradle.daemon=false`, `org.gradle.parallel=false`, `org.gradle.workers.max=2`, `kotlin.daemon.jvmargs=-Xmx512m`, `android.builder.sdkDownload=false`) so builds stay safe on 8 GB laptops without triggering SDK/NDK downloads. Keep `GRADLE_USER_HOME` and `PUB_CACHE` on disk (default `~/.gradle` and `~/.pub-cache`), not in RAM-backed `/tmp`.

```bash
cd apps/mobile
# Debug APK
flutter build apk --debug

# Release APKs (split per ABI, R8 minified, resource-shrunk, compressed native libs)
flutter build apk --release --split-per-abi \
  --dart-define=API_BASE_URL=https://skilient.com \
  --dart-define=REALTIME_URL=wss://realtime.skilient.com/realtime \
  --dart-define=MEDIA_BASE_URL=https://skilientsttohnfutbiqx5a.blob.core.windows.net
```
