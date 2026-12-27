### The plan

**Context.**
- Skilient's backend is live on Azure. Only `web` and `realtime` face the internet. Services accept only the callers in their `src/authorize.ts`. The gate (`apps/web/lib/auth/gate.ts`) and the server-side sign-in fields (IP hash, device hash, user agent) live in web.
- Every PR gets an isolated copy at `https://pr-<n>.skilient.com`: its own network, vault and synthetic data, behind Cloudflare Access. Captcha, Google sign-in and push are off there by default.
- Decided: native app (this reverses scope Q36); Android first; v1 is the core student loop; an app gateway inside web; push through FCM with an encrypted payload.
- v1 covers:
  - the welcome pitch, sign-up, sign-in and onboarding;
  - feed, posts, comments, the survey and the photo viewer;
  - chat and notifications;
  - events with free registration and QR tickets (offline);
  - Me: profile, skills, Record, score, CV view and share;
  - friends, explore and basic settings.

  Everything else opens skilient.com in a Custom Tab: hosting or managing events, societies admin, ventures, openings, ideas, GitHub connect, CV editing and PDF, paid tickets, billing.

**§1 Production safety.**
- PR builds are the `preview` flavor, hard-wired to the PR's preview hosts. CI refuses production hosts in a preview build.
- Merging is dark:
  - the gateway returns 404 unless `APP_GATEWAY=on`, set only in `deploy/preview/instance.bicep`;
  - no edits to web's existing sign-in, session or `proxy.ts` (the gate already lets `/api/*` and `/.well-known/*` through, `gate.ts:154`);
  - identity's `SignInWithGoogle` and Turnstile path are unchanged;
  - notify's app branch runs only when its FCM secret and app devices exist;
  - migrations are additive.
- The PR stays a draft until Ahmed says otherwise. The existing suites stay green.

**§2 Testing on the PR.**
- The preview workflow deploys the branch to `pr-<n>`.
- `mobile.yml` runs on PRs touching `apps/mobile/**`, the gateway, `packages/contracts`, notify or identity. It runs analyze, test and the generated-code check, then builds a signed preview APK whose build number is the run number. It uploads the APK to Firebase App Distribution (testers install from App Tester) and as a workflow artifact, and comments on the PR.
- Preview builds send a Cloudflare Access service token (`CF-Access-Client-Id` and `-Secret`, from GitHub secrets `PREVIEW_APP_ACCESS_ID` and `PREVIEW_APP_ACCESS_SECRET`). Realtime preview hosts already bypass Access.
- Caveats for the PR comment:
  - the first call after an idle spell waits 10 to 20 s;
  - a sleeping database needs "Preview sleep → wake";
  - email codes go to Mailpit (`mail-staging.skilient.com`);
  - the seeded demo students can sign in.

**§3 Welcome and onboarding.**
- Before sign-in, five swipeable full-screen pages with Skip. Headlines are in Spectral; the copy comes from `apps/web/content/marketing.ts`:
  1. Your work is your proof: skills come from GitHub and real ventures.
  2. A CV recruiters can verify: signed, with QR and a verify link.
  3. The Record: verified society roles, results and certificates.
  4. Your campus, live: events, tickets, chat with classmates.
  5. Get started: "Continue with Google", "Sign up with your university email", "I have an account".
- Motion is subtle and respects reduced motion. The pages show once.
- After sign-up, the native onboarding steps: university, profile, GitHub ("Connect on the website" or "Skip for now"), skills, looking-for, people.
- Then a native version of the web welcome moment (`apps/web/components/onboarding/welcome-scene.tsx`, `apps/web/app/(app)/onboarding/done/welcome.css`), including the Record claim card.

**§4 Sign-in.**
- **Google:** Android Credential Manager returns a Google ID token whose audience is the existing web client id; there is no WebView, which is why Google failed before.
  - New identity method `SignInWithGoogleIdToken` (caller `web`), taking the token and a nonce. It reuses `googleVerifier`'s checks in `services/identity/src/store/google.ts` (keys, issuer, audience, `email_verified`), checks the nonce, then runs the same account logic as `signInWithGoogle` (`findGoogleAccount`, `linkGoogle`, the signup gates).
  - It needs only `GOOGLE_CLIENT_ID`, which is public; set it in preview's `instance.bicep`.
- **No captcha UI, ever.** Previews already skip captcha (`requireCaptcha` in `packages/platform/src/captcha.ts` skips when no secret is set outside production). For production, Play Integrity:
  - the app requests a token bound to `sha256(email + action)` and sends it as `pi1:<token>`;
  - identity's new `requireHumanCheck` verifies `pi1:` tokens through Google's Play Integrity decode API (app recognised, device integrity, request hash matches; outbound only to `playintegrity.googleapis.com`; config in Key Vault `identity-play-integrity`);
  - every other token goes to the unchanged `requireCaptcha`;
  - it is off until configured.
