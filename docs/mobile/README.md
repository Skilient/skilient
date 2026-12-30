# The Android app

`apps/mobile` is Skilient for Android, in Flutter. Why it is built this way: [`plan.md`](plan.md). What it says to the server: [`gateway.md`](gateway.md). What is done: [`status.md`](status.md). Accounts and secrets a person must create: [`../azure/setup-checklist.md`](../azure/setup-checklist.md), section 11.

There are three flavors. Each is its own app on the phone, and may talk to one kind of server only (`AppEnv.checkHost`).

| Flavor | Package | Talks to | Built |
| --- | --- | --- | --- |
| `dev` | `com.skilient.app.dev` | your computer, over plain HTTP | on your computer |
| `preview` | `com.skilient.app.preview` | one pull request's preview | by `mobile.yml` |
| `prod` | `com.skilient.app` | skilient.com | not yet (see "How a release will be made") |

## Set up a computer

1. Flutter 3.47.1, the version in `mobile.yml` (`FLUTTER_VERSION`), a JDK 17 or later, and the Android SDK with its licences accepted (`flutter doctor --android-licenses`). `flutter doctor` should be green.
2. `flutter pub get --enforce-lockfile` in `apps/mobile`.
3. For the contracts, the generators and the local server: Node 22 and `pnpm install` at the repository's root.

A build needs a lot of memory. `android/gradle.properties` is sized for 8 GB; on a computer that small, close other programs first or let CI build.

## Run it against the local stack

1. Start the backend, and leave it running: `pnpm --filter @skilient/e2e-stack serve`.
2. In a second terminal, start web with the stack's settings and the gateway on:

   ```bash
   set -a; source <(jq -r '.webEnv | to_entries[] | "\(.key)=\(.value|@sh)"' .e2e-stack.json); set +a
   APP_GATEWAY=on pnpm --filter web dev --port 3000
   ```

3. Let the phone or emulator reach web, realtime and the files on your computer: `for p in 3000 18111 58100; do adb reverse tcp:$p tcp:$p; done`. Do this again after the phone is unplugged.
4. In `apps/mobile`:

   ```bash
   node tool/ci/settings.mjs --flavor dev --out env/dev.json
   flutter run --flavor dev --dart-define-from-file env/dev.json
   ```

Codes sent by email are in Mailpit, http://localhost:58025. `env/*.json` is ignored by git.

Google sign-in and pushes are off in this build. To switch them on, set `GOOGLE_CLIENT_ID` and `ANDROID_GOOGLE_SERVICES_JSON` before running `settings.mjs`, for example `ANDROID_GOOGLE_SERVICES_JSON="$(cat ~/google-services.json)"`. Google also needs your computer's debug key registered for `com.skilient.app.dev` (the checklist's Google step; the key is `~/.android/debug.keystore`, password `android`).

## Tests

In `apps/mobile`:

- `flutter analyze` and `flutter test`. On a small computer, `flutter test --concurrency=1 <file>`.
- Golden images sit in `goldens/` beside the test that makes them, one for light and one for dark. After a wanted change, `flutter test --update-goldens <file>`, then look at each changed image before committing it. A failed comparison leaves the difference in `failures/`, which git ignores.
- `test/support/pump.dart` has `pumpScreen`, `goldenTest` and `expectAccessible` for screens.
- `node --test tool/ci/ci.test.mjs` tests the build scripts.

## Generated files

Never edit these by hand. CI fails when one is out of date.

| Files | Made from | Command |
| --- | --- | --- |
| `lib/gen/` | `packages/contracts/proto/` | `pnpm contracts:gen` |
| `lib/core/refusals/refusal_wording.g.dart` | web's refusal wording | `pnpm --filter web refusals:sync` |
| `lib/core/theme/tokens.g.dart` | `apps/web/app/styles/tokens.css` | `node tool/tokens.mjs` in `apps/mobile` |

`lib/core/theme/icons.g.dart` was generated once and has no command. The launcher icon, splash and status bar icon (`android/app/src/main/res/`) are drawn from `brand/`. The splash colours in `values/colors.xml` and `values-night/colors.xml` are copies of the `bgPage` token.

