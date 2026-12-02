# W13: web call map

Date: 2026-12-02. Branch: `w13`. Workstream: W13, re-pointing `apps/web` from Supabase to the Azure services.

How this was made. I scanned `apps/web/app`, `lib`, `components` and `proxy.ts` (`.ts` and `.tsx` only; `supabase/`, `tests/` and `scripts/` skipped) with a small script, then counted what it found. The patterns were `.rpc(` with its first argument, the helpers that pass a SQL function name as a string (`call(ctx, supabase, userId, "name", ...)` from `lib/actions/rpc.ts`, `rpcAction({ fn })` from `lib/actions/recruit-run.ts`, `rpcJson("name")` from `lib/data/rpc-json.ts` and the copy in `lib/data/teach.ts`, `apiCall(..., "api_x")` in `lib/api/v1.ts`, `threadAction`/`memberCall`/`ventureCall` in `lib/actions/ventures.ts`, the `CLAIMS` table in `lib/actions/ops/inbox.ts`), then every quoted string that equals a public SQL function name from `supabase/migrations/` (to catch any other wrapper), `.from("table")`, `.storage.from(bucket)`, `publicImageUrl`, `.auth.*`, `.channel(`/`postgres_changes`/`broadcast`, and `functions.invoke`. `RpcForm` takes a server action, not a SQL name, so its callers are counted through the actions. `lib/billing/registry.ts` lists SQL names as data (`PAID_ACTIONS`); those lines are not calls and are not counted, but they must change to method names. Owners and methods come from `docs/azure/<service>-function-bins.md` and the `rpc` lines of `packages/contracts/proto/skilient/<service>/v1/*.proto`. A function counts as "yes" when a method with the same name (or the `Ops` form of it) exists in the owning service's proto and the bins sheet agrees on the owner. "check" means I could not settle the method from the sheets and protos; the slice owner must confirm it. Each slice owns its rows; a row sits in the slice of its owning service, whichever file calls it.

The wrappers `public.x` over `private.x` are one row (the web only ever names the public one). Faculty portal functions (`teacher_*`, ideas, supervision, reviews) are owned by `work` but not ported: the faculty portal waits (decision 2026-11-22). They are listed as missing so slice C sees them, and the pages that call them need a decision before W13 reaches them.

## Summary

Counts are per call site for "call sites", per distinct row for the others. "Distinct SQL functions" is rows of kind rpc; "tables" counts `.from("table")` sites; "storage" counts `.storage.from` sites plus `publicImageUrl` sites; "auth" counts `.auth.*` sites; "realtime" counts channels; "edge fn" counts `functions.invoke`. "Missing" is rows whose method does not exist or only partly exists; "check" is rows I could not settle.

| Slice | Service | rpc call sites | Distinct SQL functions | Table sites | Storage sites | Auth sites | Realtime | Edge fn | Missing (no/partial) | Check |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| A | identity | 32 | 18 | 10 | 0 | 34 | 0 | 0 | 0 | 8 |
| A | people | 49 | 45 | 40 | 0 | 0 | 0 | 0 | 0 | 2 |
| A | platform | 2 | 2 | 0 | 0 | 46 | 1 | 0 | 0 | 0 |
| **A** | **total** | **83** | **65** | **50** | **0** | **80** | **1** | **0** | **0** | **10** |
| B | content | 21 | 20 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
| B | messaging | 22 | 20 | 1 | 0 | 0 | 1 | 0 | 1 | 1 |
| B | realtime | 0 | 0 | 0 | 0 | 0 | 6 | 0 | 0 | 3 |
| B | media | 1 | 1 | 0 | 71 | 0 | 0 | 0 | 0 | 14 |
| B | notify | 12 | 12 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| **B** | **total** | **56** | **53** | **1** | **71** | **0** | **7** | **0** | **1** | **19** |
| C | work | 151 | 147 | 45 | 0 | 0 | 0 | 2 | 53 | 21 |
| C | ranking | 15 | 14 | 1 | 0 | 0 | 0 | 0 | 0 | 1 |
| C | community | 77 | 71 | 0 | 0 | 0 | 1 | 0 | 0 | 0 |
| C | credentials | 31 | 29 | 14 | 0 | 0 | 0 | 2 | 0 | 5 |
| **C** | **total** | **274** | **261** | **60** | **0** | **0** | **1** | **4** | **53** | **27** |
| D | trust | 45 | 42 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| D | market | 205 | 199 | 0 | 0 | 0 | 1 | 0 | 3 | 5 |
| D | billing | 44 | 40 | 0 | 0 | 0 | 0 | 0 | 1 | 0 |
| **D** | **total** | **294** | **281** | **0** | **0** | **0** | **1** | **0** | **4** | **5** |
| | **All** | **707** | **660** | **111** | **71** | **80** | **10** | **4** | **58** | **61** |

## Slice A: Foundation (identity, people, platform)

| SQL function or table | Kind | Web callers | Service | Method | Exists |
| --- | --- | --- | --- | --- | --- |
| `cancel_account_deletion` | rpc | `lib/actions/account.ts` | identity | CancelAccountDeletion | yes |
| `create_mfa_backup_codes` | rpc | `lib/actions/mfa.ts` | identity | CreateBackupCodes | yes |
| `delete_mfa_backup_codes` | rpc | `lib/actions/mfa.ts` | identity | DeleteBackupCodes | yes |
| `grant_staff_role` | rpc | `lib/actions/ops/staff.ts` | identity | GrantStaffRole | yes |
| `is_staff` | rpc | `app/(app)/feed/page.tsx`, `app/api/ops/pdf-check/route.ts`, `lib/data/ops-trust.ts`, `lib/data/ops.ts` | identity | StaffRolesOf | yes |
| `log_security_event` | rpc | `lib/actions/auth.ts`, `lib/actions/mfa.ts` | identity | LogSecurityEvent | yes |
| `mfa_backup_codes_remaining` | rpc | `app/(app)/settings/security/page.tsx` | identity | BackupCodesRemaining | yes |
| `my_gate_state` | rpc | `app/auth/callback/route.ts`, `lib/actions/agreement.ts`, `lib/actions/auth.ts`, `lib/actions/mfa.ts`, `lib/data/marketing.ts`, `proxy.ts` | identity | GetGateState | yes |
| `ops_reset_mfa` | rpc | `lib/actions/ops/users.ts` | identity | OpsResetMfa | yes |
| `ops_staff` | rpc | `lib/data/ops-shell.ts` | identity | OpsStaff | yes |
| `portals_state` | rpc | `lib/data/portals.ts`, `proxy.ts` | identity | GetGateState (gate); market PortalsState (public read) | check |
| `record_sign_in` | rpc | `lib/auth/sign-in-record.ts` | identity | check (SignInPassword records the sign-in) | check |
| `request_account_deletion` | rpc | `lib/actions/account.ts` | identity | RequestAccountDeletion | yes |
| `revoke_staff_role` | rpc | `lib/actions/ops/staff.ts` | identity | RevokeStaffRole | yes |
| `security_not_me` | rpc | `lib/actions/auth.ts` | identity | SecurityNotMe | yes |
| `signin_failed` | rpc | `lib/actions/auth.ts` | identity | check (SigninStatus) | check |
| `signin_status` | rpc | `lib/actions/auth.ts` | identity | SigninStatus | yes |
| `use_mfa_backup_code` | rpc | `lib/actions/mfa.ts` | identity | UseBackupCode | yes |
| table `agreement_acceptances` | from | `app/(app)/agreement/page.tsx`, `app/auth/callback/route.ts`, `lib/actions/agreement.ts` | identity | CurrentAgreementVersion / AcceptAgreement | check |
| table `agreement_versions` | from | `lib/actions/auth.ts`, `lib/data/agreement.ts` | identity | CurrentAgreementVersion | yes |
| table `personal_email_domains` | from | `lib/actions/auth.ts`, `lib/data/universities.ts` | identity | CheckEmailDomains | yes |
| table `security_events` | from | `app/(app)/settings/security/page.tsx` | identity | ListSecurityEvents | yes |
| table `staff_roles` | from | `lib/data/ops-trust.ts` | identity | StaffRolesOf | yes |
| auth.exchangeCodeForSession | auth | `app/auth/callback/route.ts` | identity | SignInWithGoogle (callback half) | check |
| auth.mfa.challengeAndVerify | auth | `lib/actions/mfa.ts` | identity | VerifyTotp | yes |
| auth.mfa.enroll | auth | `lib/actions/mfa.ts` | identity | EnrollTotp | yes |
| auth.mfa.getAuthenticatorAssuranceLevel | auth | `app/auth/callback/route.ts`, `lib/actions/auth.ts`, `lib/actions/mfa.ts` | identity | none: read the two-factor level from the token claim | check |
| auth.mfa.listFactors | auth | `app/(app)/settings/security/page.tsx`, `lib/actions/mfa.ts` | identity | ListAuthenticators | yes |
| auth.mfa.unenroll | auth | `lib/actions/mfa.ts` | identity | RemoveTotp | yes |
| auth.resend | auth | `lib/actions/auth.ts` | identity | RequestEmailCode | check |
| auth.resetPasswordForEmail | auth | `lib/actions/auth.ts` | identity | RequestPasswordReset | yes |
| auth.signInWithOAuth | auth | `lib/actions/auth.ts` | identity | SignInWithGoogle | yes |
| auth.signInWithOtp | auth | `lib/actions/auth.ts` | identity | RequestEmailCode | yes |
| auth.signInWithPassword | auth | `lib/actions/auth.ts` | identity | SignInPassword | yes |
| auth.signOut | auth | `app/auth/callback/route.ts`, `lib/actions/auth.ts`, `proxy.ts` | identity | SignOut | yes |
| auth.signUp | auth | `lib/actions/auth.ts` | identity | SignUp | yes |
| auth.updateUser | auth | `lib/actions/auth.ts` | identity | ChangePassword / ResetPassword | yes |
| auth.verifyOtp | auth | `app/auth/confirm/route.ts`, `lib/actions/auth.ts` | identity | VerifyEmail / SignInWithCode / ResetPassword (by type) | check |
| `block_user` | rpc | `lib/actions/friends.ts` | people | BlockUser | yes |
| `cancel_friend_request` | rpc | `lib/actions/friends.ts` | people | CancelFriendRequest | yes |
| `complete_onboarding` | rpc | `lib/actions/onboarding.ts` | people | CompleteOnboarding | yes |
| `confirm_university_request` | rpc | `app/(marketing)/request-university/confirm/page.tsx` | people | ConfirmUniversityRequest | yes |
| `delete_department` | rpc | `lib/actions/uni.ts` | people | DeleteDepartment | yes |
| `delete_programme` | rpc | `lib/actions/uni.ts` | people | DeleteProgramme | yes |
| `dismiss_suggestion` | rpc | `lib/actions/community.ts` | people | DismissSuggestion | yes |
| `friendship_state` | rpc | `lib/data/friends.ts` | people | FriendshipState | yes |
| `get_profile_card` | rpc | `lib/data/profiles.ts` | people | GetProfile | yes |
| `getting_started` | rpc | `lib/data/portal.ts` | people | GettingStarted | yes |
| `mute_user` | rpc | `lib/actions/posts.ts` | people | MuteUser | yes |
| `my_blocks` | rpc | `lib/data/friends.ts` | people | ListBlocks | yes |
| `my_chat_settings` | rpc | `lib/data/chat.ts` | people | GetMyProfile | yes |
| `my_friend_requests` | rpc | `lib/data/friends.ts` | people | ListFriendRequests | yes |
| `my_friends` | rpc | `lib/data/friends.ts` | people | ListFriends | yes |
| `my_mutes` | rpc | `lib/data/posts.ts` | people | ListMutes | yes |
| `nav_badges` | rpc | `components/shell/nav-badges.tsx` | people | GetShell | yes |
| `next_best_action` | rpc | `lib/data/portal.ts` | people | NextBestAction | yes |
| `ops_add_uni_domain` | rpc | `lib/actions/ops/universities.ts` | people | OpsAddUniDomain | yes |
| `ops_batches` | rpc | `lib/data/feedback.ts` | people | OpsBatches | yes |
| `ops_open_all_universities` | rpc | `lib/actions/ops/universities.ts` | people | OpsOpenAllUniversities | yes |
| `ops_set_final_year_batch` | rpc | `lib/actions/ops/batches.ts` | people | OpsSetFinalYearBatch | yes |
| `ops_set_university_live` | rpc | `lib/actions/ops/universities.ts` | people | OpsSetUniversityLive | yes |
| `ops_university_requests` | rpc | `lib/data/ops-leads.ts` | people | OpsUniversityRequests | yes |
| `pending_friend_request_count` | rpc | `components/friends/friends-nav-link.tsx`, `lib/data/friends.ts` | people | PendingFriendRequestCount | yes |
| `people_you_may_know` | rpc | `lib/data/friends.ts` | people | PeopleYouMayKnow | yes |
| `request_university` | rpc | `lib/actions/marketing.ts` | people | RequestUniversity | yes |
| `respond_friend_request` | rpc | `lib/actions/friends.ts` | people | RespondFriendRequest | yes |
| `restart_tour` | rpc | `lib/actions/learn.ts` | people | RestartTour | yes |
| `save_department` | rpc | `lib/actions/uni.ts` | people | SaveDepartment | yes |
| `save_programme` | rpc | `lib/actions/uni.ts` | people | SaveProgramme | yes |
| `save_tour` | rpc | `lib/actions/learn.ts` | people | SaveTour | yes |
| `search_people` | rpc | `lib/data/explore.ts` | people | SearchPeople | yes |
| `see_tip` | rpc | `lib/actions/learn.ts` | people | SeeTip | yes |
| `send_friend_request` | rpc | `lib/actions/friends.ts` | people | SendFriendRequest | yes |
| `set_leaderboard_opt_out` | rpc | `lib/actions/ranking.ts` | people | SetLeaderboardOptOut | yes |
| `set_my_university` | rpc | `lib/actions/onboarding.ts` | people | SetMyUniversity | yes |
| `set_read_receipts` | rpc | `lib/actions/chat.ts` | people | SetReadReceipts | yes |
| `set_ui_state` | rpc | `lib/actions/learn.ts`, `lib/actions/uni.ts` | people | SetUiState | yes |
| `todo_counts` | rpc | `lib/data/portal.ts` | people | TodoCounts | yes |
| `tour_state` | rpc | `lib/data/portal.ts` | people | LearnState | yes |
| `unblock_user` | rpc | `lib/actions/friends.ts` | people | UnblockUser | yes |
| `unfriend` | rpc | `lib/actions/friends.ts` | people | Unfriend | yes |
| `unsubscribe_university_request` | rpc | `lib/actions/marketing.ts` | people | UnsubscribeUniversityRequest | yes |
| `username_available` | rpc | `lib/actions/profile.ts` | people | UsernameAvailable | yes |
| table `departments` | from | `app/(app)/onboarding/[step]/page.tsx`, `app/(app)/settings/profile/page.tsx` | people | DepartmentOptions | yes |
| table `onboarding_state` | from | `lib/actions/onboarding.ts` | people | GetOnboarding / Save*Step | yes |
| table `profiles` | from | `app/(app)/me/code-checks/[id]/page.tsx`, `app/(app)/onboarding/[step]/page.tsx`, `app/(app)/settings/account/delete/page.tsx`, `app/(app)/settings/privacy/page.tsx`, `app/(app)/settings/profile/page.tsx`, `app/api/record/pdf/route.ts`, +10 | people | GetMyProfile / GetProfile / UpdateProfile / SetProfileImage | check |
| table `tips_seen` | from | `lib/data/portal.ts` | people | LearnState | yes |
| table `ui_state` | from | `app/(app)/feed/page.tsx`, `lib/data/portal.ts` | people | LearnState / SetUiState / GetShell | check |
| table `universities` | from | `lib/actions/auth.ts`, `lib/data/explore.ts`, `lib/data/ops-ranking.ts`, `lib/data/ops-unis.ts` | people | ListUniversities | yes |
| table `university_domains` | from | `app/(app)/onboarding/[step]/page.tsx`, `lib/actions/auth.ts`, `lib/data/universities.ts` | people | ListUniversities | yes |
| `health_check` | rpc | `lib/health.ts` | platform | none: host health and selfcheck | n/a |
| `rate_limit` | rpc | `lib/security/rate-limit.ts` | platform | none: platform rate-limit.ts | n/a |
| auth.getClaims | auth | `lib/supabase/proxy.ts` | platform | none: web checks the session token itself (platform auth) | n/a |
| auth.getUser | auth | `app/(app)/me/code-checks/[id]/page.tsx`, `app/(app)/me/credentials/page.tsx`, `app/(auth)/reset-password/page.tsx`, `app/(auth)/signup/verify/verify-form.tsx`, `app/api/billing/invoice/[id]/route.ts`, `app/api/cv/pdf/route.ts`, +23 | platform | none: web checks the session token itself (platform auth) | n/a |
| auth.onAuthStateChange | auth | `app/(auth)/signup/verify/verify-form.tsx`, `components/providers/current-user-provider.tsx` | platform | none: client session events (current-user provider, verify form) | n/a |
| channel health-{uuid} (lib/health.ts probe) | realtime | `lib/health.ts` | platform | none: replaced by host health check | n/a |

