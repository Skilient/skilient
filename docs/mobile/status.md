# Android app: status

The plan is `docs/mobile/plan.md`; the gateway's contract is `docs/mobile/gateway.md`.

| Part | State |
| --- | --- |
| Phase A: contracts and Dart code, app scaffold, core interfaces with fakes, workflow skeleton | Done 2026-12-28 |
| M1: gateway, identity, core, welcome, sign-in, onboarding | In progress: identity, the gateway and the APK build merged; core and the welcome, sign-in and onboarding screens being built |
| M2: chat and app push | In progress: notify being built |
| M3: feed, posts, notifications, profile | Not started |
| M4: events, tickets, Me, friends, explore, settings | Not started |
| M5: Play Integrity, hardening | Identity's half is built and off. Before it is switched on: a per-IP limit on the sign-in routes, counted before a token is decoded, because made-up tokens would use up Google's daily quota |

`apps/mobile/lib/providers.dart` holds the fakes from `lib/core/fakes/` until the real implementations are wired in at the end of the milestone that brings them.