- **Gateway auth routes** (`/api/app/auth/*`, new files): password, request and confirm an email code, sign up, verify email, Google ID token, reset, refresh, sign out.
  - The app sends a random install id, and the gateway sha256-hashes it as web does with its device cookie.
  - The IP hash and user agent are filled server-side (reuse `apps/web/lib/security/request-meta.ts`). The user agent reads like "Skilient Android <ver> (<model>)".
  - Tokens are kept in `flutter_secure_storage`. A single shared refresh runs on `Unauthenticated`; reuse of an old refresh token returns the user to sign-in.

**§5 Chat.**
- **The socket:** one WebSocket while the app is in the foreground, using the protocol in `services/realtime/src/hub.ts`:
  - an `auth` frame;
  - `user:{id}` for badges and toasts, and `thread:{id}` while a chat is open;
  - `signal` for typing (the hub allows one a second);
  - `presence` and `presence_opt_out`.

  It closes 60 s after the app goes to the background and reconnects with backoff.
- **Typing:** send at most once every 2 s while there is new input. Show "typing…" in the thread and on its row in the list, and hide it 5 s after the last signal or when that person's message arrives.
- **Instant send:** a message appears at once as "sending", carrying the client's idempotency key. It retries automatically after a reconnect and shows "failed, tap to retry" only after that. Then sent, delivered and seen (`MarkThreadDelivered`, read marks, following the read-receipt setting).
- **No gaps:** after a reconnect or resume, fetch messages newer than the last one held for the open thread and refresh the list, because NOTIFY is never replayed.
- **Feel:**
  - a virtualised reversed list, grouped bubbles, date separators, an "N new messages" marker and jump-to-unread;
  - a composer that stays above the keyboard, per-thread drafts and swipe-to-reply;
  - a long-press menu (reply, react, copy, edit, delete, report), double-tap to react, and any single emoji as a reaction;
  - one image per message, with progress;
  - message requests, pins (up to 3), archive and filters.
- **Push** is grouped per thread, never shows while that chat is open, and respects mutes.
- **Budget:** under 300 ms p95 from send to the other phone on Wi-Fi against the preview. An integration test with two clients measures it.

**§6 Backend (dark in production).**
- **Gateway** (`apps/web/lib/app-gateway/`, `apps/web/app/api/app/`):
  - `rpc/[...method]` is a Connect universal handler: `createConnectRouter` plus the fetch adapters in `@connectrpc/connect/protocol`. Each allowed method delegates to `bind()` in `apps/web/lib/services/transport.ts`.
  - Refusals keep their `x-refusal` and `x-refusal-values` metadata (`toServiceError`). The app's `idempotency-key` passes through (`propagate()` in `packages/platform/src/client.ts` keeps a key the caller sets).
  - `allowlist.ts` lists only the student methods v1 uses (from `docs/azure/web-call-map.md`), each tagged `preGate` (auth, gate state, agreement, onboarding, account deletion, `MyAccount`) or `app`.
  - `app` methods are refused until the token's `gate` claim says the user is onboarded, has accepted the agreement and is not deleting (the same decision as `gate.ts`). Accounts that aren't students are refused with `use_website`.
  - The gateway reads only the `Authorization` header, never cookies. It verifies the token with `verifyAccessToken` from `apps/web/lib/services/session.ts`, unchanged.
  - `upload` runs the existing sharp re-encode (`apps/web/lib/images/content-images.ts`), then `uploadFile` (`apps/web/lib/services/media.ts`).
  - `config` returns the realtime and media URLs, the portals flags and `min_build` (env `APP_MIN_BUILD_ANDROID`).
  - `/.well-known/assetlinks.json` serves App Links for `/post/*`, `/events/*` and `/chat/*`, behind the flag.
  - One JSON log line per request (`apps/web/lib/log.ts`).
- **identity:** `SignInWithGoogleIdToken`, and `requireHumanCheck` with `src/domain/play-integrity.ts`. Each gets a budget line, a refusal test and a contract test.
- **notify:**
  - Migration `0008_app_push.sql`: `notify.push_devices` (user, platform, unique `fcm_token`, `p256dh`, `auth`, app version, `last_used_at`, failures), with default-deny row-level security and the `svc_notify` policy as on `push_subscriptions`, plus a refusal test.
  - `SaveAppDevice` and `DeleteAppDevice`.
  - `src/domain/fcm.ts`: the FCM HTTP v1 sender, its OAuth token from a service-account JWT cached about 55 minutes, outbound only to `fcm.googleapis.com` and `oauth2.googleapis.com`.
  - The drain in `src/store/push.ts` encrypts with the existing `encryptPayload` (`src/domain/webpush.ts`) and sends a data-only, high-priority message with `collapse_key` set to `topicFor(...)`. It deletes `UNREGISTERED` devices.
  - Secret `notify-fcm-service-account`: if it is missing, app pushes are dropped and logged.
  - A fake FCM in `test/fakes.ts` that decrypts. Journeys: a grouped chat push; a muted chat gets none; an unregistered device is removed.

