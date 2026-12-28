# The app gateway's contract

What the Android app and `apps/web/app/api/app/**` agree on. W-gateway builds the server side and W-core the client side from this page, so a change here is made by the lead, for both. The reasons are in `docs/mobile/plan.md` §4 and §6.

Every route is under `https://<web host>/api/app` and answers 404 with no body unless `APP_GATEWAY=on`. The gateway reads the `Authorization` header only, never a cookie, and sets none.

## Headers

| Header | From | Meaning |
| --- | --- | --- |
| `authorization: Bearer <access token>` | app | Missing on the sign-in routes and `config`. |
| `x-request-id` | gateway, on every answer | The id in the gateway's log line and in the services'. `proxy.ts` makes it and replaces one the app sends, so the app shows the id from the answer; its own only labels a call that got none. |
| `idempotency-key` | app, on every write | A UUID that stays the same when the same action is retried. Passed through to the service. |
| `user-agent` | app | `Skilient Android <version> (<model>)`. Cut to 512 characters. Shown in the person's device list, never trusted. |
| `x-app-build` | app | The build number, for the log line only. |
| `CF-Access-Client-Id`, `CF-Access-Client-Secret` | app, preview flavor only | Cloudflare Access takes them; the gateway never sees a reason to read them. |

## `POST /api/app/rpc/<package.Service>/<Method>`

The Connect protocol, unary, binary protobuf (JSON is accepted too, for tests). Reads may use POST only.

A refusal is an ordinary Connect error whose metadata has:

- `x-refusal`: the service's reason code, unchanged;
- `x-refusal-service`: the service's name (`people`), or `app` for the gateway's own;
- `x-refusal-values`: the JSON array of values, unchanged;
- `x-request-id`.

The allowlist (`apps/web/lib/app-gateway/allowlist.ts`) gives each method one of three tags: `public` (no token needed: what the sign-up screens read, such as `ListUniversities` and the agreement), `preGate` (any signed-in student: the gate state, the agreement, onboarding, two-factor, account deletion, `MyAccount`) or `app` (a student whose stage is `ready`).

The gateway's own refusals (`x-refusal-service: app`):

| Reason | Code | When | Values |
| --- | --- | --- | --- |
| `token_invalid` | `unauthenticated` | No token, or one that is expired, forged or revoked. The app refreshes once and repeats the call. | none |
| `gate` | `failed_precondition` | An `app` method while the account's stage isn't `ready`. | the stage (`appStage` in `apps/web/lib/app-gateway/gate.ts`) |
| `use_website` | `permission_denied` | A `preGate` or `app` method, for an account that isn't a student. | none |
| `not_available` | `unimplemented` | The method isn't in the allowlist. | none |

An account that still owes its two-factor code may call only `GetGateState`, `MyAccount`, `VerifyTotp` and `UseBackupCode`: every other `preGate` method answers `gate` with `two_factor`, so a password alone can't delete an account. `DeleteAppDevice` is `preGate`, so sign-out can always stop pushes; the app calls it before `signout`.

The gate is read from the token, so after a call that moves it (the agreement, a finished onboarding, a deletion) the app reads `GetGateState` until the change shows, then refreshes. The gateway fills in `ip_hash` and `user_agent` wherever a request has them, whatever the app sent.

A service's `user_token_invalid` is passed on as `unauthenticated` with the service's own reason: the app treats every `unauthenticated` the same way.

## `POST /api/app/auth/*`

JSON in and out, at most 16 KB. The gateway adds the IP hash, the device hash (sha256 of `install_id`) and the user agent. Field names are snake_case. `integrity_token` is empty, or `pi1:<token>` once Play Integrity is on; it is passed on as the captcha token.

| Route | Body | Answer |
| --- | --- | --- |
| `password` | `email`, `password`, `install_id`, `integrity_token` | session |
| `code/request` | `email`, `integrity_token`, `verify` (true resends the sign-up code) | `{}` |
| `code/confirm` | `email`, `code`, `install_id` | session |
| `signup` | `full_name`, `email`, `password`, `university_id` (or empty), `accept_agreement` (must be true), `integrity_token` | `{}` |
| `verify-email` | `email`, `code` | session |
| `google` | `id_token`, `nonce`, `accept_agreement`, `install_id` | session, plus `new_account` |
| `reset/request` | `email`, `integrity_token` | `{}` |
| `reset/confirm` | `token`, `new_password` | session |
| `refresh` | `refresh_token` | session |
| `signout` | none; needs the access token | `{}` |

