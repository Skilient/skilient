# Skilient on Azure

The backend move off Supabase. One phase, one long-lived branch (`azure`), one cutover.

| File | What it is |
| --- | --- |
| [`prd.md`](prd.md) | The backend PRD: goals and budgets, architecture, service catalogue, data layout, communication, security, operations, cost and capacity, build plan (W0 to W16), implementation plan and cutover, decisions. The source of truth for this move. |
| [`setup-checklist.md`](setup-checklist.md) | What a human must create or export: Azure, Cloudflare, GitHub, Key Vault secrets. Never holds values. |
| [`preview-envs.md`](preview-envs.md) | Pull-request previews (`pr-<n>.skilient.com`) and staging (`staging.skilient.com`): how they are built, what differs from production, isolation, cost and runbook. |
| [`../mobile/README.md`](../mobile/README.md) | The Android app: set-up, tests, builds. Its plan, gateway contract and status sit beside it. |
| [`deploy-status.md`](deploy-status.md) | What exists in Azure now, what is blocked, and the next deploy commands in order. |
| [`workstream-prompts.md`](workstream-prompts.md) | The session prompts for W6 to W10, with the order to run them. |
| `<service>-status.md`, `<service>-function-bins.md` | Per service: what is built and proven, and the tracking sheet of ported functions. |

Related:

- Product spec (unchanged by this move): [`../prd/README.md`](../prd/README.md)
- Decisions, dated: [`../decisions.md`](../decisions.md). The entries from 2026-11-22 record the answers behind this PRD.
- Supabase-era build plan, checklists and code map, kept as history only: [`../archive/supabase-era/`](../archive/supabase-era/)
- Deleting the faculty accounts in production (December 2026 rework, part 1; on Ahmed's go): [`faculty-accounts-deletion.md`](faculty-accounts-deletion.md)

Status (2026-12-06): W0–W14 complete and **production is live on Azure** (`https://skilient.com`, `https://realtime.skilient.com`) behind Cloudflare Proxy with origin IP lockdown, ACS email + Event Grid delivery webhook, and the Supabase data/storage cutover verified; see `deploy-status.md` and `cutover-status.md`.