**§7 Generators.**
- Dart protobuf and Connect code goes to `apps/mobile/lib/gen/`, checked by `contracts:check`.
- Refusal wording goes to `apps/mobile/lib/core/refusals/refusal_wording.g.dart`.
- Tokens go from `apps/web/app/styles/tokens.css` to `apps/mobile/lib/core/theme/tokens.g.dart`, with a staleness test.
- Fonts are the files behind `apps/web/app/fonts.ts`: Space Grotesk for UI, Spectral for belief moments, JetBrains Mono for proof. Icons are `phosphor_flutter`.

**§8 The app.**
- **Packages:** `connectrpc` (HTTP/2, binary protobuf), `flutter_riverpod`, `go_router`, `flutter_secure_storage`, `web_socket_channel`, Credential Manager or `google_sign_in`, a Play Integrity plugin, `firebase_messaging` with `flutter_local_notifications`, `cryptography`, `image_picker` with `flutter_image_compress`, `cached_network_image`, `url_launcher` (Custom Tabs), `app_links`, `qr_flutter`, `share_plus`, `sentry_flutter`. Versions are pinned.
- **Core:** interceptors (bearer token, shared refresh, request id, idempotency key per user action, refusal mapping, Access headers in the preview flavor); a Dart port of the gate tested against shared JSON vectors exported from web's gate tests; realtime; push (RFC 8291 decryption in the background, notifications tagged per thread); media; theme widgets mirroring `apps/web/components/ui`.
- **Screens** compose calls the way web's `apps/web/lib/data/*` does (for example `content.FeedPage`, then `people.ProfileCards`), in parallel where independent, with profile cards cached.
- Every screen has loading, empty and error states, in light and dark, with TalkBack labels and 48 dp targets.
- Tickets keep the last 10 opened for offline use.
- Tabs: Home, Events, Chat, Me, with the bell and search in the top bar. Out-of-scope areas open skilient.com.

**Milestones.**
- M1: gateway, Google ID token, core, welcome pitch, sign-up and sign-in, onboarding, welcome moment. This is the first build for Ahmed.
- M2: chat and app push.
- M3: feed, posts, comments, survey, photo viewer, notifications, profile.
- M4: events, tickets, Me, friends, explore, settings.
- M5: Play Integrity (dark), hardening, Sentry with scrubbing, the release checklist.
- Not in this PR: iOS, PostHog in the app, the Play production release, a web session handoff.

**Docs to update.**
- `docs/decisions.md`:
  - the native app reverses Q36;
  - Android first;
  - the gateway inside web behind `APP_GATEWAY`, with the gate enforced there;
  - FCM with an encrypted payload, and Firebase as a provider outside Azure;
  - Google by ID token;
  - Play Integrity instead of Turnstile in the app;
  - PR builds through App Distribution against previews only;
  - `min_build` read from a web env var for now.
- `docs/prd/03-goals-non-goals-and-success-metrics.md`: point the non-goal at the decision.
- `docs/azure/prd.md`: "One front door" and "Traffic in and out".
- `docs/azure/preview-envs.md`: the app gateway, `GOOGLE_CLIENT_ID`, the FCM secret, Access for the app.
- `docs/azure/setup-checklist.md`: a "Mobile app" section.
- New `docs/mobile/README.md` and `docs/mobile/status.md`.
- `CLAUDE.md`: code map entries for `apps/mobile/` and `apps/web/lib/app-gateway/`.

**What Ahmed must do by hand.**
- **Firebase:** a project with Android apps `com.skilient.app.preview` and `com.skilient.app`. The service-account key goes in the preview vault as `notify-fcm-service-account`. App Distribution testers, plus a GitHub secret for the distribution service account.
- **Google Cloud** (the web OAuth client's project): Android OAuth clients for both ids, with the SHA-1 of the CI preview signing key and of the release key. Later, the Play Integrity API linked in Play Console.
- **Cloudflare Access:** a service token with a Service Auth rule on `pr-*.skilient.com`, stored in GitHub secrets.
- **A preview signing keystore** in GitHub secrets.
- **Later:** a Play Console account, the data safety form, and a privacy-notice line about Google as the push processor (needs counsel).
