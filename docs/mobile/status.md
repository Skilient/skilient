# Android app: status

The plan is `docs/mobile/plan.md`; the gateway's contract is `docs/mobile/gateway.md`.

| Part | State |
| --- | --- |
| Phase A: contracts and Dart code, app scaffold, core interfaces with fakes, workflow skeleton | Done 2026-12-28 |
| M1: gateway, identity, core, welcome, sign-in, onboarding | Merged 2026-12-28, on the real core. Not yet tried against a live preview: that needs the Access token (`docs/azure/setup-checklist.md`, section 11) |
| M2: chat and app push | Notify's half merged 2026-12-28; the app's half came with the core; chat screens being built |
| M3: feed, posts, notifications, profile | Being built |
| M4: events, tickets, Me, friends, explore, settings | Being built |
| M5: Play Integrity, hardening | Identity's half is built and off. Before it is switched on: a per-IP limit on the sign-in routes, counted before a token is decoded, because made-up tokens would use up Google's daily quota |

`apps/mobile/lib/main.dart` replaces every fake in `lib/providers.dart` with the real core (`liveOverrides`). The fakes stay as the defaults for tests until the last milestone.