## Slice B: Social and realtime (content, messaging, realtime, media, notify)

| SQL function or table | Kind | Web callers | Service | Method | Exists |
| --- | --- | --- | --- | --- | --- |
| `add_comment` | rpc | `lib/actions/posts.ts` | content | AddComment | yes |
| `answer_survey` | rpc | `lib/actions/posts.ts` | content | AnswerSurvey | yes |
| `create_post` | rpc | `lib/actions/posts.ts` | content | CreatePost | yes |
| `delete_comment` | rpc | `lib/actions/posts.ts` | content | DeleteComment | yes |
| `delete_post` | rpc | `lib/actions/posts.ts` | content | DeletePost | yes |
| `edit_post` | rpc | `lib/actions/posts.ts` | content | EditPost | yes |
| `feed_page` | rpc | `lib/data/posts.ts` | content | FeedPage | yes |
| `hide_post` | rpc | `lib/actions/posts.ts` | content | HidePost | yes |
| `list_posts` | rpc | `lib/data/posts.ts` | content | ListPosts | yes |
| `my_uni_announcements` | rpc | `lib/data/uni.ts` | content | check (UniversityAnnouncements or PinnedUniversityAnnouncement) | check |
| `pin_comment` | rpc | `lib/actions/posts.ts` | content | PinComment | yes |
| `pinned_announcement` | rpc | `lib/data/posts.ts` | content | PinnedAnnouncement | yes |
| `pinned_university_announcement` | rpc | `lib/data/posts.ts` | content | PinnedUniversityAnnouncement | yes |
| `post_cards` | rpc | `lib/data/posts.ts` | content | PostCards | yes |
| `post_comment_list` | rpc | `lib/data/posts.ts` | content | PostComments | yes |
| `post_insights` | rpc | `lib/actions/posts.ts` | content | PostInsights | yes |
| `record_views` | rpc | `lib/actions/posts.ts` | content | RecordViews | yes |
| `rsvp_event` | rpc | `lib/actions/posts.ts`, `lib/actions/uni.ts` | content | RsvpEvent | yes |
| `survey_for_posts` | rpc | `lib/data/posts.ts` | content | SurveyForPosts | yes |
| `vote_poll` | rpc | `lib/actions/posts.ts` | content | VotePoll | yes |
| `delete_message` | rpc | `lib/actions/chat.ts` | messaging | DeleteMessage | yes |
| `dm_receipt` | rpc | `lib/actions/chat.ts`, `lib/data/chat.ts` | messaging | DmReceipt | yes |
| `edit_message` | rpc | `lib/actions/chat.ts` | messaging | EditMessage | yes |
| `get_or_create_dm` | rpc | `lib/actions/chat.ts` | messaging | GetOrCreateDm | yes |
| `mark_thread_read` | rpc | `lib/actions/chat.ts` | messaging | MarkThreadRead | yes |
| `mute_thread` | rpc | `lib/actions/chat.ts` | messaging | MuteThread | yes |
| `my_threads` | rpc | `lib/data/chat.ts` | messaging | MyThreads | yes |
| `pin_message` | rpc | `lib/actions/chat.ts` | messaging | PinMessage | yes |
| `reaction_summary` | rpc | `lib/actions/chat.ts` | messaging | ThreadMessages (helper only; no direct method) | partial |
| `search_chats` | rpc | `lib/actions/chat.ts` | messaging | SearchChats | yes |
| `send_message` | rpc | `lib/actions/chat.ts` | messaging | SendMessage | yes |
| `share_post` | rpc | `lib/actions/community.ts` | messaging | SharePost | yes |
| `share_targets` | rpc | `lib/actions/community.ts` | messaging | ShareTargets | yes |
| `thread_messages` | rpc | `lib/data/chat.ts` | messaging | ThreadMessages | yes |
| `thread_people` | rpc | `lib/data/chat.ts` | messaging | ThreadPeople | yes |
| `thread_pins` | rpc | `lib/data/chat.ts` | messaging | ThreadPins | yes |
| `toggle_reaction` | rpc | `lib/actions/chat.ts` | messaging | ToggleReaction | yes |
| `undo_share` | rpc | `lib/actions/community.ts` | messaging | UndoShare | yes |
| `unread_chat_count` | rpc | `components/chat/chat-nav-link.tsx`, `lib/data/chat.ts` | messaging | UnreadChatCount | yes |
| `venture_chat` | rpc | `lib/data/chat.ts` | messaging | VentureChat | yes |
| table `chat_threads` | from | `lib/data/chat.ts` | messaging | VentureChat / MyThreads | check |
| channel chat:{thread} postgres_changes chat_messages | realtime | `components/chat/conversation.tsx` | messaging | realtime topic thread:{id} (messaging CanListen) | yes |
| channel chat-badge:{user} postgres_changes chat_messages | realtime | `components/chat/chat-nav-link.tsx` | realtime | topic user:{id} (badge NOTIFY) | yes |
| channel feed:{scope}:{user} postgres_changes posts | realtime | `components/posts/new-posts-pill.tsx` | realtime | topic feed:{...} (content CanListenFeed) | yes |
| channel friend-requests:{user} postgres_changes friend_requests | realtime | `components/friends/friends-nav-link.tsx` | realtime | topic user:{id}; people must NOTIFY it | check |
| channel nav-badges:{user} postgres_changes notifications and chat_messages | realtime | `components/shell/nav-badges.tsx` | realtime | topic user:{id} | yes |
| channel notifications:{user} postgres_changes notifications | realtime | `components/notifications/notification-bell.tsx` | realtime | topic user:{id}; notify must NOTIFY it | check |
| channel thread:{id} broadcast typing, reactions, pins, read | realtime | `components/chat/conversation.tsx` | realtime | topic thread:{id}; typing is client-sent, no server method found | check |
| `storage_usage` | rpc | `lib/data/ops-trust.ts` | media | StorageUsage | yes |
| bucket avatars, covers: remove | storage | `lib/actions/profile.ts` | media | none: bins say files go only when their owner lets them go | n/a |
| bucket avatars, covers: upload | storage | `lib/actions/profile.ts` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket chat-media: signed url | storage | `lib/data/chat.ts` | media | DownloadLinks | yes |
| bucket credentials: download | storage | `lib/actions/credentials.ts` | media | CheckFiles (server reads the file to check it) | check |
| bucket credentials: remove | storage | `lib/actions/credentials.ts` | media | none: bins say files go only when their owner lets them go | n/a |
| bucket credentials: signed url | storage | `lib/data/ops-trust.ts` | media | DownloadLinks | yes |
| bucket credentials: upload | storage | `components/credentials/credential-form.tsx`, `lib/actions/credentials.ts` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket cv-exports: signed url | storage | `app/api/cv/pdf/route.ts` | media | DownloadLinks | yes |
| bucket cv-exports: upload | storage | `app/api/cv/pdf/route.ts` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket event-receipts: remove | storage | `lib/actions/event-payments.ts` | media | none: bins say files go only when their owner lets them go | n/a |
| bucket event-receipts: signed url | storage | `lib/data/events.ts` | media | DownloadLinks | yes |
| bucket event-receipts: upload | storage | `lib/actions/event-payments.ts` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket feedback: remove | storage | `lib/actions/feedback.ts` | media | none: bins say files go only when their owner lets them go | n/a |
| bucket feedback: signed url | storage | `lib/data/feedback.ts` | media | DownloadLinks | yes |
| bucket feedback: upload | storage | `lib/actions/feedback.ts` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket org-documents: download | storage | `lib/actions/org-document.ts` | media | CheckFiles (server reads the file to check it) | check |
| bucket org-documents: signed url | storage | `app/(app)/ops/orgs/[id]/page.tsx` | media | DownloadLinks | yes |
| bucket org-documents: upload | storage | `components/recruit/org-document-form.tsx` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket post-media, chat-media: remove | storage | `lib/images/content-images.ts` | media | none: bins say files go only when their owner lets them go | n/a |
| bucket post-media, chat-media: upload | storage | `lib/images/content-images.ts` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket society-documents: remove | storage | `lib/actions/societies.ts` | media | none: bins say files go only when their owner lets them go | n/a |
| bucket society-documents: signed url | storage | `lib/data/societies.ts` | media | DownloadLinks | yes |
| bucket society-documents: upload | storage | `lib/actions/societies.ts` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket society-media: remove | storage | `lib/actions/societies.ts` | media | none: bins say files go only when their owner lets them go | n/a |
| bucket society-media: upload | storage | `lib/actions/events.ts`, `lib/actions/societies.ts` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket university-claims: download | storage | `lib/actions/uni.ts` | media | CheckFiles (server reads the file to check it) | check |
| bucket university-claims: signed url | storage | `app/(app)/ops/universities/claims/[id]/page.tsx` | media | DownloadLinks | yes |
| bucket university-claims: upload | storage | `components/uni/claim-form.tsx` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| bucket university-media: upload | storage | `lib/actions/uni.ts` | media | CreateUpload (server-side re-encode paths: check PutFile rules) | check |
| public image URL (lib/storage.ts publicImageUrl) | storage | `app/(app)/recruit/candidates/[id]/page.tsx`, `app/(app)/recruit/search/page.tsx`, `app/(app)/settings/profile/page.tsx`, `app/(app)/societies/[slug]/events/new/page.tsx`, `lib/actions/community.ts`, `lib/actions/profile.ts`, +13 | media | DownloadLinks (public files) | yes |
| `delete_push_subscription` | rpc | `lib/actions/community.ts` | notify | DeletePushSubscription | yes |
| `mark_all_notifications_read` | rpc | `lib/actions/notifications.ts` | notify | MarkAllRead | yes |
| `mark_notification_read` | rpc | `lib/actions/notifications.ts` | notify | MarkRead | yes |
| `my_notification_settings` | rpc | `lib/data/notifications.ts` | notify | MySettings | yes |
| `my_notifications` | rpc | `lib/data/notifications.ts` | notify | MyNotifications | yes |
| `my_push_settings` | rpc | `lib/data/notifications.ts` | notify | MyPushSettings | yes |
| `push_public_key` | rpc | `lib/actions/community.ts` | notify | PushPublicKey | yes |
| `save_push_subscription` | rpc | `lib/actions/community.ts` | notify | SavePushSubscription | yes |
| `set_notification_pref` | rpc | `lib/actions/notifications.ts` | notify | SetPref | yes |
| `set_push_pref` | rpc | `lib/actions/community.ts` | notify | SetPushPref | yes |
| `touch_activity` | rpc | `app/(app)/layout.tsx` | notify | TouchActivity | yes |
| `unread_notification_count` | rpc | `components/notifications/notification-bell.tsx` | notify | UnreadCount | yes |

