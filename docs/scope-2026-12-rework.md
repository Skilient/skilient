# Scope: the December 2026 rework

Status: **decided in nine rounds of questions on 2026-12-14** (section 13). Section 12 lists every question with its answer, or, for the eight not asked, the default that holds unless Ahmed says otherwise. Section 15 is the build plan. Once Ahmed confirms the defaults, each decision gets one line in `docs/decisions.md`.

Base: PR #151 (`ux-fixes`, open, not merged, 87 commits on top of `main`). All findings below were read from that branch, because it is the newest code. Build work starts from `ux-fixes`, not `main`, and PR #151 is not merged as part of this.

## 1. The asks, in one table

| # | Ask | Size | Services touched | Section |
| --- | --- | --- | --- | --- |
| A | Remove the faculty portal and everything that depends on it | M | identity, people, work, market, credentials, notify, trust, ranking, web | 3 |
| B | Remove code checks | S | work, trust, notify, web | 3 |
| C | Remove skill swap | S | work, messaging, credentials, ranking, notify, web | 3 |
| D | Remove paths (and, by dependency, proof tasks) | S | work, credentials, people, web | 3 |
| E | Anyone can create an event: students, societies, outside organisations | L | community, market, identity, content, credentials, notify, web | 4 |
| F | Guests register for an event by email; the certificate waits until they sign up | M | community, credentials, identity, notify, web | 5 |
| G | Any student posts a project idea, visible to every university | M | work, content, trust, web | 6 |
| H | Images open in a viewer with comments on the right, not a new tab | S | web only | 7 |
| I | A friendlier micro-survey strip | S | content (rules), web | 8 |
| J | DMs good enough to replace Instagram and WhatsApp for uni friends | XL | messaging, realtime, media, notify, people, web | 9 |
| K | A shared post link shows a preview and a sign-up bar to signed-out visitors | S | content, web | 10 |
| L | Paid tickets for any host, with **Skilient handling the money** (collect, hold, pay out, refund) | L | billing, community, notify, trust, web | 5b |

Sizes are relative: S is days, XL is the largest piece of this scope.

## 2. What exists today (ground truth)

- **Production** runs on Azure since the cutover of 2026-12-05/06. Fourteen services, ConnectRPC; `apps/web` holds no business rules.
- **Faculty portal** is already a shell. Decision 11 of 2026-11-22 deferred it: no service owns its data, every read in `apps/web/lib/data/teach.ts` returns empty, and the pages show empty states. What still runs: faculty signup (`identity`, role `faculty`, domain kinds `faculty`/`both`), the portals flag `faculty: true`, `/teach/*` pages, `/ops/teachers`, `/faculty` marketing page, the faculty tour, faculty wording across notify, ranking labels, CV types and university-portal pieces (faculty CSV, teacher approvals, hackathon judges are faculty).
- **Project ideas** come only from faculty (`/ideas/[id]`, Explore tab, Openings card). With the portal deferred there are none.
- **Code checks** (`work`, `src/store/code-checks.ts`, 11 RPCs, `/me/code-checks`, `/ops/evidence?tab=checks`) are one of two routes to skill level **L4** and the only way to remove the "AI-assisted" label (PRD 5.5).
- **Paths and proof tasks** (`work`, `src/store/paths.ts`, `tasks.ts`, 14 RPCs, `/me/paths`, `/me/tasks/*`, `/ops/config/tasks`). PR #151 adds migration `0012_seed_starter_proof_tasks.sql`. A verified task issues a `proof_task` Record entry.
- **Skill swap** (`work`, `src/store/swaps.ts`, 15 RPCs, `/swaps`). A closed swap issues a `taught` Record entry and opens DMs between the pair (`messaging.dm_allowances` reason `swap`). Ranking has swap-ring flags.
- **Events** live in `community` and are society-only: `community.events.society_id` is `not null`, only officers create, and the content service refuses Event posts from non-officers. University events and fairs are `market`'s, behind the university portal flag. Walk-ins without an account already exist (`community.event_email_attendees`), and close-out already issues Record entries held against an email hash.
- **The Record claim flow** exists (`credentials/src/store/record.ts`: `matchClaims`, `claim`, `claimsExpire`): an entry held for an email hash joins the Record when someone signs up with that exact verified email; unclaimed entries expire after 180 days.
- **Signup** needs a university email from a live university (students), or a work email (recruiters, portal off). There is no account for anyone else.
- **Chat** (`messaging`, 27 RPCs; `components/chat/conversation.tsx`, 1,045 lines) already has: optimistic sends with Retry, one image per message, replies, 6 reactions, typing, DM read receipts, pins (venture), search, mute, share-to-chat, a WebSocket per tab, push for new messages. DMs open only between **friends**, or after an accepted venture application or a skill swap. No group chats beyond venture chats (a CLAUDE.md "Never").
- **Post images** are `<a href={img.url} target="_blank">` in `components/posts/post-card.tsx` (`PostImages`), so they open the raw Blob Storage URL. Chat images don't open at all.
- **Micro-survey** (`components/posts/survey-strip.tsx`): a bordered box with a question and two 44 px tick and cross buttons on every surveyable post, no skip or dismiss (PRD 5.28 "done when"), a "final after 10 minutes" note. Questions in `services/content/migrations/0001_content.sql` ("Was this informative?", "Is this appropriate for Skilient?" ...).
- **Public post preview**: PR #151 already lets signed-out visitors open `/post/<uuid>` (gate `PUBLIC_POST_PATH`), adds `content.PublicPost` (global-audience posts only, `canViewPublicPost`) and a sign-up card. Production shows "We couldn't find that page" because PR #151 isn't deployed, and university-audience posts would still 404.
- **Strategy memo** (`docs/research/skilient-strategy-research-2026-12.pdf`, Q5) recommends exactly part of this: let any student create informal events that issue no records, hide second-year event features behind an "advanced" switch so a first event takes under 5 minutes, and register guests with an email code and defer sign-up until they claim their record. Its Q3 warns that WhatsApp is the default for coordination and advises integrating rather than competing; section 9 takes the opposite bet on purpose, so the risks are listed there.

## 3. Removals: faculty portal, code checks, skill swap, paths

### 3.1 What goes, layer by layer