## How a test build reaches a phone

`mobile.yml` runs on every push to a pull request that touches the app, the gateway, the contracts, identity or notify:

1. It runs the checks.
2. `tool/ci/settings.mjs` writes the build's settings: `https://pr-<n>.skilient.com`, and whatever the secrets allow.
3. `tool/ci/guard.mjs` refuses settings that name anything but this pull request's preview. It reads production's addresses from `production.yml`.
4. Flutter builds the APK. Its build number is the workflow's run number.
5. The guard unpacks the APK and searches every file the same way.
6. The APK goes to the `testers` group in Firebase App Distribution, if the checks passed. Testers get an email the first time, and then install each build from the App Tester app.
7. A comment on the pull request, updated in place, says how to install the build and what is switched off in it.

**This repository is public, so anyone with a GitHub account can download an artifact of a run.** The APK is attached to the run only while it holds no Cloudflare Access token. Once `PREVIEW_APP_ACCESS_ID` and `PREVIEW_APP_ACCESS_SECRET` exist, App Distribution is the only way to get it. Anyone who has such an APK can take the token out of it and reach every preview, so only add testers you would give a preview login to.

Pull requests from forks and Dependabot get the checks, and no build.

## When something doesn't work

- **"App not installed" or a signature conflict:** the build on the phone has another key. Uninstall Skilient Preview, then install again.
- **Nothing loads:** the preview's database may be asleep. Run Actions, Preview sleep, `wake`.
- **"Continue with Google" closes without signing in:** Google answers "cancelled" when it doesn't know the build's key. `adb logcat -s Skilient` then shows `google: closed: ...`. Compare the SHA-1 in the run's summary with the Android OAuth client (the checklist's Google step).
- **A link to a post opens the browser:** Android opens the app only for a host whose `/.well-known/assetlinks.json` names the build's key. On a preview, Cloudflare Access hides that file until the checklist's optional step is done. By hand: the app's settings on the phone, Open by default, Add link.

The app takes over links to the pages it has a screen for: `/post/<id>`, `/events/<id>`, `/events/<id>/ticket` and `/chat/<id>`. Everything else on the site stays in the browser. When the app itself opens a page of the website, it names the browser (`openInBrowser` in `PlatformChannel.kt`), because Android would hand one of those links back to the app.

## How a release will be made

Nothing builds a release yet. What is in place:

- `flutter build appbundle --release --flavor prod` refuses to run without `SK_PROD_KEYSTORE` (the path of a keystore whose key has the alias `prod`) and `SK_PROD_KEYSTORE_PASSWORD`. It never falls back to a debug key.
- `node tool/ci/settings.mjs --flavor prod --out <file>` writes the settings for https://skilient.com, without the Access token.

Still to do, in milestone M5 of the plan and with Ahmed: the Play Console account, a release workflow, `APP_GATEWAY` in production, Play Integrity, the data safety form and the privacy notice. With Play App Signing, Google signs the app with its own key: that key's fingerprints, from Play Console, are the ones Google sign-in and App Links need.

## The app against the real services

`apps/mobile/test/live/` and `apps/mobile/test/features/chat/live/` drive the app's own core through the real gateway to every service: signing up with an emailed code, the gate, a post with a photo, a refusal, a refresh, live chat with its latency, and signing out. They are skipped without a stack. `mobile.yml` runs them in its job "The app on the real services"; on a computer with memory to spare:

```bash
pnpm --filter @skilient/e2e-stack serve                      # in one terminal, until it says it is ready
# in another: the variables under webEnv in .e2e-stack.json, and APP_GATEWAY=on, then
pnpm build && pnpm --filter web start --port 3100
# in a third
pnpm --filter @skilient/e2e-stack app-students http://127.0.0.1:3100 /tmp/live.json
cd apps/mobile && flutter test --concurrency=1 --dart-define-from-file /tmp/live.json test/live test/features/chat/live
```
