# Android app: status

The plan is `docs/mobile/plan.md`; the gateway's contract is `docs/mobile/gateway.md`; how to work on it is `docs/mobile/README.md`.

| Part | State |
| --- | --- |
| Phase A: contracts and Dart code, scaffold, core interfaces with fakes, workflow | Done 2026-12-28 |
| M1: gateway, identity, core, welcome, sign-in, onboarding | Merged 2026-12-28 |
| M2: chat and app push | Merged 2026-12-29 |
| M3: feed, posts, notifications, profile | Merged 2026-12-29 |
| M4: events, tickets, Me, friends, explore, settings | Merged 2026-12-29 |
| M5: hardening | Crash reports merged 2026-12-29. Play Integrity's code is in identity and the app, and off |

## Not proven yet

Every screen is tested against fakes. In CI (`mobile.yml`) the app's own network code also runs against the real gateway and services (sign-up, onboarding's gate, a post with a photo, refresh, live chat, sign-out), and the release build starts on an Android emulator and walks through the welcome pages. The rest needs a phone and the set-up in `docs/azure/setup-checklist.md`, section 11:

- [ ] Signing up, in and out against a live preview, through Cloudflare Access.
- [ ] Google sign-in with a real account.
- [ ] A push arriving with the app closed, and opening its chat.
- [ ] Chat's budget, under 300 ms from send to the other phone (p95), over a real network. In CI, with everything on one machine, it is about 34 ms.
- [ ] Photos, haptics, the keyboard, Android's share sheet, links from other apps, a ticket scanned at a door, and TalkBack by ear.

## Before Play Integrity is switched on

- [ ] A limit per address on the gateway's sign-in routes, counted before a token is decoded: made-up tokens would use up Google's 10,000 checks a day.

## Left out of version 1

- Removing messages and muting people in event and society chats (hosts and officers use the website), self check-in, university awards on profiles, "View as", venture invites and staff announcements in the composer, and a camera button (photos come from the gallery).
- iOS, PostHog in the app, the Play release and a shared session with the website, as the plan says.