**Web (`apps/web`)**
- Routes: `app/(app)/teach/**`, `app/(app)/ops/teachers`, `app/(app)/swaps/**`, `app/(app)/me/paths`, `app/(app)/me/tasks/**`, `app/(app)/me/code-checks/**`, `app/(app)/ops/config/tasks`, `app/(marketing)/faculty` (**deleted, no redirect**: it 404s; links to it come out of the footer, the sitemap's `BUILT_PAGES`, `/features#faculty` and PR #151's "Free for faculty" link; Ahmed, round 10), the faculty signup option, `/teach/judging`.
- Components: `components/teach/*`, `components/code-checks/*`, `components/growth/*`; venture Reviews tab and `faculty-controls.tsx`; thank-you notes on the profile; the path ladder; `ProgressCard` and `next_best_action` steps that point at paths or tasks.
- Lib: `lib/data/{teach,growth,code-checks}.ts`, `lib/actions/{teach,growth,code-checks}.ts`, `lib/actions/ops/{teachers,proof-tasks}.ts`, `lib/teach/*`, `lib/growth/*`, `lib/tours/faculty.ts`, faculty and growth steps in `lib/tours/student.ts`, `lib/tips.ts`, `lib/nav.ts` (Paths, Swaps, Project ideas until 6 lands), `lib/ops/nav.ts`, `lib/openings/constants.ts` (ideas card wording), `lib/analytics/{events,privacy}.ts`, `lib/ranking/labels.ts`, `lib/cv/types.ts` (`faculty_reviewed`), `lib/auth/{gate,email-domain,current-user-types}.ts` (faculty role), marketing copy (`content/marketing.ts` faculty sections, `/features#faculty`, landing story lines, PR #151's "Free for faculty" link).
- Tests: `tests/e2e/{teacher,growth,code-checks}.spec.ts`, `tests/unit/{code-check,paths-seed,skills-paths-swaps-ux}.test.*`, sweep routes, tour anchors in `tests/unit/portal.test.ts`.

**Services**
- `work`: `src/store/{code-checks,paths,tasks,swaps}.ts`, their RPCs (about 40), jobs `paths-weekly`, `proof-tasks-tick`, `swap-tick`, code-check reassignment, config keys `paths.seed`, `tasks.limits`, `teacher.limits`; faculty branches in endorsements (`endorser_kind`), contribution confirmations (`confirmer_role`), venture `idea_id` (kept, re-pointed by section 6). PR #151's `0012_seed_starter_proof_tasks.sql` must not ship.
- `identity`: role `faculty` in signup, gate state and tokens; domain kinds `faculty`/`both` collapse to `student`.
- `people`: role `faculty` in profiles; learn state for faculty tours.
- `market` (dormant university portal): faculty CSV, teacher approvals in `/uni/people`, the faculty engagement panel, faculty-only hackathon judges.
- `credentials`: the `taught` and `proof_task` Record kinds come out of the kinds check and the code (none were ever issued, round 10); CV snapshot loses `faculty_reviewed`.
- `messaging`: `dm_allowances` reason `swap`.
- `ranking`: swap-ring and swap-repeat flags; teacher endorsement weight 1.5.
- `notify`: notice types for swaps, tasks, code checks, teacher digest, faculty approvals (`describe.ts`, `notices.ts`, catalogue rows).
- `trust`: code-check and proof-task queues in the `/ops` inbox and evidence area, appeal subjects for code checks.
- `packages/contracts`: the RPCs in `work.proto`, events `code_check.changed`, `swap.changed`, `swap.closed`, `swap.flagged`, `task.completed` in `events.json`.
- `perf/budgets.json` lines, `tools/cutover/table-map.yaml` (mark dropped), `tools/e2e-stack` seeds, golden fixtures that name these tables.

**Docs**: PRD 5.21 and 5.32 marked removed (as 5.33 was), the code-check part of 5.5, the student loop in `student-first-plan.md` (steps 4 and 5), CLAUDE.md code maps for phases 7 and 17, `decisions.md`.

### 3.2 Consequences that need a decision

1. **Skill level L4.** Without code checks and faculty endorsements, L4 ("Demonstrated") comes only from a teammate endorsement tied to an evidence item. Passed code checks that already gave someone L4: **kept** (Ahmed, Q1).
2. **"AI-assisted" label.** A passed code check was the only way to remove it. With code checks gone, the label can never be removed, so **the label is removed from the product** (Ahmed, Q2).
3. **Record entries for Taught and Proof task: none were ever issued** (Ahmed, round 10), so nothing needs keeping. The tables of every removed feature (code checks, paths, proof tasks, skill swaps, and swap DM allowances in `messaging`) are dropped in part 1, and the `taught` and `proof_task` kinds are removed from `credentials`. The rest of the Record (attended, completed, result, office bearer, volunteer, venture completed) stays: event certificates are Record entries.
4. **Existing faculty accounts** in production. Phase 14 deleted closed-portal recruiter and official accounts; faculty were kept. **Deleted immediately**, no notice (Ahmed, Q4); run in production only after Ahmed confirms at that step.
5. **Data.** Migrations are forward-only. **Dropped** in a forward-only migration in the same release (Ahmed, Q5); Azure backups keep the old data for their retention period.
6. **Proof tasks** hang off paths ("a task per next skill") but are also non-GitHub evidence, which the strategy memo values. **Removed with paths** (Ahmed, Q6).

## 4. Events for everyone

### 4.1 The model (decided)

One event engine, in `community`, with **a host** instead of a society:

| Host | Who | Can issue Record certificates | Paid tickets | Notes |
| --- | --- | --- | --- | --- |
| **Student** (personal) | Any verified student | **No** (Ahmed, Q9) | **Yes**, Skilient collects (Ahmed, Q10; 5b) | Study groups, meetups, workshops, launch nights. "Hosted by Hira Khan" with no verified badge |
| **Society** | Officers of a verified society | Yes | **Yes**, Skilient collects; receipt upload retires (5b) | Today's full tooling |
| **Organisation** | Members of a verified outside organisation (company, NGO, startup, incubator) | Yes, once verified | **Yes**, Skilient collects (5b) | Signs up outside the student portal, see 4.3 |
| **University** | University officials | Later | Later | Stays behind the university portal flag; when it returns, its events move onto this engine instead of `market`'s copy |

Co-hosts can be any mix (a society and a company; two students). Every co-host accepts the invite.

**Hackathons are events** (Ahmed, round 12): an event of type `hackathon`, with teams in advanced mode. Skilient builds no judging (no judge roles, scoring or rubrics): the organiser judges outside Skilient and enters placements at close-out, as hosts do today (`event_results`). Results from verified hosts become Record `result` entries, worth what they are today. Market's university hackathons, `competition_judges`, the judge methods and the `hackathon_judge` notice retire in part 3.

Why certificates only from verified hosts: if any student could issue signed "Attended" entries, friends would issue them to each other and the Record would stop meaning anything. The strategy memo makes the same call. An event certificate from a verified host is worth 5 rank points (Ahmed, round 11, section 5.2); unverified hosts issue none, so their events add nothing.

### 4.2 Two creation modes

- **Simple** (default, under 5 minutes): title, cover, when, where or link, audience, capacity, description. One free ticket type, automatic approval, no form, no teams.
- **Advanced** (a switch, verified hosts and anyone who turns it on): sessions, several ticket types, paid tickets, approval, form questions, teams, co-hosts, registration window, Record kinds, volunteer hours. This is today's stepper.

### 4.3 Organisations: hosting from outside the student portal

Recommendation: **reuse `market`'s organisations**, which already have work-email signup, an organisation page, members and staff verification, and split them into two capabilities:
- **Host events**: open now.
- **Recruit** (talent search, jobs, contact requests): stays behind the recruiter flag.

Flow: `/host` (new marketing page) → "Create an organiser account" → work email (personal domains refused, as today) → organisation details and proof → staff verify in `/ops/orgs` (exists) → create and publish events. Organisers see only their own events, registrants who registered for them, and the event tools; no feed, profiles or search.

A lighter path for one-off outside speakers or partners: a society or student invites a **co-host by email**; the invitee gets an organiser account limited to the events they co-host (Q12, default).

#### 4.3.1 What an organiser sees (Ahmed asked, 2026-12-14)

**Not a separate app or subdomain.** Same skilient.com, same sign-in page, same design. What differs is the account: an organiser account gets a small workspace of its own, and the gate keeps it there, the way `lib/auth/gate.ts` already keeps recruiter accounts inside `/recruit`, `/org` and `/companies`. So it is a portal in the sense that it has its own sidebar, but it is built from parts that exist.

What exists to reuse (built for recruiters, dormant behind the recruiter flag): `market.organizations` with staff verification (`/ops/orgs`), members and invites (`/org/members`, `/org/join`), organisation settings (`/org/settings`), and the organisation page (`/companies/[slug]`). The event screens (`/events/[id]/manage`, `/check-in`, close-out) are the ones societies use, unchanged.

Their sidebar, top to bottom:

```
Skilient · Host
  Events          drafts, upcoming, past; "Create event"
  Organisation    the public page students see, logo, about, verified badge
  Team            invite colleagues by work email
  Chat            only their own events' group chats
  Settings        account, two-factor, notifications
```

Their first ten minutes:

1. `/host` (marketing): "Run events for university students in Pakistan" → **Create an organiser account**.
2. Work email and password, or Google with a work domain; email code.
3. **Your organisation**: name, logo, website, what you do, city, and one proof (registration document or an official link). Status: **Under review · within 3 working days**.
4. While under review they can draft events and see how the page will look; they can't publish (Ahmed, Q11).
5. Verified → the banner goes, **Publish** unlocks, and the organisation page gets its badge.

What they can't see: the feed, student profiles, Explore, the leaderboard, other hosts' registrants. They see their own registrants only: name, university, department and batch (as society hosts do), plus email for guests if Q18 says so.

What students see: "Hosted by Acme · Verified organisation", a Follow button on the organisation page, and organisation events in `/events`, the feed and Openings like any other.

Later, if the recruiter flag comes back on, the same organisation gains a **Recruit** item in that sidebar. Nothing is rebuilt.

**The alternatives, and why not:**
- *A separate portal on its own subdomain* (`host.skilient.com`): a second deployment, cookies and sign-in across two hosts, twice the design gates, for the same screens.
- *Organisers as ordinary accounts that also browse the student side*: outsiders reading student profiles and the feed is exactly what the student-first plan and "never open browsing" (strategy memo Q6) keep out.
- *No account, magic links only* (Luma's guest-host style): fine for one event, but verification, a team and an organisation page need an account.

Decided (Ahmed, Q37): a **student** who runs an organisation (a student startup, a company's campus ambassador) needs a second, organiser account with the work email under this design, because an account is either a student or an organiser.

### 4.4 Audience and discovery

Audience per event, chosen by the host:
1. **My university** (default for students and societies)
2. **Chosen universities**
3. **All students on Skilient**
4. **Public**: anyone with the link, including people without an account (section 5)

Discovery: the event's post in the feed (University or Global by audience), `/events` (own university first, then global), the Openings Events card, the host's page, "3 friends going".

### 4.5 Safety and limits (proposed)

- A student can have at most 3 upcoming published events (config key `events.limits`; Ahmed, Q14).
- Accounts younger than 14 days can't publish events (Ahmed, Q14).
- Reports cover every event; staff can unpublish, and a host whose event is removed loses hosting for a period (sanctions exist in `trust`).
- Event pages show the host's real name and university; organisation events show the verified badge or "Not verified yet".
- Organisations can't publish before verification (Ahmed, Q11).

### 4.6 Build notes

- `community.events`: `society_id` becomes nullable; add `host_type` (`user`, `society`, `org`) and `host_id`; `university_id` nullable for organisation events; `eligibility.scope` gains `public` and `universities`; a check that exactly one host is set. Existing rows backfill to `host_type = 'society'`.
- `event_cohosts` keyed by `(event_id, host_type, host_id)`.
- Who manages an event: `user` host and accepted co-host users; society officers; organisation members. One `canManageEvent` rule in `src/store/db.ts`, tested by refusal tests.
- `community` learns about organisations by event copies from `market` (`org.status_changed`, `org.member_changed`), never by reading `market`'s schema.
- `content` allows Event posts from any host who can manage the event (today officer-only).
- `credentials` issues only for `society` and verified `org` hosts.
- New `perf/budgets.json` lines for every new method.

## 5. Guests: register by email, claim the certificate by signing up

### 5.1 Flow

1. A signed-out visitor opens `/events/[id]` (the full page for Public events; for others a teaser with "Sign up to register", unless the visitor's email can register as a guest; Ahmed, Q15). The page has Open Graph tags so WhatsApp and Instagram show the cover, title, date and host.
2. **Register as a guest**: name, email, the host's form questions → a 6-digit code to the email (proves they own it, because the certificate is later claimed by that email) → Confirmed, Pending or Waitlisted.
   - Luma takes name and email with no account and no code. We need the code because a certificate is claimed by email.
   - Turnstile on the form (`requireCaptcha` exists in `@skilient/platform`), and a limit per email and per network.
3. **Ticket by email**: the signed QR (same HMAC as member tickets, keyed by registration id), an `.ics` file, and a "Manage your registration" magic link to cancel.
4. **Check-in**: the scanner reads guest QRs like member ones and shows "Guest".
5. **Close-out** issues entries held against the guest's email hash (the walk-in path that exists).
6. **Claim email**: "Your certificate for <event> is waiting. Sign up to claim it."
7. **Sign up** with the same email → on first sign-in a full-screen moment, "You have 1 certificate waiting", → Claim → it appears in the profile's **Credentials** section (round 10).
8. **A different email**: a student who registered with Gmail but signed up with their university email uses "Claim with another email" in `/me/record`: enter the Gmail address, enter the code sent to it, entries move. This is the piece that makes Gmail registrations work.

### 5.2 Decided

- **Who can register as a guest** (Ahmed, Q15, Q19): Public events take any email; campus events take emails on that university's domain; all-students events take any university email.
- **Non-students** (Ahmed, Q16): certificates wait 180 days for a claim; a student can claim with another email (step 8); someone who never becomes a student never receives one.
- **"Credentials"** (Ahmed, Q17, round 10): **the certificates on the profile.** A claimed or issued event certificate appears automatically in the profile's **Credentials** section, next to the outside certificates a student uploads and staff approve:
  - labelled with the host and "Verified" (signed by Skilient, checkable at `/verify/[code]`), instead of "Recognised issuer";
  - the owner can hide one from the profile; it stays theirs;
  - **it is worth 5 rank points** (Ahmed, round 11). It counts in ranking's **Record** part (`scoreRecord` in `services/ranking/src/domain/score.ts`), not the Credentials part, which gives 40 per uploaded credential. So event certificates are shown in the Credentials list but not stored as `work` credentials.
    - Which: `attended` and `completed` entries, one per event, from verified societies and verified organisations. Results and volunteering keep the points they have today (10 to 30, and 2 an hour).
    - Limits, the Record part's existing ones: the host was verified at least 30 days before (`hold_days`); at most 50 points from one host (`society_cap`, which now covers organisations too), so 10 events; at most 100 from the whole Record (`caps.record`).
    - Build: new config value `record.attended` = 5 in formula **v3** (`ranking.formula`), which also drops Luminary's teacher-or-hire condition (Ahmed, round 12: the tier becomes total score and top share only); ranking's copied facts gain verified organisations' entries and verification dates; the ranking reference world and its goldens get attendance cases.
    - Paid tickets: the points come from checking in, not from paying, and the caps keep them small. Still, a student who can afford paid events can collect them faster. CLAUDE.md says "Never sell rank": Skilient sells no rank, but this is the closest the product comes, so it goes in `docs/decisions.md` with Ahmed's reason when part 3 is built.
  - Build: the profile's Credentials read merges `work`'s approved credentials with the person's signed event certificates in one call each (no call in a loop).
- **Hosts see guests' name and email** (Ahmed, Q18), with a line on the form saying so.
- **Guests get reminders** (24 h and 1 h before) and the host's event messages by email, with an unsubscribe link (Q20, default).

### 5.3 Build notes

- `community.event_registrations.user_id` becomes nullable; add `guest_email` (lower-case), `guest_name`, `email_verified_at`; a check that exactly one of `user_id` and `guest_email` is set; unique `(event_id, guest_email)`.
- Guest emails are personal data: never in event payloads (the event log refuses them; use the hash as walk-ins do); deleted with the registration 180 days after the event if never claimed.
- A guest token (hash only) for the manage link, the `record_share_links` pattern.
- Email sending through `notify.SendTransactional` (exists, Azure Communication Services).
- When a guest later signs up, their registrations link to the new account (same hook that moves Record claims), so `/me/tickets` shows them.
- The privacy notice and agreement mention guest registration.

## 5b. Paid tickets: Skilient handles the money

Decided (Ahmed, round 5, Q10): **any host can sell tickets, and Skilient handles the money.** This reverses PRD 5.31's "Skilient never handles the money" and retires the receipt-upload flow (`society_payment_methods`, `event_payments`, receipts). Rank is untouched: a paid ticket's Record entry is the same as a free one, and attendance never adds rank.

### 5b.1 The constraint that shapes everything

- **Stripe and similar providers don't serve Pakistani companies.** Collection has to go through a Pakistani gateway (Safepay, whose adapter is already in `services/billing/src/domain/gateways/safepay.ts` with `CONFIRM` marks; PayFast; Easypaisa's developer portal; JazzCash; or an aggregator such as Swich or Simpaisa).
- **Holding money for hosts is regulated.** Collecting buyers' money and paying it on to hosts is payment aggregation, a licensable service in the State Bank of Pakistan's 2026 licensing handbook. Payment providers with a PSO/PSP licence can't hold customer funds; electronic money institutions can. **Skilient should not hold ticket money in its own bank account.** It should use a licensed provider that collects, holds and pays out, with Skilient sending instructions and taking a fee.
- **Which provider does marketplace payouts** isn't settled by public documents. Safepay's public docs show settlement to one merchant account and nothing on splits. Swich advertises splitting and paying out to several parties by API. Simpaisa advertises collection and payouts in one API (its own marketing; its licence status needs checking against SBP's lists). Easypaisa has a developer portal (account transfers, IBFT). A common pattern is one gateway to collect and a separate disbursement provider to pay out, reconciled by webhooks.
- **Before any real money moves**, Skilient needs: a fintech lawyer's view of the model below, a signed agreement with the chosen provider, and a tax adviser's view (sales tax on Skilient's fee, withholding on payouts). Engineering doesn't wait: everything is built behind `billing`'s existing gateway port and runs on the `simulated` gateway until then, as billing does today.

### 5b.2 The flow (recommended)

1. **Host sets a price** per ticket type (limits in `events.ticket_limits`, today PKR 100 to 10,000). To publish a paid event the host completes **payout details** once (5b.3).
2. **Buyer checks out.** The seat is held for 15 minutes (not 24 hours: no receipt review now). Methods: JazzCash and Easypaisa (most students) and cards are required of the provider; Raast where it offers it (Q44, default). The price, Skilient's fee and the total are shown before paying. **Fee (Ahmed, rounds 6 and 7):** none on a host's first paid event; after that a percentage from config `events.ticket_fee` (decided later, starts at 0%), and **the host chooses per event** whether the buyer pays it on top or the host absorbs it from the payout. Prices come from `community` and `billing` only, never the client.
3. **Gateway webhook → ticket.** `billing` stores the gateway event once and applies it under a row lock (the pattern that exists in `store/webhooks.ts`), publishes `ticket.paid`; `community` confirms the seat and issues the signed ticket. A webhook that arrives after the hold expired refunds automatically if no seat is left.
4. **Money is held by the provider until after the event** for students and unverified hosts: payout `N` days after the event's last session ends (recommended 3). **Verified societies and organisations are paid faster** (Ahmed, Q43): before the event, **weekly, 80% of sales so far, 20% held until 3 days after the event** (Ahmed, Q51). This is what makes "any host" safe: an unverified host's fake event never gets paid out.
5. **Payout** to the host's verified bank account or wallet, with a statement (tickets sold, refunds, fees, net) in the host's event Manage page and a monthly CSV.
6. **Refunds** go back to the buyer's original method automatically:
   - the host cancels the event: every buyer, in full; the gateway's fee comes out of the host's payout (Ahmed, Q46);
   - the buyer cancels within the host's policy (none, or until N days before): automatic, minus the gateway's fee, shown before they cancel (Ahmed, Q46);
   - outside the policy: no refund unless the host grants one.
7. **Disputes and chargebacks** are taken from the held amount; after payout, from the host's next payouts, and staff can pause a host's payouts (`trust` sanctions).
8. **Guests** (section 5) can buy tickets too: their receipt and ticket go to the verified email.

### 5b.3 Host payout details (KYC)

- **Students:** full name as on the CNIC, CNIC number, and a bank account (IBAN) or JazzCash/Easypaisa wallet **in their own name**; the provider's name-match check where it offers one. Stored by the provider where possible; Skilient keeps only what it needs (last 4 digits, the provider's reference), never the full CNIC in our database if the provider holds it.
- **Societies:** a payout account proposed by one officer and confirmed by a second (today's rule for payment details, kept because a hijacked officer account redirecting money is still the main risk).
- **Organisations:** a business account in the organisation's name, checked during verification.
- Limits until enhanced checks: a monthly payout cap per host (config), and the first payout of a new host reviewed by staff.

### 5b.4 Build notes

- **`billing` owns money**: a small double-entry ledger (`billing.ledger_entries`: buyer paid, fee, payable to host, paid out, refunded, chargeback), payout batches, host payout accounts (provider references), statements. Gapless invoices exist for Skilient's own sales; ticket receipts are a separate series.
- **`community` owns seats**: holds, confirmations and cancellations; it asks `billing` for a checkout and reacts to `ticket.paid`, `ticket.refunded` events. No call inside a loop: refunds for a cancelled event go as one batch call.
- **Retire** `community.society_payment_methods`, `event_payments`, the receipt bucket and its review screens (existing rows stay readable for disputes, then drop; Q5's rule applies).
- **Staff** (`/ops/billing`): payouts due, paused hosts, disputes, manual refunds; every staff method audited before and after.
- **Agreement and privacy notice**: Skilient becomes a party to ticket payments (today they say it isn't).
- **Analytics**: checkout started, paid, refunded; never amounts tied to a person in PostHog.

### 5b.5 When paid tickets ship (explained for Ahmed, round 6)

Paid tickets are the one part of this scope that depends on things outside the code. Before real money can move:

1. **A provider** that can collect from buyers and pay out to many hosts has to onboard Skilient: an application, Skilient's own business checks (company papers, bank account, directors' CNICs), sandbox access, then a production review. In Pakistan this usually takes weeks, and sometimes longer.
2. **A fintech lawyer** confirms that the model (the provider holds the money, Skilient instructs and takes a fee) is not payment aggregation that Skilient itself would need a State Bank licence for.
3. **A tax adviser** says what tax applies to Skilient's fee and whether payouts need withholding.

None of that blocks the code: it is built against the `simulated` gateway (already in `billing`), tested end to end, and switched to the real provider by configuration once the contract is signed.

So the question is only **whether the rest of events waits for those three outside steps**:
- **Ship events first, paid tickets after:** part 3 releases "anyone can host", guests, organisers, event and society chats with **free** tickets. Paid tickets (Skilient collects) follow as part 3b, built in parallel on the simulated gateway, going live when the provider and lawyer are done. Meanwhile, societies' paid tickets either keep today's receipt upload or pause (Q52).
- **Ship together:** part 3 waits until paid tickets can go live, so nothing about events changes for students until the outside steps finish.

### 5b.6 Sources (read 2026-12-14; vendor pages are marketing, verify with each provider)

- SBP licensing handbook 2026: https://www.sbp.org.pk/assets/documents/circulars/BPRD-2026-C3-Handbook.pdf
- SBP lists of PSOs/PSPs and EMIs: https://www.sbp.org.pk/PS/PDF/List-PSOs-PSPs.pdf, https://www.sbp.org.pk/assets/document/List-of-EMIs.pdf
- PSO/PSP versus EMI float (secondary): https://paymentbrief.com/articles/pakistan-payments-operator-guide/
- Safepay settlement: https://safepay.helpscoutdocs.com/article/94-how-settlement-works
- Swich payouts: https://swichnow.io/products/payout-api/payouts
- Simpaisa marketplace payouts: https://simpaisa-website.pages.dev/blogs/how-e-commerce-marketplaces-in-pakistan-can-automate-vendor-payments
- Collection plus disbursement pattern: https://rapidgateway.pk/resources/pay-in-payout-api-pakistan
- Wallet payouts through aggregators: https://docs.dlocal.com/docs/pakistan-payouts
- Luma pricing and check-in (strategy memo Q5): 5% on paid tickets, 0% on Luma Plus

## 6. Project ideas: any student, global

Decided (Ahmed, round 4): any student posts; every university sees every idea; **Reddit-style up and down arrows**; **anyone can start a venture from an idea**; listed in the **Openings card and the Explore tab** only.

- **Owner:** `work` (ideas lead to ventures; `ventures.idea_id` exists).
- **Posting:** any verified student. Title, the problem (up to 2,000 characters), skills wanted, team size, optional link and image. Status: Open or Closed (by the author).
- **Global:** every signed-in student at every university sees every idea; no University/Global split.
- **Votes:** one up or down vote per student per idea, changeable; not on your own idea; the score is the net (up minus down). Votes never feed ranking, the feed, Openings ordering beyond the ideas list itself, or anything paid. Display and sorting details: Q40.
- **Start a venture from this idea:** any student. The venture form is prefilled and the venture shows "Idea by Hira Khan" linking back; the idea lists "3 teams building this". Several teams may build the same idea.
- **Comments** under the idea for questions (the post comment rules: one level of replies, cooldown, blocks, reports).
- **Where:** `/ideas` (list), `/ideas/[id]`, the Openings "Project ideas" card, the Explore "Project ideas" tab. Not in the feed; signed-out visitors can't open idea links.
- **Limits:** 3 ideas a week per student; reports (a new `submit_report` target `idea`); staff removal; votes rate-limited.
- **Data:** `work.ideas`, `work.idea_votes (idea_id, user_id, value -1|1)`, `work.idea_comments` (or comments reused from `content`; decided at build by the no-foreign-schema rule: ideas are `work`'s, so their comments are too).

## 7. Image viewer with comments

Recommendation: the Next.js pattern built for exactly this (intercepting plus parallel routes, documented in `node_modules/next/dist/docs/01-app/03-api-reference/03-file-conventions/intercepting-routes.md`, "photo in a feed"):
- `/post/[id]/photo/[n]` is a real page (shareable, works on refresh and for signed-out visitors).
- Clicking an image in the feed opens the same route as a modal over the feed (`@modal/(.)post/[id]/photo/[n]`); Back closes it and the feed keeps its scroll.
- **Desktop:** dimmed backdrop, the image centred, arrows for several images, a 360 px panel on the right with the author, text and comments plus the comment box. A button collapses the panel to image only ("not intrusive"). Esc closes, arrow keys move, focus stays inside.
- **Phone:** full-screen image, swipe between images, swipe down to close, pinch to zoom; "Comments (12)" opens a bottom sheet.
- The raw Blob URL never shows.
- The same viewer, without comments, for chat images, venture updates and event covers.

## 8. Micro-survey

Ahmed (Q26): the strip pulls focus from the post. Keep the tick and cross and the "final after 10 minutes" note; make it part of the post and show it only after reading.

Design:
1. **No box.** The bordered, tinted strip goes. The question sits in the post's footer row, after Comment and Share, in secondary text: `Was this informative?  ✓  ✗`. On phones it takes its own line inside the footer, still unboxed.
2. **After reading.** Hidden until the reader's qualified view (60% of the post visible for 1.5 s, which the server already requires before an answer counts), then fades in (150 ms, none with reduced motion). The space is reserved from the start, so nothing below the post jumps.
3. **Tick and cross stay**, as icon buttons with 44 px touch targets but a quieter look (no border until hover or focus).
4. **After answering**, the footer shows the public line as today ("12 found this informative"), "You said Yes · Change", and the "Answers are final after 10 minutes" note in caption size.
5. Rules unchanged: one fixed question per reader per post, never on your own post, no dismiss, an answer only after a qualified view, change within 10 minutes.

PRD 5.28's "done when" line "the survey strip has no dismiss control and renders on every surveyable post" still holds; "renders" now means "after the qualified view".

## 9. DMs: the big one

### 9.1 What's missing compared with WhatsApp and Instagram

Today's chat has most of the parts. What keeps it from being anyone's default:

**Reach (P0)**
- **Message requests.** DMs need friendship today, so you can't message the person you just met at an event. Instagram's model: anyone allowed can send one text message; it lands in Requests; it becomes a chat when accepted; images only after accepting; the sender can't see if it was read. A **new setting** in Settings → Chat (none exists today; checked in round 8): "Who can message me: Everyone on Skilient / My university / Friends only", **default My university** (Ahmed, Q33). Students elsewhere can still message through friendship or a shared venture, event or society.
- **Group chats: event and society chats** (Ahmed, Q29). No ad-hoc friend groups. An **event chat** belongs to one event and its host; a **society chat** belongs to a society and its officers. Event chat: confirmed registrants with accounts, everyone posts, host and co-hosts moderate, read-only 7 days after the event (Ahmed, Q38). Society chat: members, everyone posts, officers moderate (Ahmed, Q39). The CLAUDE.md "Never" becomes "no group chats beyond venture, event and society chats".

**Feel (P0)**
- An app-like screen: two panes on desktop; on phones the chat is full-screen with no app shell, a composer that stays above the keyboard, and the thread list remembers its scroll.
- Message status: sent, delivered, seen (seen follows the existing read-receipts setting).
- Online and "active 5 min ago", with a privacy switch.
- Swipe to reply, long-press menu (reply, react, copy, edit, delete, report), double-tap to react.
- Reactions: **any emoji** instead of the fixed 6 (Ahmed, Q32).
- One image per message as today (several images are out, Ahmed); paste and drag an image in, camera on phones, the viewer from section 7.
- Date separators, grouped bubbles, "N new messages" marker, jump to the first unread.
- Per-thread drafts; long threads virtualised so they scroll smoothly on a mid-range Android.

**Notifications (P0)**
- Push for messages exists. iOS delivers web push only to a site added to the Home Screen (iOS 16.4 or later), so the app needs a clear "Add to Home Screen" moment on iPhone, shown after the first chat. No native app in this scope (Ahmed, Q36).
- An in-app toast for a new message when you're on another page.
- Notification grouping per chat; muted chats never ping.

**Inbox (P1)**
- Pin up to 3 chats, archive, filters (All, Unread, Requests, Ventures, Events, Societies), search people and messages together.

**Media (P1)**
- ~~**Voice notes**~~: out of scope (Ahmed, Q30).
- ~~**Files**~~: out of scope (Ahmed, Q31).

**Out of scope (recommendation)**
- Calls (voice or video), stories, disappearing messages, GIF and sticker providers (third-party scripts and a CSP change), end-to-end encryption (it would stop "Report a message" from attaching context, which moderation depends on).

### 9.2 Risks

- The strategy memo's warning: WhatsApp has about 100 million accounts in Pakistan and zero friction. A student moves a conversation to Skilient only if the other person is already there. Message requests and event and venture contexts are what create those conversations.
- Strangers messaging students means harassment risk: request limits per day, one message until accepted, block and report from the request, and new accounts limited.
- Load: the database is a `Standard_B1ms` with 100 connections and a pool of 2 per service (decisions 2026-12-05). Chat traffic is the heaviest realtime load; the delivery budget (p95 at most 1 s) needs re-measuring with the k6 suite.

### 9.3 Build notes

- `messaging`: `threads.type` gains `event` and `society` (with `event_id` or `society_id`, unique, like the venture chat); membership follows `community`'s registrations and society members through events (`registration.changed`, `society.member_changed`), never by reading `community`'s schema; DM members gain a request state (`pending`, `accepted`, `declined`); delivered marks; reactions take any single emoji (a length and grapheme check replaces the 6-value check).
- `dm_allowances` loses reason `swap`; the request rule (setting plus university) replaces most allowances.
- `realtime`: presence on `user:` topics, behind the "show when I'm active" setting.
- `people`: "who can message me" (default university) and "show when I'm active" settings.
- `notify`: request notices, event and society chat notices, grouped push per chat.
- Limits: message requests per day per sender, one message until accepted, block and report from the request.

## 10. Public post preview

PR #151 did half of it. Still to do:
- **University-audience posts** (Ahmed, Q27): a **teaser** with the sign-up bar: the author, the first line, a blurred image, "This post is for NUTECH students. Sign up with your university email to see it." `content` gains a `PublicPostTeaser` read (or a `teaser` flag on `PublicPost`) that returns only those fields.
- **The bar**: a bar fixed to the bottom of the screen instead of the card under the post: "Discover more of what's going on in your university's social sphere" with Sign up and Sign in; after either, `next` returns to the post (exists).
- **Link previews in WhatsApp and Instagram**: `generateMetadata` with `og:title`, `og:description` and `og:image` (the post's first image or a generated card, as `lib/og/image.tsx` does for marketing pages). Without this the shared link shows as a bare URL.
- **Comments** (Ahmed, Q28): the first 3 comments, read-only, then the count and "Sign up to join the conversation".
- **Search engines**: `noindex` on post pages (recommended; posts are campus content).
- The same treatment for events (section 5). Not for project ideas (Ahmed, Q24).

## 11. Cross-cutting

- **CLAUDE.md changes** (decided):
  - "No group chats beyond venture chats" becomes "No group chats beyond venture, event and society chats" (Q29).
  - Project-idea votes are an explicit exception to the no-likes principle, which CLAUDE.md states for posts: votes never touch rank, the feed or anything paid (Q22).
  - Students creating events and "Skilient never handles the money" were PRD rules, not "Never" lines; PRD 5.31 is rewritten for both.
- **PRD:** new or rewritten 5.31 (events), 5.30 (issuers, guests, claim), 5.9/5.28 (chat), 5.28 (survey), 5.21 and 5.32 marked removed, a new section for project ideas.
- **Every new table**: an owning service, default-deny RLS, a refusal test; **every new endpoint**: a `perf/budgets.json` line; **every new event**: `events.json`; screens: loading, empty, error, light, dark, keyboard, design gates, CSP sweep routes.
- **Analytics** (PostHog EU): guest registration funnel, claim rate, survey answer and skip rates, message requests sent and accepted.

## 12. Every question and where it stands

Rows marked **Default** were not asked; they hold unless Ahmed says otherwise.

| # | Question | Answer |
| --- | --- | --- |
| 1 | L4 from passed code checks | Kept (round 3) |
| 2 | "AI-assisted" label | Removed from the product (round 3) |
| 3 | Record entries already issued as Taught or Proof task | None were issued (round 10); removed features' tables dropped, both kinds removed |
| 4 | Existing faculty accounts | Deleted immediately, no notice (round 3); production run confirmed by Ahmed at that step |
| 5 | Tables of removed features | Dropped (round 9) |
| 6 | Proof tasks | Removed with paths (round 3) |
| 7 | Faculty pieces of the dormant university portal (faculty CSV, teacher approvals, faculty-only judges) | Removed in part 1, with billing's faculty panel (round 12). Hackathons become events and Skilient builds no judging (round 12, section 4.1) |
| 8 | `/faculty` marketing page | Deleted, no redirect (round 10) |
| 9 | Certificates from student hosts | No; verified hosts only (round 1) |
| 10 | Paid tickets | Any host; Skilient handles the money (round 5); section 5b |
| 11 | Organisations verified before publishing | Yes (round 2, 4.3.1) |
| 12 | Outside co-hosts invited by email | **Default:** they get an organiser account, limited to events they co-host until they create or join an organisation |
| 13 | What organisations see | Only their own workspace and events (round 2) |
| 14 | Student host limits | 3 upcoming events; account 14 days old (round 8) |
| 15 | Signed-out view of non-public events | A teaser with "Sign up to register" (round 5) |
| 16 | Non-students and certificates | Claim with another email; non-students never receive one (round 1) |
| 17 | "Credentials" means | The certificates in the profile's Credentials section (round 10); event certificates show there automatically, worth 5 rank points (round 11) |
| 18 | Guest data hosts see | Name and email (round 5) |
| 19 | Guests for campus events | Yes, with that university's email domain (round 5) |
| 20 | Guest reminders and host messages by email | **Default:** yes, with an unsubscribe link |
| 21 | Societies' inductions, terms, payments | **Default:** inductions and terms unchanged; payments per 5b, receipt upload until 3b goes live |
| 22 | Acting on an idea | Reddit-style up and down votes; anyone can start a venture from it (round 4) |
| 23 | Idea in the Global feed | No (round 4) |
| 24 | Signed-out idea links | No (round 4) |
| 25 | "I'd build this" DM | Replaced by votes and "start a venture" (round 4) |
| 26 | Survey changes | Keep tick, cross and the 10-minute note; appear after reading; part of the post, no box (round 3) |
| 27 | University posts signed out | Teaser with sign-up bar (round 4) |
| 28 | Comments on public previews | First 3, read-only (round 8) |
| 29 | Group chats | Event and society chats only (round 1) |
| 30 | Voice notes | Out (round 2) |
| 31 | Files | Out (round 2) |
| 32 | Reactions | Any emoji (round 2) |
| 33 | Message request default | My university; new setting in Settings → Chat (round 9) |
| 34 | Order | Removals; quick wins; events; ideas; chat (round 4) |
| 35 | PRs | One per part on top of `ux-fixes` (round 4) |
| 36 | Native app | Not now; PWA only (round 9) |
| 37 | Students who run an organisation | A second, organiser account (round 2) |
| 38 | Event chats | Registrants chat, host moderates, read-only 7 days after (round 2) |
| 39 | Society chats | Members chat, officers moderate (round 2) |
| 40 | Idea votes display | Net score; Top this week; below -5 collapsed (round 5) |
| 41 | Business setup for payments | Nothing yet (round 6) |
| 42 | Fee | None on a host's first paid event, then a percentage (round 6) |
| 43 | Payout timing | Faster for verified hosts (round 6) |
| 44 | Payment methods | **Default:** JazzCash, Easypaisa and cards required of the provider; Raast where offered |
| 45 | Price limits | **Default:** keep PKR 100 to 10,000 per ticket |
| 46 | Gateway fee on refunds | Whoever cancels bears it (round 9) |
| 47 | Payouts to students | **Default:** their own bank account or wallet only |
| 48 | When paid tickets ship | Free events first; paid tickets as part 3b (round 7) |
| 49 | Who pays the fee | The host chooses per event (round 7) |
| 50 | Fee rate | Decided later in config, starts at 0% (round 7) |
| 51 | Verified hosts' early payouts | Weekly, 80%, 20% held until 3 days after (round 8) |
| 52 | Interim for societies' paid tickets | Receipt upload continues until 3b (round 7) |
| 53 | Rank for event certificates | 5 points each, within the Record part's limits (round 11) |

## 13. Answers

Round 1 (2026-12-14):
- **Group chats (Q29): event and society chats only.** Groups exist around an event's attendees or a society's members, created by the host. No ad-hoc friend groups. This overturns 5.31's "No society chat" and narrows the CLAUDE.md "Never" to "no group chats beyond venture, event and society chats".
- **Certificates (Q9): verified hosts only.** Students and any unverified host (an organisation still under review) can host events but can't issue certificates.
- **Gmail guests (Q16): claim with another email.** Certificates wait 180 days; a student who signs up with their university email verifies the other address by code and claims. Non-students never receive one.
- **Organisers (Q11, Q12):** Ahmed asked what the organiser view would be. Answered in 4.3.1; the choice is asked again in round 2.

Round 2 (2026-12-14):
- **Organisers: their own workspace in the same app** (4.3.1). Same sign-in and design; the gate keeps organiser accounts in their workspace (Events, Organisation, Team, Chat for their own events, Settings); no feed, profiles, Explore or search; staff verify the organisation before it publishes. **Q37: a student who runs an organisation uses a second, organiser account** with a work email; a student account can't be an organisation member.
- **Event chats (Q38): registrants chat, the host moderates.** Confirmed registrants with accounts join automatically and can leave; everyone posts; host and co-hosts pin, remove and mute; read-only 7 days after the event ends. Guests without accounts aren't in it.
- **Society chats (Q39): members chat, officers moderate.** Members (not followers) are in it and post; officers pin, remove and mute; leaving the society leaves the chat.
- **Chat additions (Q30, Q31, Q32): any emoji reactions only.** Voice notes, files and several images per message are out of scope; a message keeps one image.

Round 3 (2026-12-14):
- **Code checks (Q1, Q2): keep L4 already earned through a passed code check; remove the "AI-assisted" label** from profiles, the CV, evidence lists and talent views, since nobody could clear it again. The underlying `ai_assisted` data stays in `work` (a forward-only migration can drop it later).
- **Proof tasks (Q6): removed with paths.** (Round 10: no `proof_task` entries were ever issued; the kind is removed.)
- **Faculty accounts (Q4): deleted immediately**, with no notice email, through identity's normal account deletion; faculty signup closes in the same release. The production deletion is run only after Ahmed confirms it at that step.
- **Survey (Q26): keep the tick and cross, keep the "final after 10 minutes" note.** Two changes only: it **appears after the post has been read** (the qualified view), and it **stops being a separate boxed strip**: it becomes part of the post's own footer, so it doesn't pull the eye away from the post. Not chosen: fewer questions, a Skip, results after answering (the public line behaves as today).

Round 4 (2026-12-14):
- **Order (Q34): 1 removals; 2 public post preview, image viewer, survey; 3 events for everyone, guests, organisers, event and society chats; 4 project ideas; 5 DM overhaul.** **Q35: one PR per part, each on top of PR #151's branch (`ux-fixes`).**
- **Project ideas (Q22, Q25): up and down votes as arrows, Reddit style, and anyone can start a venture from an idea.** CLAUDE.md's "No likes, reactions or saves on posts" names posts; ideas aren't posts, so this is allowed as written, but it is the first public score on content, so it is logged as a deliberate exception: votes never touch rank, the feed or anything paid. Details in Q40.
- **Idea reach (Q23, Q24): the Openings "Project ideas" card and the Explore tab only.** No Global-feed post, no signed-out preview of ideas.
- **University-feed posts for signed-out visitors (Q27): a teaser with the sign-up bar**: author, first line, blurred image, "This post is for <University> students. Sign up with your university email to see it." Global-feed posts show in full.

Round 5 (2026-12-14):
- **Guests (Q15, Q19): Public events take any email; campus events take guests whose email is on that university's domain; all-students events take any university email.** Elsewhere signed-out visitors see a teaser with "Sign up to register".
- **Paid tickets (Q10): any host can sell tickets, and Skilient handles the money.** Reverses "Skilient never handles the money"; the receipt-upload flow retires. Planned in section 5b; its open questions are Q41 to Q48.
- **Guest data (Q18): hosts see guests' name and email**, with a line on the registration form saying so.
- **Idea votes (Q40): net score; default sort Top this week, with Top all time and New as tabs; ideas below -5 collapse behind "Show anyway".**

Round 6 (2026-12-14):
- **Business setup (Q41): nothing set up yet.** No gateway account, payout provider, lawyer or tax adviser. Paid tickets are built on the `simulated` gateway until a provider is signed (5b.5).
- **Fee (Q42): no Skilient fee on a host's first paid event; a percentage after that.** Ahmed's words: "buyer pays on top and host absorbs it"; how the two split is asked again in round 7 (Q49), with the rate (Q50).
- **Payout timing (Q43): faster for verified hosts.** Verified societies and organisations are paid before the event; students and unverified hosts after it. The detail (how often, how much held back) is Q51.
- **When paid tickets ship (Q48):** Ahmed asked for the question to be explained; done in 5b.5 and asked again in round 7.

Round 7 (2026-12-14):
- **When (Q48): events first, paid tickets after.** Part 3 releases anyone-can-host, guests, organisers, event and society chats with free tickets; **part 3b** is paid tickets with Skilient collecting, built in parallel on the `simulated` gateway, live once a provider is signed and a lawyer has confirmed the model.
- **Interim (Q52): societies keep today's receipt-upload paid tickets until part 3b goes live**; the receipt flow retires that day. Students and organisations run free events until then.
- **Fee split (Q49): the host chooses per paid event** whether the buyer pays the fee on top or the host absorbs it from the payout (Eventbrite style). No Skilient fee on a host's first paid event.
- **Fee rate (Q50): decided later**; a config value `events.ticket_fee` (percentage, plus whether the gateway's cost is passed on), starting at 0%.

Round 8 (2026-12-14):
- **Message requests (Q33):** Ahmed said students can already change this in their settings. **Checked on PR #151's branch: they can't.** Settings → Chat holds only the read-receipts switch (`app/(app)/settings/chat/page.tsx`); Settings → Profile sets who sees the full profile (friends, university, global), not who may message; `messaging`'s `getOrCreateDm` (`services/messaging/src/store/threads.ts`) opens a DM only between friends or a pair in `dm_allowances` (accepted application, skill swap), with no setting. So "who can message me" is a new setting; its default is asked again in round 9.
- **Public preview comments (Q28): the first 3 comments, read-only**, with the count and "Sign up to join the conversation". Those commenters' names and avatars become visible to anyone with the link.
- **Student host limits (Q14): at most 3 upcoming published events, and the account must be at least 14 days old to publish.** Both config values in `events.limits`.
- **Verified hosts' payouts (Q51): weekly, 80% of sales so far, 20% held until 3 days after the event.** A cancellation is refunded from the held 20% and then from the host's future payouts.

Round 9 (2026-12-14):
- **Message requests (Q33): a new setting in Settings → Chat, default "My university".** Choices: Everyone on Skilient, My university, Friends only.
- **Old data (Q5): tables of removed features are dropped** in a forward-only migration in the same release. (Round 10: none of the removed features ever issued a Record entry, so nothing needs keeping.)
- **Native app (Q36): not now; PWA only**, with an "Add to Home Screen" moment on iPhone after the first chat so push works there.
- **Refund costs (Q46): whoever cancels bears the gateway's fee.** The host cancels: the buyer gets everything back and the fee comes out of the host's payout. The buyer cancels within policy: the refund is the price minus the gateway's fee, shown before they confirm.

Round 10 (2026-12-14, corrections):
- **`/faculty` (Q8): deleted, no redirect.** Links to it are removed.
- **"Credentials" (Q17): the certificates that go on the profile.** Event certificates appear automatically in the profile's Credentials section, signed and verifiable (section 5.2). Round 11 gives each 5 rank points.
- **Record certificates already issued (Q3): none were ever issued**, so nothing needs keeping and the tables are dropped. Read as: the removed features' tables and the `taught` and `proof_task` kinds; the Record itself stays, since event certificates are Record entries.

Round 11 (2026-12-14):
- **Event certificates (Q53): worth 5 rank points each.** Attended and completed certificates from verified hosts, counted in ranking's Record part with its existing limits (30-day hold, 50 points per host, 100 for the Record). Formula v3 (section 5.2).

Round 12 (2026-12-14, answers to part 1's questions):
- **Hackathons: events, with no judging in Skilient.** "Judging and everything else go into organiser's headache": the organiser enters placements at close-out (section 4.1). Market's hackathons and judges retire in part 3.
- **Luminary: the teacher-endorsement-or-hire condition goes** in formula v3 (section 5.2).
- **Billing's faculty panel (`uni.faculty_panel`): removed** from university plans, grants and the registry in part 1 (billing `0003`).
- **Recruiters' skill competitions: stay off.** They don't become events; they stay in `market` behind the recruiter-portal flag.

## 14. Tools that would help

- **Figma** (connected): if you have designs for chat, the image viewer or the survey, share the links and I build from them; otherwise I can put mockups into Figma for you to approve before building.
- **Sentry** (connected): I can read production errors for the post links and chat before changing them.
- **PostHog MCP server** (not connected): real numbers on survey answer rates, chat use and event funnels would settle several questions above with data instead of opinion.
- **A production count** (you run it, or connect read access): faculty accounts, passed code checks, events and registrations. Sizes the data side of section 3.
- **Skills already here**: `impeccable` for critique and polish of the chat, viewer and survey screens; Playwright for screenshots in both themes.

## 15. Build plan

One PR per part, each on top of `ux-fixes` (PR #151, not merged). Each part ends with typecheck, lint, unit, contract and E2E green, the design gates in both themes, and its decisions in `docs/decisions.md`.

| Part | What ships | Main services |
| --- | --- | --- |
| **1. Removals** | Faculty portal, faculty signup and accounts (deleted on Ahmed's go), code checks, paths, proof tasks, skill swap, billing's faculty panel; the "AI-assisted" label off every surface; tables dropped; `0012_seed_starter_proof_tasks.sql` never ships; PRD 5.21 and 5.32 marked removed | work, identity, people, market, credentials, ranking, notify, trust, messaging, billing, web |
| **2. Quick wins** | Public post preview (full for Global, teaser for University, first 3 comments, the bottom bar, Open Graph images, `noindex`); the image viewer with comments (intercepting route); the survey folded into the post footer, after reading | content, web |
| **3. Events for everyone** | Hosts (student, society, organisation); simple and advanced creation; audiences incl. Public; organiser accounts and workspace with staff verification; guests by email code, tickets by email, check-in, claim and "claim with another email"; certificates only from verified hosts, 5 rank points each (formula v3, which also drops Luminary's teacher-or-hire condition); hackathons as events, judged by the organiser; event and society chats; student limits | community, market, identity, credentials, ranking, content, messaging, notify, web |
| **3b. Paid tickets** | Skilient collects through a provider, holds, pays out (weekly 80% for verified hosts, after the event for others), refunds, fee config, host payout details; built on the simulated gateway, live after the provider and lawyer; receipt upload retires that day | billing, community, notify, trust, web |
| **4. Project ideas** | Any student posts; global; votes; start a venture from an idea; comments; Openings card and Explore tab | work, web |
| **5. Chat** | Message requests and the new setting; app-like screens; sent, delivered, seen; presence; swipe and long-press; any emoji; inbox pins, archive, filters; in-app toasts; iPhone home-screen prompt; load re-measured | messaging, realtime, people, notify, web |

**Status.** All parts of the December 2026 rework — Part 1 (removals), Part 2 (public post preview, photo viewer, survey), Part 3 (3.1–3.5 events for everyone, guests, certificates & formula v3, organisers, event/society chats & hackathons), Part 3b (paid tickets on simulated gateway behind `events.ticket_fee.gateway_enabled`), Part 4 (global student project ideas), and Part 5 (DM & chat overhaul + grouped chat push) — are implemented on `claude/upbeat-clarke-n6ums1` with decisions logged in `docs/decisions.md`. Manual human steps below remain before live production cutover.

**What Ahmed does by hand**
- Payments: pick and contact providers (Safepay, Swich, Simpaisa, Easypaisa), a fintech lawyer on the aggregation question, a tax adviser. Part 3b goes live only after these.
- Say go before faculty accounts are deleted in production (part 1).
- Optionally: a production count (faculty accounts, passed code checks, paid society events) to size part 1's data work.
- Confirm or change the eight defaults in section 12.