## Slice C: Proof and record (work, ranking, community, credentials)

| SQL function or table | Kind | Web callers | Service | Method | Exists |
| --- | --- | --- | --- | --- | --- |
| `abandon_task` | rpc | `lib/actions/growth.ts` | work | AbandonTask | yes |
| `accept_task_review` | rpc | `lib/actions/growth.ts` | work | AcceptTaskReview | yes |
| `add_application_message` | rpc | `lib/actions/ventures.ts` | work | AddApplicationMessage | yes |
| `add_venture_deliverable` | rpc | `lib/actions/ventures.ts` | work | AddVentureDeliverable | yes |
| `application_people` | rpc | `lib/data/ventures.ts` | work | check | check |
| `apply_to_venture` | rpc | `lib/actions/ventures.ts` | work | ApplyToVenture | yes |
| `approve_teacher` | rpc | `lib/actions/ops/teachers.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `browse_ventures` | rpc | `lib/data/ventures.ts` | work | BrowseVentures | yes |
| `cancel_swap_request` | rpc | `lib/actions/growth.ts` | work | CancelSwapRequest | yes |
| `cancel_swap_session` | rpc | `lib/actions/growth.ts` | work | CancelSwapSession | yes |
| `choose_task_code_check` | rpc | `lib/actions/growth.ts` | work | ChooseTaskCodeCheck | yes |
| `claim_code_check` | rpc | `lib/actions/ops/inbox.ts`, `lib/actions/ops/trust.ts` | work | OpsClaimCodeCheck | yes |
| `claim_credential` | rpc | `lib/actions/ops/inbox.ts`, `lib/actions/ops/trust.ts` | work | OpsClaimCredential | yes |
| `claim_review_flag` | rpc | `lib/actions/ops/inbox.ts`, `lib/actions/ops/trust.ts` | work | OpsClaimReviewFlag | yes |
| `close_review_request` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `code_check_case` | rpc | `lib/data/code-checks.ts` | work | OpsCodeCheckCase | yes |
| `code_check_queue` | rpc | `lib/data/code-checks.ts` | work | OpsCodeCheckQueue | yes |
| `code_check_state` | rpc | `lib/actions/skills.ts` | work | CodeCheckState | yes |
| `confirm_contribution` | rpc | `lib/actions/ventures.ts` | work | ConfirmContribution | yes |
| `confirm_swap_session` | rpc | `lib/actions/growth.ts` | work | ConfirmSwapSession | yes |
| `correct_contribution` | rpc | `lib/actions/ventures.ts` | work | CorrectContribution | yes |
| `create_venture` | rpc | `lib/actions/ventures.ts` | work | CreateVenture | yes |
| `credential_case` | rpc | `lib/data/ops-trust.ts` | work | OpsCredentialCase | yes |
| `credential_queue` | rpc | `lib/data/ops-trust.ts` | work | OpsCredentialQueue | yes |
| `credentials_for` | rpc | `lib/data/credentials.ts` | work | CredentialsFor | yes |
| `decide_application` | rpc | `lib/actions/ventures.ts` | work | DecideApplication | yes |
| `decide_swap_note` | rpc | `lib/actions/growth.ts` | work | DecideSwapNote | yes |
| `decline_task_review` | rpc | `lib/actions/growth.ts` | work | DeclineTaskReview | yes |
| `delete_credential` | rpc | `lib/actions/credentials.ts` | work | DeleteCredential | yes |
| `delete_venture_role` | rpc | `lib/actions/ventures.ts` | work | DeleteVentureRole | yes |
| `delete_venture_update` | rpc | `lib/actions/ventures.ts` | work | DeleteVentureUpdate | yes |
| `disconnect_github` | rpc | `lib/actions/github.ts` | work | DisconnectGithub | yes |
| `end_supervision` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `end_swap` | rpc | `lib/actions/growth.ts` | work | EndSwap | yes |
| `endorse` | rpc | `lib/actions/endorsements.ts` | work | Endorse | yes |
| `endorse_options` | rpc | `lib/data/endorsements.ts` | work | EndorseOptions | yes |
| `endorsements_for` | rpc | `lib/data/endorsements.ts` | work | EndorsementsFor | yes |
| `follow_path` | rpc | `lib/actions/growth.ts` | work | FollowPath | yes |
| `follow_venture` | rpc | `lib/actions/ventures.ts` | work | FollowVenture | yes |
| `followed_venture_updates` | rpc | `lib/data/posts.ts` | work | FollowedVentureUpdates | yes |
| `grade_code_check` | rpc | `lib/actions/ops/trust.ts` | work | OpsGradeCodeCheck | yes |
| `hide_endorsement` | rpc | `lib/actions/endorsements.ts` | work | HideEndorsement | yes |
| `idea_get` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `ideas_list` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `import_faculty_csv` | rpc | `lib/actions/ops/teachers.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `invite_supervisor` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `invite_to_venture` | rpc | `lib/actions/ventures.ts` | work | InviteToVenture | yes |
| `leave_venture` | rpc | `lib/actions/ventures.ts` | work | LeaveVenture | yes |
| `link_task_repo` | rpc | `lib/actions/growth.ts` | work | LinkTaskRepo | yes |
| `link_venture_repo` | rpc | `lib/actions/ventures.ts` | work | LinkVentureRepo | yes |
| `log_contribution` | rpc | `lib/actions/ventures.ts` | work | LogContribution | yes |
| `my_code_check` | rpc | `lib/data/code-checks.ts` | work | MyCodeCheck | yes |
| `my_paths` | rpc | `lib/data/growth.ts` | work | MyPaths | yes |
| `my_skill_proofs` | rpc | `lib/actions/skills.ts` | work | SkillEvidence | check |
| `my_skills` | rpc | `lib/data/skills.ts` | work | MySkills | yes |
| `my_task` | rpc | `lib/data/growth.ts` | work | MyTask | yes |
| `ops_edit_skill` | rpc | `lib/actions/ops/config.ts` | work | missing (Q5: no command yet) | no |
| `ops_github_resync` | rpc | `lib/actions/ops/users.ts` | work | RequestGithubResync | yes |
| `ops_proof_tasks` | rpc | `lib/data/growth.ts` | work | missing (bins say work W5; not in proto) | no |
| `ops_recompute_skills` | rpc | `lib/actions/ops/users.ts` | work | missing (bins say work W5; not in proto) | no |
| `ops_save_proof_task` | rpc | `lib/actions/ops/proof-tasks.ts` | work | missing (bins say work W5; not in proto) | no |
| `ops_skills` | rpc | `lib/data/ops-config.ts` | work | SkillCatalogue | yes |
| `path_skill_drawer` | rpc | `lib/actions/growth.ts` | work | PathSkillDrawer | yes |
| `path_view` | rpc | `lib/data/growth.ts` | work | PathView | yes |
| `post_supervisor_comment` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `post_venture_update_media` | rpc | `lib/actions/ventures.ts` | work | PostVentureUpdate (media attach: content AttachUpdateMedia not in proto) | partial |
| `profile_ventures` | rpc | `lib/data/ventures.ts` | work | ProfileVentures | yes |
| `propose_swap_session` | rpc | `lib/actions/growth.ts` | work | ProposeSwapSession | yes |
| `record_github_webhook` | rpc | `app/api/github/webhook/route.ts` | work | RecordGithubWebhook | yes |
| `remove_venture_deliverable` | rpc | `lib/actions/ventures.ts` | work | RemoveVentureDeliverable | yes |
| `remove_venture_member` | rpc | `lib/actions/ventures.ts` | work | RemoveVentureMember | yes |
| `request_code_check` | rpc | `lib/actions/code-checks.ts` | work | RequestCodeCheck | yes |
| `request_github_resync` | rpc | `lib/actions/github.ts` | work | RequestGithubResync | yes |
| `request_review` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `request_swap` | rpc | `lib/actions/growth.ts` | work | RequestSwap | yes |
| `request_teacher_role` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `resolve_review_flag` | rpc | `lib/actions/ops/trust.ts` | work | OpsResolveReviewFlag | yes |
| `respond_invite` | rpc | `lib/actions/ventures.ts` | work | RespondInvite | yes |
| `respond_supervision` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `respond_swap` | rpc | `lib/actions/growth.ts` | work | RespondSwap | yes |
| `respond_swap_session` | rpc | `lib/actions/growth.ts` | work | RespondSwapSession | yes |
| `review_credential` | rpc | `lib/actions/ops/trust.ts` | work | OpsReviewCredential | yes |
| `review_flag_case` | rpc | `lib/data/ops-trust.ts` | work | OpsReviewFlagCase | yes |
| `review_flag_queue` | rpc | `lib/data/ops-trust.ts` | work | OpsReviewFlagQueue | yes |
| `review_requests_for` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `review_task` | rpc | `lib/actions/growth.ts` | work | ReviewTask | yes |
| `review_teacher_flag` | rpc | `lib/actions/ops/teachers.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `revoke_invite` | rpc | `lib/actions/ventures.ts` | work | RevokeInvite | yes |
| `revoke_teacher` | rpc | `lib/actions/ops/teachers.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `save_code_check` | rpc | `lib/actions/code-checks.ts` | work | SaveCodeCheck | yes |
| `save_idea` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `save_swap_offer` | rpc | `lib/actions/growth.ts` | work | SaveSwapOffer | yes |
| `save_swap_want` | rpc | `lib/actions/growth.ts` | work | SaveSwapWant | yes |
| `save_teacher_settings` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `save_venture_role` | rpc | `lib/actions/ventures.ts` | work | SaveVentureRole | yes |
| `search_ventures` | rpc | `lib/data/explore.ts` | work | SearchVentures | yes |
| `set_idea_status` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `set_member_role` | rpc | `lib/actions/ventures.ts` | work | SetMemberRole | yes |
| `set_venture_questions` | rpc | `lib/actions/ventures.ts` | work | SetVentureQuestions | yes |
| `start_code_check` | rpc | `lib/actions/code-checks.ts` | work | StartCodeCheck | yes |
| `start_github_link` | rpc | `app/api/github/callback/route.ts` | work | ConnectGithub | check |
| `start_review` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `start_task` | rpc | `lib/actions/growth.ts` | work | StartTask | yes |
| `start_venture_from_idea` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `submit_credential` | rpc | `lib/actions/credentials.ts` | work | SubmitCredential | yes |
| `submit_review` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `submit_task` | rpc | `lib/actions/growth.ts` | work | SubmitTask | yes |
| `supervision_for` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `supervisor_confirm_contribution` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `supervisor_thread` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `swap_notes_for` | rpc | `lib/data/growth.ts` | work | SwapNotesFor | yes |
| `swap_page` | rpc | `lib/data/growth.ts` | work | SwapPage | yes |
| `swap_teachers` | rpc | `lib/data/growth.ts` | work | SwapTeachers | yes |
| `swaps_page` | rpc | `lib/data/growth.ts` | work | SwapsPage | yes |
| `task_review_page` | rpc | `lib/data/growth.ts` | work | TaskReviewPage | yes |
| `teacher_claim_code_check` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_code_check_case` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_code_check_queue` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_contributions` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_deliverables` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_endorse` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_endorse_options` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_flag_queue` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_grade_code_check` | rpc | `lib/actions/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_home` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_requests` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_review_request` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_review_requests` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_settings_get` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_state` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_venture` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teacher_ventures` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `teachers_for_venture` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `transfer_venture_ownership` | rpc | `lib/actions/ventures.ts` | work | TransferVentureOwnership | yes |
| `transition_venture` | rpc | `lib/actions/ventures.ts` | work | TransitionVenture | yes |
| `uni_approve_teacher` | rpc | `lib/actions/uni.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `uni_import_faculty` | rpc | `lib/actions/uni.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `uni_revoke_teacher` | rpc | `lib/actions/uni.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `uni_set_teacher_department` | rpc | `lib/actions/uni.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `uni_teachers` | rpc | `lib/data/uni.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `update_venture` | rpc | `lib/actions/ventures.ts` | work | UpdateVenture | yes |
| `venture_by_link` | rpc | `lib/data/ventures.ts` | work | check | check |
| `venture_counts` | rpc | `lib/data/ventures.ts` | work | check | check |
| `venture_reviews_for` | rpc | `lib/data/teach.ts` | work | missing (faculty portal deferred, decision 2026-11-22) | no |
| `venture_team` | rpc | `lib/data/ventures.ts` | work | check | check |
| `venture_verified_contributors` | rpc | `lib/data/ventures.ts` | work | VerifiedContributors | yes |
| `withdraw_application` | rpc | `lib/actions/ventures.ts` | work | WithdrawApplication | yes |
| table `application_messages` | from | `lib/data/ventures.ts` | work | AddApplicationMessage (write); read method not found | check |
| table `application_threads` | from | `lib/data/ventures.ts` | work | MyRequests | check |
| table `contributions_with_status` | from | `lib/data/me.ts`, `lib/data/ventures.ts` | work | Contributions | yes |
| table `credentials` | from | `lib/data/credentials.ts` | work | CredentialsFor / MyCredentials | yes |
| table `endorsements` | from | `lib/data/me.ts` | work | EndorsementsFor | yes |
| table `github_accounts` | from | `lib/data/github.ts`, `lib/data/skills.ts` | work | GithubOverview | check |
| table `github_commits` | from | `lib/actions/skills.ts`, `lib/data/skills.ts` | work | SkillEvidence | check |
| table `github_repos` | from | `lib/actions/skills.ts` | work | OwnerRepos / SkillEvidence | check |
| table `github_user_installations` | from | `lib/actions/github.ts` | work | GithubOverview | check |
| table `github_user_repos` | from | `lib/actions/github.ts`, `lib/data/github.ts`, `lib/data/ventures.ts` | work | GithubOverview / OwnerRepos | check |
| table `recognised_issuers` | from | `lib/data/credentials.ts`, `lib/data/ops-trust.ts` | work | none found (credentials form list) | check |
| table `skill_evidence` | from | `lib/actions/skills.ts` | work | SkillEvidence | yes |
| table `skills` | from | `lib/data/growth.ts`, `lib/data/skills.ts`, `lib/data/ventures.ts` | work | SkillCatalogue | yes |
| table `sync_jobs` | from | `lib/data/github.ts` | work | GithubOverview | check |
| table `user_skills` | from | `lib/data/me.ts`, `lib/data/skills.ts` | work | MySkills / SkillsOf | yes |
| table `venture_deliverables` | from | `lib/data/ventures.ts` | work | Deliverables | yes |
| table `venture_follows` | from | `lib/data/ventures.ts` | work | GetVenture | check |
| table `venture_invites` | from | `lib/data/ventures.ts` | work | OwnerInvites / MyRequests | check |
| table `venture_questions` | from | `lib/data/ventures.ts` | work | GetVenture | check |
| table `venture_roles` | from | `lib/data/ventures.ts` | work | GetVenture | check |
| table `venture_update_media` | from | `lib/actions/ventures.ts` | work | missing for media rows (content AttachUpdateMedia not in proto) | partial |
| table `venture_updates` | from | `lib/data/ventures.ts` | work | VentureUpdates | yes |
| table `ventures` | from | `lib/data/chat.ts`, `lib/data/me.ts`, `lib/data/posts.ts`, `lib/data/ventures.ts` | work | GetVenture / VentureCards / VentureTitles | check |
| edge fn code-check | invoke | `lib/data/code-checks.ts` | work | CodeCheckSnippet | yes |
| edge fn github-link | invoke | `app/api/github/callback/route.ts` | work | ConnectGithub (identity CompleteGithubLink for the ticket) | check |
| `add_exam_period` | rpc | `lib/actions/ops/ranking.ts` | ranking | AddExamPeriod | yes |
| `claim_ranking_flag` | rpc | `lib/actions/ops/inbox.ts`, `lib/actions/ops/ranking.ts` | ranking | ClaimRankingFlag | yes |
| `exam_period_list` | rpc | `lib/data/ops-ranking.ts` | ranking | ExamPeriodList | yes |
| `leaderboard` | rpc | `lib/data/ranking.ts` | ranking | Leaderboard | yes |
| `leaderboard_filters` | rpc | `lib/data/ranking.ts` | ranking | LeaderboardFilters | yes |
| `leaderboard_me` | rpc | `lib/data/ranking.ts` | ranking | LeaderboardMe | yes |
| `my_score` | rpc | `lib/data/ranking.ts` | ranking | MyScore | yes |
| `ranking_flag_case` | rpc | `lib/data/ops-ranking.ts` | ranking | RankingFlagCase | yes |
| `ranking_flag_queue` | rpc | `lib/data/ops-ranking.ts` | ranking | RankingFlagQueue | yes |
| `remove_exam_period` | rpc | `lib/actions/ops/ranking.ts` | ranking | RemoveExamPeriod | yes |
| `review_ranking_flag` | rpc | `lib/actions/ops/ranking.ts` | ranking | ReviewRankingFlag | yes |
| `tiers_for` | rpc | `lib/data/tiers.ts` | ranking | TiersFor | yes |
| `uni_add_exam_period` | rpc | `lib/actions/uni.ts` | ranking | UniAddExamPeriod | yes |
| `uni_remove_exam_period` | rpc | `lib/actions/uni.ts` | ranking | UniRemoveExamPeriod | yes |
| table `ranking_scores` | from | `lib/data/cv.ts` | ranking | MyScore | check |
| `add_event_staff` | rpc | `lib/actions/events.ts` | community | AddEventStaff | yes |
| `answer_cohost` | rpc | `lib/actions/events.ts` | community | AnswerCohost | yes |
| `answer_society_invite` | rpc | `lib/actions/societies.ts` | community | AnswerSocietyInvite | yes |
| `apply_induction` | rpc | `lib/actions/societies.ts` | community | ApplyInduction | yes |
| `cancel_registration` | rpc | `lib/actions/events.ts` | community | CancelRegistration | yes |
| `cancel_society_event` | rpc | `lib/actions/events.ts` | community | CancelSocietyEvent | yes |
| `check_in_email` | rpc | `lib/actions/events.ts` | community | CheckInEmail | yes |
| `check_in_person` | rpc | `lib/actions/events.ts` | community | CheckInPerson | yes |
| `check_in_scan` | rpc | `lib/actions/events.ts` | community | CheckInScan | yes |
| `check_in_search` | rpc | `lib/actions/events.ts` | community | CheckInSearch | yes |
| `claim_society` | rpc | `lib/actions/ops/inbox.ts`, `lib/actions/ops/societies.ts` | community | ClaimSociety | yes |
| `closeout_page` | rpc | `lib/data/events.ts` | community | CloseoutPage | yes |
| `confirm_payment_method` | rpc | `lib/actions/event-payments.ts` | community | ConfirmPaymentMethod | yes |
| `confirm_refund` | rpc | `lib/actions/event-payments.ts` | community | ConfirmRefund | yes |
| `confirm_term` | rpc | `lib/actions/societies.ts` | community | ConfirmTerm | yes |
| `decide_induction_application` | rpc | `lib/actions/societies.ts` | community | DecideInductionApplication | yes |
| `decide_join_request` | rpc | `lib/actions/societies.ts` | community | DecideJoinRequest | yes |
| `decide_registration` | rpc | `lib/actions/events.ts` | community | DecideRegistration | yes |
| `decide_society` | rpc | `lib/actions/ops/societies.ts` | community | DecideSociety | yes |
| `event_attendees_rows` | rpc | `app/api/events/[id]/export/route.ts`, `lib/data/events.ts` | community | EventAttendeesRows | yes |
| `event_edit_payload` | rpc | `lib/data/events.ts` | community | EventEditPayload | yes |
| `event_headcount` | rpc | `lib/actions/events.ts`, `lib/data/events.ts` | community | EventHeadcount | yes |
| `event_manage` | rpc | `app/api/events/[id]/export/route.ts`, `lib/data/events.ts` | community | EventManage | yes |
| `event_page` | rpc | `lib/data/events.ts` | community | EventPage | yes |
| `event_ticket` | rpc | `lib/data/events.ts` | community | EventTicket | yes |
| `fix_attendance` | rpc | `lib/actions/events.ts` | community | FixAttendance | yes |
| `follow_society` | rpc | `lib/actions/societies.ts` | community | FollowSociety | yes |
| `induction_round_page` | rpc | `lib/data/societies.ts` | community | InductionRoundPage | yes |
| `invite_officer` | rpc | `lib/actions/societies.ts` | community | InviteOfficer | yes |
| `issue_event_entries` | rpc | `lib/actions/events.ts` | community | IssueEventEntries | yes |
| `join_society` | rpc | `lib/actions/societies.ts` | community | JoinSociety | yes |
| `leave_society` | rpc | `lib/actions/societies.ts` | community | LeaveSociety | yes |
| `log_volunteer_hours` | rpc | `lib/actions/events.ts` | community | LogVolunteerHours | yes |
| `mark_refund_sent` | rpc | `lib/actions/event-payments.ts` | community | MarkRefundSent | yes |
| `message_registrants` | rpc | `lib/actions/events.ts` | community | MessageRegistrants | yes |
| `my_officer_societies` | rpc | `lib/data/societies.ts` | community | MyOfficerSocieties | yes |
| `my_society_invites` | rpc | `lib/data/societies.ts` | community | MySocietyInvites | yes |
| `my_society_requests` | rpc | `lib/actions/societies.ts`, `lib/data/societies.ts` | community | MySocietyRequests | yes |
| `my_tickets` | rpc | `lib/data/events.ts` | community | MyTickets | yes |
| `offer_handover` | rpc | `lib/actions/societies.ts` | community | OfferHandover | yes |
| `ops_societies` | rpc | `lib/data/societies.ts` | community | OpsSocieties | yes |
| `ops_society_case` | rpc | `lib/data/societies.ts` | community | OpsSocietyCase | yes |
| `payment_details_page` | rpc | `lib/data/societies.ts` | community | PaymentDetailsPage | yes |
| `payments_review` | rpc | `lib/data/events.ts` | community | PaymentsReview | yes |
| `propose_payment_method` | rpc | `lib/actions/event-payments.ts` | community | ProposePaymentMethod | yes |
| `publish_event` | rpc | `lib/actions/events.ts` | community | PublishEvent | yes |
| `publish_induction_round` | rpc | `lib/actions/societies.ts` | community | PublishInductionRound | yes |
| `raise_payment_issue` | rpc | `lib/actions/event-payments.ts` | community | RaisePaymentIssue | yes |
| `register_event` | rpc | `lib/actions/events.ts` | community | RegisterEvent | yes |
| `remove_event_staff` | rpc | `lib/actions/events.ts` | community | RemoveEventStaff | yes |
| `remove_officer` | rpc | `lib/actions/societies.ts` | community | RemoveOfficer | yes |
| `request_society` | rpc | `lib/actions/societies.ts` | community | RequestSociety | yes |
| `resubmit_society` | rpc | `lib/actions/societies.ts` | community | ResubmitSociety | yes |
| `review_payment` | rpc | `lib/actions/event-payments.ts` | community | ReviewPayment | yes |
| `save_induction_round` | rpc | `lib/actions/societies.ts` | community | SaveInductionRound | yes |
| `save_society_event` | rpc | `lib/actions/events.ts` | community | SaveSocietyEvent | yes |
| `self_check_in` | rpc | `lib/actions/events.ts` | community | SelfCheckIn | yes |
| `set_event_result` | rpc | `lib/actions/events.ts` | community | SetEventResult | yes |
| `set_membership_mode` | rpc | `lib/actions/societies.ts` | community | SetMembershipMode | yes |
| `set_society_images` | rpc | `lib/actions/societies.ts` | community | SetSocietyImages | yes |
| `societies_directory` | rpc | `lib/data/societies.ts` | community | SocietiesDirectory | yes |
| `society_event_code` | rpc | `lib/actions/events.ts` | community | SocietyEventCode | yes |
| `society_event_list` | rpc | `lib/data/events.ts` | community | SocietyEventList | yes |
| `society_events` | rpc | `lib/data/events.ts` | community | SocietyEvents | yes |
| `society_manage` | rpc | `lib/data/societies.ts` | community | SocietyManage | yes |
| `society_name_check` | rpc | `lib/actions/societies.ts` | community | SocietyNameCheck | yes |
| `society_page` | rpc | `lib/data/societies.ts` | community | SocietyPage | yes |
| `submit_event_feedback` | rpc | `lib/actions/events.ts` | community | SubmitEventFeedback | yes |
| `submit_receipt` | rpc | `lib/actions/event-payments.ts` | community | SubmitReceipt | yes |
| `ticket_payment` | rpc | `lib/data/events.ts` | community | TicketPayment | yes |
| `update_society` | rpc | `lib/actions/societies.ts` | community | UpdateSociety | yes |
| channel event:{id} broadcast headcount | realtime | `components/events/check-in-console.tsx` | community | topic event:{id} (community CanListenEvent) | yes |
| `claim_record_entries` | rpc | `lib/actions/record.ts` | credentials | ClaimRecordEntries | yes |
| `confirm_record_entry` | rpc | `lib/actions/record.ts` | credentials | ConfirmRecordEntry | yes |
| `correct_record_entry` | rpc | `lib/actions/record.ts` | credentials | CorrectRecordEntry | yes |
| `create_record_share_link` | rpc | `lib/actions/record.ts` | credentials | CreateRecordShareLink | yes |
| `create_share_link` | rpc | `lib/actions/cv.ts` | credentials | CreateCvShareLink | yes |
| `cv_export_rights` | rpc | `app/api/cv/pdf/route.ts`, `lib/data/cv.ts` | credentials | CvExportRights | yes |
| `decline_record_mistake` | rpc | `lib/actions/record.ts` | credentials | DeclineRecordMistake | yes |
| `my_record` | rpc | `lib/data/record.ts` | credentials | MyRecord | yes |
| `open_record_share` | rpc | `lib/data/record.ts` | credentials | OpenRecordShare | yes |
| `open_shared_cv` | rpc | `lib/data/cv.ts` | credentials | OpenSharedCv | yes |
| `ops_cv_records` | rpc | `lib/data/cv.ts` | credentials | OpsCvRecords | yes |
| `ops_record_entry` | rpc | `lib/data/record.ts` | credentials | OpsRecordEntry | yes |
| `ops_revoke_cv` | rpc | `lib/actions/ops/cv.ts` | credentials | OpsRevokeCv | yes |
| `record_cv_export` | rpc | `app/api/cv/pdf/route.ts` | credentials | RecordCvExport | yes |
| `record_highlights` | rpc | `lib/data/record.ts` | credentials | RecordHighlights | yes |
| `record_pdf_export` | rpc | `app/api/record/pdf/route.ts` | credentials | RecordPdfExport | yes |
| `record_waiting` | rpc | `app/(app)/onboarding/done/page.tsx`, `lib/data/record.ts` | credentials | RecordWaiting | yes |
| `report_record_mistake` | rpc | `lib/actions/record.ts` | credentials | ReportRecordMistake | yes |
| `revoke_cv` | rpc | `lib/actions/cv.ts` | credentials | RevokeCv | yes |
| `revoke_record_entry` | rpc | `lib/actions/record.ts` | credentials | RevokeRecordEntry | yes |
| `revoke_record_share_link` | rpc | `lib/actions/record.ts` | credentials | RevokeRecordShareLink | yes |
| `revoke_share_link` | rpc | `lib/actions/cv.ts` | credentials | RevokeCvShareLink | yes |
| `save_cv_activities` | rpc | `lib/actions/record.ts` | credentials | SaveCvActivities | yes |
| `save_cv_settings` | rpc | `lib/actions/cv.ts` | credentials | SaveCvSettings | yes |
| `set_record_display` | rpc | `lib/actions/record.ts` | credentials | SetRecordDisplay | yes |
| `society_record_page` | rpc | `lib/data/record.ts` | credentials | SocietyRecordPage | yes |
| `verify_cv` | rpc | `lib/data/cv.ts` | credentials | VerifyCv | yes |
| `verify_record_entry` | rpc | `lib/data/record.ts` | credentials | VerifyRecordEntry | yes |
| `verify_record_transcript` | rpc | `lib/data/record.ts` | credentials | VerifyRecordTranscript | yes |
| table `cv_pdf_exports` | from | `lib/data/cv.ts` | credentials | PdfStatus | check |
| table `cv_records` | from | `app/api/cv/pdf/route.ts`, `lib/data/cv.ts` | credentials | MyCv | check |
| table `cv_settings` | from | `app/(app)/settings/privacy/page.tsx`, `lib/data/cv.ts`, `lib/data/record.ts` | credentials | MyCv / SaveCvSettings | check |
| table `cv_share_links` | from | `app/(app)/settings/privacy/page.tsx`, `lib/data/cv.ts` | credentials | MyCv | check |
| table `cv_views` | from | `lib/data/cv.ts` | credentials | MyCv | check |
| table `record_entries` | from | `app/api/record/pdf/route.ts`, `lib/data/record.ts` | credentials | MyRecord / MyEntries | yes |
| table `signing_keys` | from | `app/.well-known/skilient-cv-keys.json/route.ts` | credentials | PublicKeys | yes |
| edge fn cv-sign | invoke | `lib/actions/cv.ts`, `lib/data/cv.ts` | credentials | IssueCv | yes |