- **Session:** `{"session": {"access_token": "...", "refresh_token": "...", "expires_in_seconds": 600}}`.
- **Agreement:** the gateway asks identity for the current version and sends that when `accept_agreement` is true, as web does.
- **Nonce:** the app makes a new random value for each attempt, gives Google its SHA-256 in lower-case hex, and sends the value itself in `nonce`.
- **Refresh:** identity rotates the token; an old one is refused after ten seconds and ends the session. `401` with reason `session_ended` means sign in again; `503` means keep the tokens and try later.
- **Integrity:** the token is bound to its request by a hash, the SHA-256 in lower-case hex of `<email, trimmed and lower-cased>:<action>`. The actions are `sign_up`, `sign_in`, `email_code` and `password_reset`, one for each of identity's methods that takes a captcha token.
- The gateway never asks for a code on its own: once a captcha is configured, identity refuses a request without a token, and an integrity token made for `sign_in` isn't valid for `email_code`.
- `password_reset` checks an integrity token only when one is sent, because web sends none today. The app always sends one when it has one.
- Two-factor (`VerifyTotp`, `UseBackupCode`) goes through `rpc`: its reply carries the new session.

An error has the status that fits (400, 401, 403, 409, 412, 429, 503) and the body:

```json
{ "error": { "service": "identity", "reason": "invalid_credentials", "message": "That email and password don't match.", "values": [], "retry_after_seconds": 0 }, "request_id": "..." }
```

`message` is web's wording for the same case (`apps/web/lib/actions/auth.ts`), so the app shows it as it is and decides on `reason`. Reasons that need the app to do something: `email_not_confirmed` (the app asks for a new code itself, with `code/request` and `verify: true`, then opens the code screen), `slow_down` (wait `retry_after_seconds`), `choose_university` (`values` is empty; the app lists them with `ListUniversities`), `already_registered`, `breached_password`, `captcha_required`, `account_banned`, `too_many_attempts`, `invalid_code`, `google_domain`, `google_unavailable`, `invalid_input` (`values` names the fields).

Passwords, codes and tokens are never logged. The idempotency key is passed on for `signup`, `code/request` and `reset/request`, and not for the routes that answer with a session: identity never repeats one.

## `POST /api/app/upload?kind=post|chat|avatar|cover&thread=<uuid>`

The body is the image's bytes (JPEG, PNG or WebP, at most 5 MB; 8 MB for a cover) with its `content-type`. `thread` is required for `chat`. The access token must be a ready student's, or for `avatar` and `cover` one who is still onboarding. Answers `{"path": "...", "width": 1200, "height": 800}`; errors have the same shape as above with service `app` and reason `not_an_image`, `too_large` or `upload_failed`.

## `GET /api/app/config`

No token. Cached for a minute.

```json
{ "realtime_url": "https://pr-1-rt.skilient.com", "media_url": "https://...", "min_build": 0, "portals": { "recruiter": false, "university": false } }
```

## Realtime

Not through the gateway: the app opens `wss://<realtime_url host>/realtime` and speaks the protocol at the top of `services/realtime/src/hub.ts`, with the access token in the `auth` frame.

## The app's native channel

`MethodChannel('com.skilient.app/platform')`: W-ci writes the Kotlin side, W-core the Dart side.

| Method | Arguments | Result |
| --- | --- | --- |
| `googleIdToken` | `serverClientId`, `nonce` (already hashed) | the ID token, or null when the person closed the picker; error `unavailable` when the phone has no Google account or Play services |
| `integrityToken` | `cloudProjectNumber` (string), `requestHash` | the token; error `unavailable` when Play Integrity can't answer |
| `openInBrowser` | `url` (https only) | true once a named browser has it, in a Custom Tab where it can; false when the phone has no browser. A plain view intent would send our own verified links (`/events/<uuid>`) straight back to the app |

`integrityToken` has no timeout of its own: the Dart side gives it one. `googleIdToken` also answers null when the build's signing key isn't registered with Google, which reports it as "cancelled".