## Slice D: Portals, staff, money (market, trust, billing)

| SQL function or table | Kind | Web callers | Service | Method | Exists |
| --- | --- | --- | --- | --- | --- |
| `claim_appeal` | rpc | `lib/actions/ops/inbox.ts`, `lib/actions/ops/sanctions.ts` | trust | ClaimAppeal | yes |
| `claim_case` | rpc | `lib/actions/ops/inbox.ts`, `lib/actions/ops/moderation.ts` | trust | ClaimCase | yes |
| `claim_feedback` | rpc | `lib/actions/ops/feedback.ts`, `lib/actions/ops/inbox.ts` | trust | ClaimFeedback | yes |
| `decide_appeal` | rpc | `lib/actions/ops/sanctions.ts` | trust | DecideAppeal | yes |
| `feedback_case` | rpc | `lib/data/feedback.ts` | trust | FeedbackCase | yes |
| `feedback_queue` | rpc | `lib/data/feedback.ts` | trust | FeedbackQueue | yes |
| `lift_sanction` | rpc | `lib/actions/ops/sanctions.ts` | trust | LiftSanction | yes |
| `my_appealable` | rpc | `lib/data/sanctions.ts` | trust | MyAppealable | yes |
| `my_appeals` | rpc | `lib/data/sanctions.ts` | trust | MyAppeals | yes |
| `my_feedback` | rpc | `lib/data/feedback.ts` | trust | MyFeedback | yes |
| `my_moderation_notice` | rpc | `lib/data/ops.ts` | trust | MyModerationNotice | yes |
| `my_restriction` | rpc | `lib/data/sanctions.ts` | trust | MyRestriction | yes |
| `ops_appeal_case` | rpc | `lib/data/sanctions.ts` | trust | OpsAppealCase | yes |
| `ops_appeals` | rpc | `lib/data/sanctions.ts` | trust | OpsAppeals | yes |
| `ops_audit_export` | rpc | `app/api/ops/audit/export/route.ts` | trust | OpsAuditExport | yes |
| `ops_audit_filters` | rpc | `lib/data/ops-shell.ts` | trust | OpsAuditFilters | yes |
| `ops_audit_search` | rpc | `lib/data/ops-shell.ts` | trust | OpsAuditSearch | yes |
| `ops_case` | rpc | `lib/data/ops.ts` | trust | OpsCase | yes |
| `ops_case_owner` | rpc | `app/(app)/ops/reports/[id]/page.tsx` | trust | OpsCaseOwner | yes |
| `ops_config_history` | rpc | `lib/data/ops-config.ts` | trust | OpsConfigHistory | yes |
| `ops_config_keys` | rpc | `lib/data/ops-config.ts` | trust | OpsConfigKeys | yes |
| `ops_file_appeal` | rpc | `lib/actions/ops/sanctions.ts` | trust | OpsFileAppeal | yes |
| `ops_find_account` | rpc | `lib/data/sanctions.ts` | trust | OpsFindAccount | yes |
| `ops_inbox` | rpc | `lib/data/ops-shell.ts` | trust | OpsInbox | yes |
| `ops_metrics` | rpc | `lib/data/ops-config.ts` | trust | OpsMetrics | yes |
| `ops_queue` | rpc | `lib/data/ops.ts` | trust | OpsQueue | yes |
| `ops_sanctions` | rpc | `lib/data/sanctions.ts` | trust | OpsSanctions | yes |
| `ops_set_config` | rpc | `lib/actions/ops/config.ts` | trust | OpsSetConfig | yes |
| `ops_user_record` | rpc | `lib/data/ops-users.ts` | trust | OpsUserRecord | yes |
| `ops_user_search` | rpc | `lib/data/ops-users.ts` | trust | OpsUserSearch | yes |
| `ops_view_as_page` | rpc | `lib/data/ops-users.ts` | trust | OpsViewAsPage | yes |
| `ops_view_as_start` | rpc | `lib/actions/ops/users.ts` | trust | OpsViewAsStart | yes |
| `record_brevo_email_signal` | rpc | `app/api/webhooks/brevo/route.ts` | trust | RecordEmailSignal | yes |
| `record_service_signal` | rpc | `lib/billing/record.ts` | trust | RecordServiceSignal | yes |
| `record_web_vitals` | rpc | `app/api/vitals/route.ts` | trust | RecordWebVitals | yes |
| `resolve_case` | rpc | `lib/actions/ops/moderation.ts` | trust | ResolveCase | yes |
| `respond_feedback` | rpc | `lib/actions/ops/feedback.ts` | trust | RespondFeedback | yes |
| `sanction_org` | rpc | `lib/actions/ops/sanctions.ts` | trust | SanctionOrg | yes |
| `sanction_user` | rpc | `lib/actions/ops/sanctions.ts` | trust | SanctionUser | yes |
| `submit_appeal` | rpc | `lib/actions/appeals.ts` | trust | SubmitAppeal | yes |
| `submit_feedback` | rpc | `lib/actions/feedback.ts` | trust | SubmitFeedback | yes |
| `submit_report` | rpc | `lib/actions/reports.ts` | trust | SubmitReport | yes |
| `accept_fair_invite` | rpc | `lib/actions/uni.ts` | market | AcceptFairInvite | yes |
| `accept_org_invite` | rpc | `lib/features/organizations/actions.ts` | market | AcceptOrgInvite | yes |
| `accept_uni_invite` | rpc | `lib/actions/uni.ts` | market | AcceptUniInvite | yes |
| `add_booth_slots` | rpc | `lib/actions/uni.ts` | market | AddBoothSlots | yes |
| `add_note` | rpc | `lib/features/shortlists/actions.ts` | market | AddNote | yes |
| `add_to_shortlist` | rpc | `lib/features/shortlists/actions.ts` | market | AddToShortlist | yes |
| `answer_fair_call` | rpc | `lib/actions/uni.ts` | market | AnswerFairCall | yes |
| `answer_hire_outcome` | rpc | `lib/features/hiring/actions.ts` | market | AnswerHireOutcome | yes |
| `answer_uni_question` | rpc | `lib/actions/uni.ts` | market | AnswerUniQuestion | yes |
| `api_candidate` | rpc | `app/api/v1/candidates/[id]/route.ts` | market | ApiCandidate | yes |
| `api_job_applications` | rpc | `app/api/v1/jobs/[id]/applications/route.ts` | market | ApiJobApplications | yes |
| `api_settings` | rpc | `lib/features/recruiter-api/data.ts` | market | ApiSettings | yes |
| `api_shortlist_candidates` | rpc | `app/api/v1/shortlists/[id]/candidates/route.ts` | market | ApiShortlistCandidates | yes |
| `api_shortlists` | rpc | `app/api/v1/shortlists/route.ts` | market | ApiShortlists | yes |
| `application_get` | rpc | `lib/features/job-applications/data.ts` | market | ApplicationGet | yes |
| `apply_to_job` | rpc | `lib/features/job-applications/actions.ts` | market | ApplyToJob | yes |
| `archive_badge` | rpc | `lib/actions/uni.ts` | market | ArchiveBadge | yes |
| `award_badge` | rpc | `lib/actions/uni.ts` | market | AwardBadge | yes |
| `awards_for` | rpc | `lib/data/uni.ts` | market | AwardsFor | yes |
| `block_company` | rpc | `lib/features/privacy/actions.ts` | market | BlockCompany | yes |
| `book_fair_slot` | rpc | `lib/actions/uni.ts` | market | BookFairSlot | yes |
| `booth_queue` | rpc | `lib/data/uni.ts` | market | BoothQueue | yes |
| `bulk_move_applications` | rpc | `lib/features/job-applications/actions.ts` | market | BulkMoveApplications | yes |
| `cancel_event` | rpc | `lib/actions/uni.ts` | market | CancelEvent | yes |
| `cancel_rsvp` | rpc | `lib/actions/uni.ts` | market | CancelRsvp | yes |
| `check_in_event` | rpc | `lib/actions/uni.ts` | market | CheckInEvent | yes |
| `choose_seats` | rpc | `lib/actions/billing.ts` | market | ChooseSeats | yes |
| `close_contact_chat` | rpc | `lib/features/contact-requests/actions.ts` | market | CloseContactChat | yes |
| `close_job` | rpc | `lib/features/job-postings/actions.ts` | market | CloseJob | yes |
| `company_page` | rpc | `lib/features/public-opportunities/data.ts` | market | CompanyPage | yes |
| `competition_manage` | rpc | `lib/features/competitions/data.ts` | market | CompetitionManage | yes |
| `competition_public` | rpc | `lib/features/competitions/data.ts` | market | CompetitionPublic | yes |
| `competitions_for_org` | rpc | `lib/features/competitions/data.ts` | market | CompetitionsForOrg | yes |
| `create_api_token` | rpc | `lib/features/recruiter-api/actions.ts` | market | CreateApiToken | yes |
| `create_organization` | rpc | `lib/features/organizations/actions.ts` | market | CreateOrganization | yes |
| `create_shortlist` | rpc | `lib/features/shortlists/actions.ts` | market | CreateShortlist | yes |
| `create_team` | rpc | `lib/features/competitions/actions.ts` | market | CreateTeam | yes |
| `create_webhook` | rpc | `lib/features/recruiter-api/actions.ts` | market | CreateWebhook | yes |
| `decide_final_year_batch` | rpc | `lib/actions/uni.ts` | market | DecideFinalYearBatch | yes |
| `decide_org` | rpc | `lib/actions/ops/orgs.ts` | market | DecideOrg | yes |
| `decide_uni_claim` | rpc | `lib/actions/uni.ts` | market | DecideUniClaim | yes |
| `decide_uni_domain` | rpc | `lib/actions/uni.ts` | market | DecideUniDomain | yes |
| `delete_ecosphere_page` | rpc | `lib/actions/uni.ts` | market | DeleteEcospherePage | yes |
| `delete_note` | rpc | `lib/features/shortlists/actions.ts` | market | DeleteNote | yes |
| `delete_saved_search` | rpc | `lib/features/saved-searches/actions.ts` | market | DeleteSavedSearch | yes |
| `delete_shortlist` | rpc | `lib/features/shortlists/actions.ts` | market | DeleteShortlist | yes |
| `delete_webhook` | rpc | `lib/features/recruiter-api/actions.ts` | market | DeleteWebhook | yes |
| `ecosphere_home` | rpc | `lib/data/uni.ts` | market | EcosphereHome | yes |
| `ecosphere_page` | rpc | `lib/data/uni.ts` | market | EcospherePage | yes |
| `event_checkin_code` | rpc | `lib/actions/uni.ts` | market | EventCheckinCode | yes |
| `event_detail` | rpc | `lib/data/uni.ts` | market | EventDetail | yes |
| `events_list` | rpc | `lib/data/uni.ts` | market | EventsList | yes |
| `fair_call_next` | rpc | `lib/actions/uni.ts` | market | FairCallNext | yes |
| `fair_invite_preview` | rpc | `lib/actions/uni.ts`, `lib/data/uni.ts` | market | FairInvitePreview | yes |
| `fair_mark` | rpc | `lib/actions/uni.ts` | market | FairMark | yes |
| `fair_view` | rpc | `lib/data/uni.ts` | market | FairView | yes |
| `finish_competition` | rpc | `lib/features/competitions/actions.ts` | market | FinishCompetition | yes |
| `finish_hackathon` | rpc | `lib/actions/uni.ts` | market | FinishHackathon | yes |
| `hires_list` | rpc | `lib/features/hiring/data.ts` | market | HiresList | yes |
| `invite_fair_company` | rpc | `lib/actions/uni.ts` | market | InviteFairCompany | yes |
| `invite_org_member` | rpc | `lib/features/organizations/actions.ts` | market | InviteOrgMember | yes |
| `invite_team_member` | rpc | `lib/features/competitions/actions.ts` | market | InviteTeamMember | yes |
| `invite_to_apply` | rpc | `lib/features/job-applications/actions.ts` | market | InviteToApply | yes |
| `invite_uni_admin` | rpc | `lib/actions/uni.ts` | market | InviteUniAdmin | yes |
| `job_applicants` | rpc | `lib/features/job-applications/data.ts` | market | JobApplicants | yes |
| `job_get` | rpc | `lib/features/job-postings/data.ts` | market | JobGet | yes |
| `job_public` | rpc | `lib/features/public-opportunities/data.ts` | market | JobPublic | yes |
| `jobs_for_org` | rpc | `lib/features/job-postings/data.ts` | market | JobsForOrg | yes |
| `join_fair_queue` | rpc | `lib/actions/uni.ts` | market | JoinFairQueue | yes |
| `judge_hackathon` | rpc | `lib/data/uni.ts` | market | JudgeHackathon | yes |
| `judge_score_team` | rpc | `lib/actions/uni.ts` | market | JudgeScoreTeam | yes |
| `landing_stats` | rpc | `lib/data/marketing.ts` | market | missing (read model; no method) | no |
| `leave_fair_booth` | rpc | `lib/actions/uni.ts` | market | LeaveFairBooth | yes |
| `mark_openings_seen` | rpc | `lib/actions/community.ts` | market | MarkOpeningsSeen | yes |
| `move_application` | rpc | `lib/features/job-applications/actions.ts` | market | MoveApplication | yes |
| `my_blocked_companies` | rpc | `lib/features/privacy/data.ts` | market | MyBlockedCompanies | yes |
| `my_contact_requests` | rpc | `lib/features/contact-requests/data.ts` | market | MyContactRequests | yes |
| `my_ecosphere` | rpc | `lib/data/uni.ts` | market | MyEcosphere | yes |
| `my_judging` | rpc | `lib/data/uni.ts` | market | MyJudging | yes |
| `my_org` | rpc | `lib/features/organizations/actions.ts`, `lib/features/organizations/data.ts` | market | MyOrg | yes |
| `my_org_document` | rpc | `app/(app)/org/(portal)/settings/page.tsx` | market | MyOrgDocument | yes |
| `my_org_invites` | rpc | `lib/features/organizations/data.ts` | market | MyOrgInvites | yes |
| `my_profile_viewers` | rpc | `lib/features/privacy/data.ts` | market | MyProfileViewers | yes |
| `my_record_viewers` | rpc | `lib/data/uni.ts` | market | MyRecordViewers | yes |
| `my_recruiter_prefs` | rpc | `lib/features/privacy/data.ts` | market | MyRecruiterPrefs | yes |
| `my_uni` | rpc | `lib/actions/uni.ts`, `lib/data/uni.ts` | market | MyUni | yes |
| `my_uni_claim` | rpc | `lib/data/uni.ts` | market | MyUniClaim | yes |
| `my_uni_invites` | rpc | `lib/data/uni.ts` | market | MyUniInvites | yes |
| `my_uni_questions` | rpc | `lib/data/uni.ts` | market | MyUniQuestions | yes |
| `notes_for` | rpc | `lib/features/shortlists/data.ts` | market | NotesFor | yes |
| `openings` | rpc | `lib/data/openings.ts` | market | Openings | yes |
| `openings_overview` | rpc | `lib/data/openings.ts` | market | OpeningsOverview | yes |
| `openings_this_week` | rpc | `lib/data/openings.ts` | market | OpeningsThisWeek | yes |
| `opportunities` | rpc | `lib/data/portal.ts` | market | Openings | check |
| `ops_assign_uni_owner` | rpc | `lib/actions/ops/universities.ts` | market | OpsAssignUniOwner | yes |
| `ops_competitions` | rpc | `lib/data/ops-orgs.ts` | market | OpsCompetitions | yes |
| `ops_org_case` | rpc | `lib/data/ops-orgs.ts` | market | OpsOrgCase | yes |
| `ops_org_document` | rpc | `app/(app)/ops/orgs/[id]/page.tsx` | market | OpsOrgDocument | yes |
| `ops_org_reputation` | rpc | `lib/data/ops-orgs.ts` | market | OpsOrgReputation | yes |
| `ops_orgs` | rpc | `lib/data/ops-orgs.ts` | market | OpsOrgs | yes |
| `ops_remove_uni_question` | rpc | `lib/actions/uni.ts` | market | OpsRemoveUniQuestion | yes |
| `ops_resolve_spam_review` | rpc | `lib/actions/ops/orgs.ts` | market | ResolveSpamReview | yes |
| `ops_review_competition` | rpc | `lib/actions/ops/orgs.ts` | market | ReviewCompetition | yes |
| `ops_sales_leads` | rpc | `lib/data/ops-leads.ts` | market | OpsSalesLeads | yes |
| `ops_spam_reviews` | rpc | `lib/data/ops-orgs.ts` | market | OpsSpamReviews | yes |
| `ops_uni_claim` | rpc | `lib/data/uni.ts` | market | OpsUniClaim | yes |
| `ops_uni_list` | rpc | `lib/data/ops-unis.ts` | market | OpsUniList | yes |
| `ops_uni_questions` | rpc | `lib/data/uni.ts` | market | OpsUniQuestions | yes |
| `ops_uni_queue` | rpc | `lib/data/uni.ts` | market | OpsUniQueue | yes |
| `ops_uni_record` | rpc | `lib/data/ops-unis.ts` | market | OpsUniRecord | yes |
| `ops_universities` | rpc | `lib/data/teach.ts` | market | OpsUniList | check |
| `ops_university_hides` | rpc | `lib/data/uni.ts` | market | OpsUniversityHides | yes |
| `ops_update_sales_lead` | rpc | `lib/actions/ops/leads.ts` | market | UpdateSalesLead | yes |
| `org_activity` | rpc | `lib/features/talent/data.ts` | market | OrgActivity | yes |
| `org_analytics` | rpc | `lib/features/talent/data.ts` | market | OrgAnalytics | yes |
| `org_contact_requests` | rpc | `lib/features/contact-requests/data.ts` | market | OrgContactRequests | yes |
| `org_invite_preview` | rpc | `lib/data/recruit-public.ts` | market | OrgInvitePreview | yes |
| `org_members_list` | rpc | `lib/features/organizations/data.ts` | market | OrgMembersList | yes |
| `public_pricing_extras` | rpc | `lib/data/marketing.ts` | market | missing (no method) | no |
| `publish_job` | rpc | `lib/features/job-postings/actions.ts` | market | PublishJob | yes |
| `recruit_candidate` | rpc | `lib/features/talent/data.ts` | market | RecruitCandidate | yes |
| `recruit_candidate_for_code` | rpc | `lib/features/talent/data.ts` | market | CandidateForCode | yes |
| `remove_from_shortlist` | rpc | `lib/features/shortlists/actions.ts` | market | RemoveFromShortlist | yes |
| `remove_org_member` | rpc | `lib/features/organizations/actions.ts` | market | RemoveOrgMember | yes |
| `remove_uni_admin` | rpc | `lib/actions/uni.ts` | market | RemoveUniAdmin | yes |
| `remove_uni_question` | rpc | `lib/actions/uni.ts` | market | RemoveUniQuestion | yes |
| `rename_shortlist` | rpc | `lib/features/shortlists/actions.ts` | market | RenameShortlist | yes |
| `reopen_paused_job` | rpc | `lib/actions/billing.ts` | market | ReopenPausedJob | yes |
| `reorder_shortlist` | rpc | `lib/features/shortlists/actions.ts` | market | ReorderShortlist | yes |
| `request_final_year_batch` | rpc | `lib/actions/uni.ts` | market | RequestFinalYearBatch | yes |
| `request_uni_domain` | rpc | `lib/actions/uni.ts` | market | RequestUniDomain | yes |
| `respond_contact_request` | rpc | `lib/features/contact-requests/actions.ts` | market | RespondContactRequest | yes |
| `respond_team_invite` | rpc | `lib/features/competitions/actions.ts` | market | RespondTeamInvite | yes |
| `revoke_api_token` | rpc | `lib/features/recruiter-api/actions.ts` | market | RevokeApiToken | yes |
| `revoke_award` | rpc | `lib/actions/uni.ts` | market | RevokeAward | yes |
| `revoke_org_invite` | rpc | `lib/features/organizations/actions.ts` | market | RevokeOrgInvite | yes |
| `revoke_uni_invite` | rpc | `lib/actions/uni.ts` | market | RevokeUniInvite | yes |
| `save_badge` | rpc | `lib/actions/uni.ts` | market | SaveBadge | yes |
| `save_booth` | rpc | `lib/actions/uni.ts` | market | SaveBooth | yes |
| `save_branding` | rpc | `lib/actions/uni.ts` | market | SaveBranding | yes |
| `save_competition` | rpc | `lib/features/competitions/actions.ts` | market | SaveCompetition | yes |
| `save_ecosphere_modules` | rpc | `lib/actions/uni.ts` | market | SaveEcosphereModules | yes |
| `save_ecosphere_page` | rpc | `lib/actions/uni.ts` | market | SaveEcospherePage | yes |
| `save_ecosphere_structure` | rpc | `lib/actions/uni.ts` | market | SaveEcosphereStructure | yes |
| `save_event` | rpc | `lib/actions/uni.ts` | market | SaveEvent | yes |
| `save_hackathon` | rpc | `lib/actions/uni.ts` | market | SaveHackathon | yes |
| `save_job` | rpc | `lib/features/job-postings/actions.ts` | market | SaveJob | yes |
| `save_job_fair` | rpc | `lib/actions/uni.ts` | market | SaveJobFair | yes |
| `save_recruiter_prefs` | rpc | `lib/features/privacy/actions.ts` | market | SaveRecruiterPrefs | yes |
| `save_search` | rpc | `lib/features/saved-searches/actions.ts` | market | SaveSearch | yes |
| `save_uni_question` | rpc | `lib/actions/uni.ts` | market | SaveUniQuestion | yes |
| `saved_searches_list` | rpc | `lib/features/saved-searches/data.ts` | market | SavedSearchesList | yes |
| `score_team` | rpc | `lib/features/competitions/actions.ts` | market | ScoreTeam | yes |
| `search_talent` | rpc | `lib/features/talent/data.ts` | market | SearchTalent | yes |
| `send_contact_request` | rpc | `lib/features/contact-requests/actions.ts` | market | SendContactRequest | yes |
| `set_branding_image` | rpc | `lib/actions/uni.ts` | market | SetBrandingImage | yes |
| `set_job_fair_status` | rpc | `lib/actions/uni.ts` | market | SetJobFairStatus | yes |
| `set_org_member_role` | rpc | `lib/features/organizations/actions.ts` | market | SetOrgMemberRole | yes |
| `set_uni_admin_role` | rpc | `lib/actions/uni.ts` | market | SetUniAdminRole | yes |
| `shortlist_get` | rpc | `lib/features/shortlists/data.ts` | market | ShortlistGet | yes |
| `shortlists_list` | rpc | `lib/features/shortlists/data.ts` | market | ShortlistsList | yes |
| `submit_competition` | rpc | `lib/features/competitions/actions.ts` | market | SubmitCompetition | yes |
| `submit_org_document` | rpc | `lib/actions/org-document.ts` | market | SubmitOrgDocument | yes |
| `submit_repo` | rpc | `lib/features/competitions/actions.ts` | market | SubmitRepo | yes |
| `submit_sales_lead` | rpc | `lib/actions/marketing.ts` | market | SubmitSalesLead | yes |
| `submit_uni_claim` | rpc | `lib/actions/uni.ts` | market | SubmitUniClaim | yes |
| `talent_explore` | rpc | `lib/features/talent/data.ts` | market | TalentExplore | yes |
| `talent_facets` | rpc | `lib/features/talent/data.ts` | market | TalentFacets | yes |
| `transfer_uni_ownership` | rpc | `lib/actions/uni.ts` | market | TransferUniOwnership | yes |
| `unblock_company` | rpc | `lib/features/privacy/actions.ts` | market | UnblockCompany | yes |
| `uni_admins_list` | rpc | `lib/data/uni.ts` | market | UniAdminsList | yes |
| `uni_announcements` | rpc | `lib/data/uni.ts` | market | UniAnnouncements | yes |
| `uni_audit_list` | rpc | `lib/data/uni.ts` | market | UniAuditList | yes |
| `uni_badges` | rpc | `lib/data/uni.ts` | market | UniBadges | yes |
| `uni_calendar` | rpc | `lib/data/uni.ts` | market | UniCalendar | yes |
| `uni_change_slug` | rpc | `lib/actions/uni.ts` | market | check | check |
| `uni_dashboard` | rpc | `app/api/uni/export/route.ts`, `lib/data/uni.ts` | market | UniDashboard | yes |
| `uni_delete_semester` | rpc | `lib/actions/uni.ts` | market | UniDeleteSemester | yes |
| `uni_domains` | rpc | `lib/data/uni.ts` | market | UniDomains | yes |
| `uni_ecosphere` | rpc | `lib/data/uni.ts` | market | UniEcosphere | yes |
| `uni_end_announcement` | rpc | `lib/actions/uni.ts` | market | UniEndAnnouncement | yes |
| `uni_events` | rpc | `lib/data/uni.ts` | market | UniEvents | yes |
| `uni_fair` | rpc | `lib/data/uni.ts` | market | UniFair | yes |
| `uni_fairs` | rpc | `lib/data/uni.ts` | market | UniFairs | yes |
| `uni_feature_options` | rpc | `lib/data/uni.ts` | market | check | check |
| `uni_hackathons` | rpc | `lib/data/uni.ts` | market | UniHackathons | yes |
| `uni_hide` | rpc | `lib/actions/uni.ts` | market | UniHide | yes |
| `uni_home` | rpc | `lib/data/uni.ts` | market | UniHome | yes |
| `uni_invite_preview` | rpc | `lib/data/uni.ts` | market | UniInvitePreview | yes |
| `uni_moderation` | rpc | `lib/data/uni.ts` | market | UniModeration | yes |
| `uni_post_announcement` | rpc | `lib/actions/uni.ts` | market | UniPostAnnouncement | yes |
| `uni_questions` | rpc | `lib/data/uni.ts` | market | UniQuestions | yes |
| `uni_recent_feed` | rpc | `lib/data/uni.ts` | market | check | check |
| `uni_save_semester` | rpc | `lib/actions/uni.ts` | market | UniSaveSemester | yes |
| `uni_structure` | rpc | `lib/data/uni.ts` | market | UniStructure | yes |
| `uni_students` | rpc | `lib/data/uni.ts` | market | UniStudents | yes |
| `university_student_record` | rpc | `lib/data/uni.ts` | market | UniversityStudentRecord | yes |
| `update_company_page` | rpc | `lib/features/organizations/actions.ts` | market | UpdateCompanyPage | yes |
| `withdraw_job_application` | rpc | `lib/features/job-applications/actions.ts` | market | WithdrawJobApplication | yes |
| channel fair:{id} postgres_changes job_fair_queue | realtime | `components/uni/fair-live.tsx` | market | missing (realtime has no fair: topic; owner market) | no |
| `billing_overview` | rpc | `lib/data/billing.ts` | billing | BillingOverview | yes |
| `cancel_checkout` | rpc | `lib/actions/billing.ts` | billing | CancelCheckout | yes |
| `cancel_subscription` | rpc | `lib/actions/billing.ts` | billing | CancelSubscription | yes |
| `checkout_session` | rpc | `lib/actions/billing.ts`, `lib/data/billing.ts` | billing | CheckoutSession | yes |
| `create_add_on_checkout` | rpc | `lib/billing/checkout.ts` | billing | CreateAddOnCheckout | yes |
| `create_checkout` | rpc | `lib/billing/checkout.ts` | billing | CreateCheckout | yes |
| `create_invoice_checkout` | rpc | `lib/billing/checkout.ts` | billing | CreateInvoiceCheckout | yes |
| `dispute_hire_fee` | rpc | `lib/actions/billing.ts` | billing | DisputeHireFee | yes |
| `invoice_document` | rpc | `app/api/billing/invoice/[id]/route.ts` | billing | InvoiceDocument | yes |
| `may_use_simulated` | rpc | `lib/actions/billing.ts`, `lib/billing/checkout.ts` | billing | MayUseSimulated | yes |
| `my_entitlements` | rpc | `lib/billing/entitlements.ts` | billing | MyEntitlements | yes |
| `ops_billing_search` | rpc | `lib/data/billing.ts` | billing | OpsBillingSearch | yes |
| `ops_billing_subject` | rpc | `lib/data/billing.ts` | billing | OpsBillingSubject | yes |
| `ops_billing_tasks` | rpc | `lib/data/billing.ts` | billing | OpsBillingTasks | yes |
| `ops_close_task` | rpc | `lib/actions/ops/billing.ts` | billing | OpsCloseTask | yes |
| `ops_comp_plan` | rpc | `lib/actions/ops/billing.ts` | billing | OpsCompPlan | yes |
| `ops_end_subscription` | rpc | `lib/actions/ops/billing.ts` | billing | OpsEndSubscription | yes |
| `ops_gateway_activity` | rpc | `lib/data/billing.ts` | billing | OpsGatewayActivity | yes |
| `ops_grant` | rpc | `lib/actions/ops/billing.ts` | billing | OpsGrant | yes |
| `ops_issue_licence` | rpc | `lib/actions/ops/billing.ts` | billing | OpsIssueLicence | yes |
| `ops_mark_invoice_paid` | rpc | `lib/actions/ops/billing.ts` | billing | OpsMarkInvoicePaid | yes |
| `ops_plans` | rpc | `lib/data/ops-config.ts` | billing | OpsPlans | yes |
| `ops_quota_override` | rpc | `lib/actions/ops/billing.ts` | billing | OpsQuotaOverride | yes |
| `ops_refund` | rpc | `lib/actions/ops/billing.ts` | billing | OpsRefund | yes |
| `ops_resolve_hire_fee` | rpc | `lib/actions/ops/billing.ts` | billing | OpsResolveHireFee | yes |
| `ops_revenue` | rpc | `lib/data/billing.ts` | billing | OpsRevenue | yes |
| `ops_revoke_grant` | rpc | `lib/actions/ops/billing.ts` | billing | OpsRevokeGrant | yes |
| `ops_set_plan_price` | rpc | `lib/actions/ops/config.ts` | billing | OpsSetPlanPrice | yes |
| `ops_set_tax_rate` | rpc | `lib/actions/ops/billing.ts` | billing | OpsSetTaxRate | yes |
| `ops_simulate` | rpc | `lib/actions/ops/billing.ts` | billing | OpsSimulate | yes |
| `ops_void_invoice` | rpc | `lib/actions/ops/billing.ts` | billing | OpsVoidInvoice | yes |
| `org_plan` | rpc | `lib/features/organizations/data.ts` | billing | OrgPlan | yes |
| `public_plans` | rpc | `lib/data/marketing.ts` | billing | missing (not in the bins sheets) | no |
| `record_billing_event` | rpc | `lib/billing/record.ts` | billing | RecordGatewayEvent | yes |
| `request_licence` | rpc | `lib/actions/billing.ts` | billing | RequestLicence | yes |
| `require_entitlement` | rpc | `lib/actions/rpc.ts`, `lib/billing/entitlements.ts` | billing | RequireEntitlement | yes |
| `save_billing_details` | rpc | `lib/actions/billing.ts` | billing | SaveBillingDetails | yes |
| `schedule_plan_change` | rpc | `lib/actions/billing.ts` | billing | SchedulePlanChange | yes |
| `start_trial` | rpc | `lib/actions/billing.ts` | billing | StartTrial | yes |
| `uni_sponsorship` | rpc | `lib/data/uni.ts` | billing | UniSponsorship | yes |

## Missing methods

Rows whose method is missing or only partly there, grouped by the owning service. The faculty rows wait on the faculty-portal decision.

### messaging (1)

| Row | Kind | Exists | Note | Web callers |
| --- | --- | --- | --- | --- |
| `reaction_summary` | rpc | partial | ThreadMessages (helper only; no direct method) | `lib/actions/chat.ts` |

### work (53)

| Row | Kind | Exists | Note | Web callers |
| --- | --- | --- | --- | --- |
| `approve_teacher` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/ops/teachers.ts` |
| `close_review_request` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `end_supervision` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `idea_get` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `ideas_list` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `import_faculty_csv` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/ops/teachers.ts` |
| `invite_supervisor` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `ops_edit_skill` | rpc | no | missing (Q5: no command yet) | `lib/actions/ops/config.ts` |
| `ops_proof_tasks` | rpc | no | missing (bins say work W5; not in proto) | `lib/data/growth.ts` |
| `ops_recompute_skills` | rpc | no | missing (bins say work W5; not in proto) | `lib/actions/ops/users.ts` |
| `ops_save_proof_task` | rpc | no | missing (bins say work W5; not in proto) | `lib/actions/ops/proof-tasks.ts` |
| `post_supervisor_comment` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `post_venture_update_media` | rpc | partial | PostVentureUpdate (media attach: content AttachUpdateMedia not in proto) | `lib/actions/ventures.ts` |
| `request_review` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `request_teacher_role` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `respond_supervision` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `review_requests_for` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `review_teacher_flag` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/ops/teachers.ts` |
| `revoke_teacher` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/ops/teachers.ts` |
| `save_idea` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `save_teacher_settings` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `set_idea_status` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `start_review` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `start_venture_from_idea` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `submit_review` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `supervision_for` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `supervisor_confirm_contribution` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `supervisor_thread` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `table venture_update_media` | from | partial | missing for media rows (content AttachUpdateMedia not in proto) | `lib/actions/ventures.ts` |
| `teacher_claim_code_check` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `teacher_code_check_case` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_code_check_queue` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_contributions` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_deliverables` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_endorse` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `teacher_endorse_options` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_flag_queue` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_grade_code_check` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/teach.ts` |
| `teacher_home` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_requests` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_review_request` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_review_requests` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_settings_get` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_state` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_venture` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teacher_ventures` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `teachers_for_venture` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |
| `uni_approve_teacher` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/uni.ts` |
| `uni_import_faculty` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/uni.ts` |
| `uni_revoke_teacher` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/uni.ts` |
| `uni_set_teacher_department` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/actions/uni.ts` |
| `uni_teachers` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/uni.ts` |
| `venture_reviews_for` | rpc | no | missing (faculty portal deferred, decision 2026-11-22) | `lib/data/teach.ts` |

### market (3)

| Row | Kind | Exists | Note | Web callers |
| --- | --- | --- | --- | --- |
| `channel fair:{id} postgres_changes job_fair_queue` | realtime | no | missing (realtime has no fair: topic; owner market) | `components/uni/fair-live.tsx` |
| `landing_stats` | rpc | no | missing (read model; no method) | `lib/data/marketing.ts` |
| `public_pricing_extras` | rpc | no | missing (no method) | `lib/data/marketing.ts` |

### billing (1)

| Row | Kind | Exists | Note | Web callers |
| --- | --- | --- | --- | --- |
| `public_plans` | rpc | no | missing (not in the bins sheets) | `lib/data/marketing.ts` |

### Rows marked check

The method could not be settled from the sheets and protos. The slice owner confirms each one.

| Row | Slice | Service | Best guess | Web callers |
| --- | --- | --- | --- | --- |
| `auth.exchangeCodeForSession` | A | identity | SignInWithGoogle (callback half) | `app/auth/callback/route.ts` |
| `auth.mfa.getAuthenticatorAssuranceLevel` | A | identity | none: read the two-factor level from the token claim | `app/auth/callback/route.ts`, `lib/actions/auth.ts`, `lib/actions/mfa.ts` |
| `auth.resend` | A | identity | RequestEmailCode | `lib/actions/auth.ts` |
| `auth.verifyOtp` | A | identity | VerifyEmail / SignInWithCode / ResetPassword (by type) | `app/auth/confirm/route.ts`, `lib/actions/auth.ts` |
| `portals_state` | A | identity | GetGateState (gate); market PortalsState (public read) | `lib/data/portals.ts`, `proxy.ts` |
| `record_sign_in` | A | identity | check (SignInPassword records the sign-in) | `lib/auth/sign-in-record.ts` |
| `signin_failed` | A | identity | check (SigninStatus) | `lib/actions/auth.ts` |
| `table agreement_acceptances` | A | identity | CurrentAgreementVersion / AcceptAgreement | `app/(app)/agreement/page.tsx`, `app/auth/callback/route.ts`, `lib/actions/agreement.ts` |
| `table profiles` | A | people | GetMyProfile / GetProfile / UpdateProfile / SetProfileImage | `app/(app)/me/code-checks/[id]/page.tsx`, `app/(app)/onboarding/[step]/page.tsx`, `app/(app)/settings/account/delete/page.tsx`, `app/(app)/settings/privacy/page.tsx`, `app/(app)/settings/profile/page.tsx`, `app/api/record/pdf/route.ts`, +10 |
| `table ui_state` | A | people | LearnState / SetUiState / GetShell | `app/(app)/feed/page.tsx`, `lib/data/portal.ts` |
| `my_uni_announcements` | B | content | check (UniversityAnnouncements or PinnedUniversityAnnouncement) | `lib/data/uni.ts` |
| `table chat_threads` | B | messaging | VentureChat / MyThreads | `lib/data/chat.ts` |
| `channel friend-requests:{user} postgres_changes friend_requests` | B | realtime | topic user:{id}; people must NOTIFY it | `components/friends/friends-nav-link.tsx` |
| `channel notifications:{user} postgres_changes notifications` | B | realtime | topic user:{id}; notify must NOTIFY it | `components/notifications/notification-bell.tsx` |
| `channel thread:{id} broadcast typing, reactions, pins, read` | B | realtime | topic thread:{id}; typing is client-sent, no server method found | `components/chat/conversation.tsx` |
| `bucket avatars, covers: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `lib/actions/profile.ts` |
| `bucket credentials: download` | B | media | CheckFiles (server reads the file to check it) | `lib/actions/credentials.ts` |
| `bucket credentials: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `components/credentials/credential-form.tsx`, `lib/actions/credentials.ts` |
| `bucket cv-exports: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `app/api/cv/pdf/route.ts` |
| `bucket event-receipts: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `lib/actions/event-payments.ts` |
| `bucket feedback: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `lib/actions/feedback.ts` |
| `bucket org-documents: download` | B | media | CheckFiles (server reads the file to check it) | `lib/actions/org-document.ts` |
| `bucket org-documents: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `components/recruit/org-document-form.tsx` |
| `bucket post-media, chat-media: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `lib/images/content-images.ts` |
| `bucket society-documents: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `lib/actions/societies.ts` |
| `bucket society-media: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `lib/actions/events.ts`, `lib/actions/societies.ts` |
| `bucket university-claims: download` | B | media | CheckFiles (server reads the file to check it) | `lib/actions/uni.ts` |
| `bucket university-claims: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `components/uni/claim-form.tsx` |
| `bucket university-media: upload` | B | media | CreateUpload (server-side re-encode paths: check PutFile rules) | `lib/actions/uni.ts` |
| `application_people` | C | work | check | `lib/data/ventures.ts` |
| `edge fn github-link` | C | work | ConnectGithub (identity CompleteGithubLink for the ticket) | `app/api/github/callback/route.ts` |
| `my_skill_proofs` | C | work | SkillEvidence | `lib/actions/skills.ts` |
| `start_github_link` | C | work | ConnectGithub | `app/api/github/callback/route.ts` |
| `table application_messages` | C | work | AddApplicationMessage (write); read method not found | `lib/data/ventures.ts` |
| `table application_threads` | C | work | MyRequests | `lib/data/ventures.ts` |
| `table github_accounts` | C | work | GithubOverview | `lib/data/github.ts`, `lib/data/skills.ts` |
| `table github_commits` | C | work | SkillEvidence | `lib/actions/skills.ts`, `lib/data/skills.ts` |
| `table github_repos` | C | work | OwnerRepos / SkillEvidence | `lib/actions/skills.ts` |
| `table github_user_installations` | C | work | GithubOverview | `lib/actions/github.ts` |
| `table github_user_repos` | C | work | GithubOverview / OwnerRepos | `lib/actions/github.ts`, `lib/data/github.ts`, `lib/data/ventures.ts` |
| `table recognised_issuers` | C | work | none found (credentials form list) | `lib/data/credentials.ts`, `lib/data/ops-trust.ts` |
| `table sync_jobs` | C | work | GithubOverview | `lib/data/github.ts` |
| `table venture_follows` | C | work | GetVenture | `lib/data/ventures.ts` |
| `table venture_invites` | C | work | OwnerInvites / MyRequests | `lib/data/ventures.ts` |
| `table venture_questions` | C | work | GetVenture | `lib/data/ventures.ts` |
| `table venture_roles` | C | work | GetVenture | `lib/data/ventures.ts` |
| `table ventures` | C | work | GetVenture / VentureCards / VentureTitles | `lib/data/chat.ts`, `lib/data/me.ts`, `lib/data/posts.ts`, `lib/data/ventures.ts` |
| `venture_by_link` | C | work | check | `lib/data/ventures.ts` |
| `venture_counts` | C | work | check | `lib/data/ventures.ts` |
| `venture_team` | C | work | check | `lib/data/ventures.ts` |
| `table ranking_scores` | C | ranking | MyScore | `lib/data/cv.ts` |
| `table cv_pdf_exports` | C | credentials | PdfStatus | `lib/data/cv.ts` |
| `table cv_records` | C | credentials | MyCv | `app/api/cv/pdf/route.ts`, `lib/data/cv.ts` |
| `table cv_settings` | C | credentials | MyCv / SaveCvSettings | `app/(app)/settings/privacy/page.tsx`, `lib/data/cv.ts`, `lib/data/record.ts` |
| `table cv_share_links` | C | credentials | MyCv | `app/(app)/settings/privacy/page.tsx`, `lib/data/cv.ts` |
| `table cv_views` | C | credentials | MyCv | `lib/data/cv.ts` |
| `opportunities` | D | market | Openings | `lib/data/portal.ts` |
| `ops_universities` | D | market | OpsUniList | `lib/data/teach.ts` |
| `uni_change_slug` | D | market | check | `lib/actions/uni.ts` |
| `uni_feature_options` | D | market | check | `lib/data/uni.ts` |
| `uni_recent_feed` | D | market | check | `lib/data/uni.ts` |

## Files with Supabase imports

Every file under `apps/web` (not `supabase/`, `tests/`, `scripts/`) that imports `@supabase/*` or `@/lib/supabase/*`. The slice is the one that owns most of what the file calls; shared helpers are slice A. Files that only import the `Database` type from `@/types/database` are not listed; that type goes with the generated database types.

| File | Imports | Slice |
| --- | --- | --- |
| `app/(app)/agreement/page.tsx` | @/lib/supabase/server | A |
| `app/(app)/feed/page.tsx` | @/lib/supabase/server | A |
| `app/(app)/layout.tsx` | @/lib/supabase/server | B |
| `app/(app)/me/code-checks/[id]/page.tsx` | @/lib/supabase/server | A |
| `app/(app)/me/credentials/page.tsx` | @/lib/supabase/server | A |
| `app/(app)/onboarding/[step]/page.tsx` | @/lib/supabase/server | A |
| `app/(app)/onboarding/done/page.tsx` | @/lib/supabase/server | C |
| `app/(app)/ops/orgs/[id]/page.tsx` | @/lib/supabase/server | B |
| `app/(app)/ops/universities/claims/[id]/page.tsx` | @/lib/supabase/server | B |
| `app/(app)/settings/account/delete/page.tsx` | @/lib/supabase/server | A |
| `app/(app)/settings/privacy/page.tsx` | @/lib/supabase/server | C |
| `app/(app)/settings/profile/page.tsx` | @/lib/supabase/server | A |
| `app/(app)/settings/security/page.tsx` | @/lib/supabase/server | A |
| `app/(auth)/reset-password/page.tsx` | @/lib/supabase/server | A |
| `app/(auth)/signup/verify/verify-form.tsx` | @/lib/supabase/client | A |
| `app/(marketing)/request-university/confirm/page.tsx` | @/lib/supabase/server | A |
| `app/.well-known/skilient-cv-keys.json/route.ts` | @supabase/supabase-js | C |
| `app/api/billing/invoice/[id]/route.ts` | @/lib/supabase/server | A |
| `app/api/cv/pdf/route.ts` | @/lib/supabase/server | C |
| `app/api/events/[id]/export/route.ts` | @/lib/supabase/server | C |
| `app/api/github/callback/route.ts` | @/lib/supabase/server | C |
| `app/api/github/webhook/route.ts` | @/lib/supabase/service | C |
| `app/api/ops/audit/export/route.ts` | @/lib/supabase/server | A |
| `app/api/ops/pdf-check/route.ts` | @/lib/supabase/server | A |
| `app/api/record/pdf/route.ts` | @/lib/supabase/server | A |
| `app/api/uni/export/route.ts` | @/lib/supabase/server | A |
| `app/api/vitals/route.ts` | @/lib/supabase/server | D |
| `app/api/webhooks/brevo/route.ts` | @/lib/supabase/service | D |
| `app/auth/callback/route.ts` | @/lib/supabase/server | A |
| `app/auth/confirm/route.ts` | @/lib/supabase/server, @supabase/supabase-js | A |
| `components/chat/chat-nav-link.tsx` | @/lib/supabase/client | B |
| `components/chat/conversation.tsx` | @/lib/supabase/client | B |
| `components/credentials/credential-form.tsx` | @/lib/supabase/client | B |
| `components/events/check-in-console.tsx` | @/lib/supabase/client | C |
| `components/friends/friends-nav-link.tsx` | @/lib/supabase/client | A |
| `components/notifications/notification-bell.tsx` | @/lib/supabase/client | B |
| `components/posts/new-posts-pill.tsx` | @/lib/supabase/client | B |
| `components/providers/current-user-provider.tsx` | @/lib/supabase/client | A |
| `components/recruit/org-document-form.tsx` | @/lib/supabase/client | B |
| `components/shell/nav-badges.tsx` | @/lib/supabase/client | A |
| `components/uni/claim-form.tsx` | @/lib/supabase/client | B |
| `components/uni/fair-live.tsx` | @/lib/supabase/client | D |
| `lib/actions/agreement.ts` | @/lib/supabase/server | A |
| `lib/actions/auth.ts` | @/lib/supabase/public, @/lib/supabase/server, @supabase/supabase-js | A |
| `lib/actions/github.ts` | @/lib/supabase/server | C |
| `lib/actions/marketing.ts` | @/lib/supabase/server | A |
| `lib/actions/mfa.ts` | @/lib/supabase/server | A |
| `lib/actions/onboarding.ts` | @/lib/supabase/server | A |
| `lib/actions/profile.ts` | @/lib/supabase/server | A |
| `lib/actions/rpc.ts` | @/lib/supabase/server | A |
| `lib/actions/skills.ts` | @/lib/supabase/server | C |
| `lib/api/v1.ts` | @/lib/supabase/public | A |
| `lib/auth/current-user.ts` | @/lib/supabase/server | A |
| `lib/auth/sign-in-record.ts` | @supabase/supabase-js | A |
| `lib/billing/entitlements.ts` | @/lib/supabase/server | D |
| `lib/billing/record.ts` | @/lib/supabase/service | D |
| `lib/data/agreement.ts` | @/lib/supabase/public | A |
| `lib/data/chat.ts` | @/lib/supabase/server | B |
| `lib/data/code-checks.ts` | @/lib/supabase/server | C |
| `lib/data/credentials.ts` | @/lib/supabase/server | C |
| `lib/data/cv.ts` | @/lib/supabase/server | C |
| `lib/data/endorsements.ts` | @/lib/supabase/server | C |
| `lib/data/events.ts` | @/lib/supabase/server | C |
| `lib/data/explore.ts` | @/lib/supabase/server | A |
| `lib/data/feedback.ts` | @/lib/supabase/server | D |
| `lib/data/friends.ts` | @/lib/supabase/server | A |
| `lib/data/github.ts` | @/lib/supabase/server | C |
| `lib/data/growth.ts` | @/lib/supabase/server | C |
| `lib/data/marketing.ts` | @/lib/supabase/public, @/lib/supabase/server | D |
| `lib/data/me.ts` | @/lib/supabase/server | C |
| `lib/data/notifications.ts` | @/lib/supabase/server | B |
| `lib/data/ops-ranking.ts` | @/lib/supabase/server | C |
| `lib/data/ops-trust.ts` | @/lib/supabase/server | C |
| `lib/data/ops-unis.ts` | @/lib/supabase/server | D |
| `lib/data/ops.ts` | @/lib/supabase/server | D |
| `lib/data/portal.ts` | @/lib/supabase/server | A |
| `lib/data/portals.ts` | @/lib/supabase/server | A |
| `lib/data/posts.ts` | @/lib/supabase/server | B |
| `lib/data/profiles.ts` | @/lib/supabase/server | A |
| `lib/data/ranking.ts` | @/lib/supabase/server | C |
| `lib/data/record.ts` | @/lib/supabase/server | C |
| `lib/data/recruit-public.ts` | @/lib/supabase/public | D |
| `lib/data/rpc-json.ts` | @/lib/supabase/server | A |
| `lib/data/skills.ts` | @/lib/supabase/server | C |
| `lib/data/societies.ts` | @/lib/supabase/server | C |
| `lib/data/teach.ts` | @/lib/supabase/server | C |
| `lib/data/tiers.ts` | @/lib/supabase/server | C |
| `lib/data/universities.ts` | @/lib/supabase/public | A |
| `lib/data/ventures.ts` | @/lib/supabase/server | C |
| `lib/features/talent/data.ts` | @/lib/supabase/server | D |
| `lib/health.ts` | @supabase/supabase-js | A |
| `lib/images/content-images.ts` | @/lib/supabase/server | B |
| `lib/security/rate-limit.ts` | @supabase/supabase-js | A |
| `lib/supabase/client.ts` | @supabase/ssr | A |
| `lib/supabase/proxy.ts` | @supabase/ssr, @supabase/supabase-js | A |
| `lib/supabase/public.ts` | @supabase/supabase-js | A |
| `lib/supabase/server.ts` | @supabase/ssr | A |
| `lib/supabase/service.ts` | @supabase/supabase-js | A |
| `proxy.ts` | @/lib/supabase/proxy | A |

Files by slice: A 47, B 14, C 27, D 11; total 99.
