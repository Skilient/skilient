-- Skill swaps, paths, proof tasks and code checks are retired (docs/scope-2026-12-rework.md, section 3): their
-- notices, their queued pushes and emails, the "Paths, tasks and swaps" category with everyone's choices for it,
-- and their types go. The trust category no longer mentions code checks. Forward-only.

delete from notify.push_queue q
 using notify.notifications n
 where n.id = q.notification_id
   and n.type in (
     'code_check_graded', 'code_check_ready',
     'swap_accepted', 'swap_closed', 'swap_declined', 'swap_note', 'swap_request', 'swap_session_accepted',
     'swap_session_ask', 'swap_session_proposed', 'swap_session_reminder',
     'task_done', 'task_needs_changes', 'task_review_offer');

delete from notify.email_queue q
 using notify.notifications n
 where q.kind = 'instant'
   and n.id::text = q.payload ->> 'notification_id'
   and n.type in (
     'code_check_graded', 'code_check_ready',
     'swap_accepted', 'swap_closed', 'swap_declined', 'swap_note', 'swap_request', 'swap_session_accepted',
     'swap_session_ask', 'swap_session_proposed', 'swap_session_reminder',
     'task_done', 'task_needs_changes', 'task_review_offer');

delete from notify.notifications
 where type in (
   'code_check_graded', 'code_check_ready',
   'swap_accepted', 'swap_closed', 'swap_declined', 'swap_note', 'swap_request', 'swap_session_accepted',
   'swap_session_ask', 'swap_session_proposed', 'swap_session_reminder',
   'task_done', 'task_needs_changes', 'task_review_offer');

delete from notify.types
 where type in (
   'code_check_graded', 'code_check_ready',
   'swap_accepted', 'swap_closed', 'swap_declined', 'swap_note', 'swap_request', 'swap_session_accepted',
   'swap_session_ask', 'swap_session_proposed', 'swap_session_reminder',
   'task_done', 'task_needs_changes', 'task_review_offer');

delete from notify.prefs where category = 'growth';
delete from notify.push_prefs where category = 'growth';
delete from notify.categories where category = 'growth';

update notify.categories
   set description = 'Endorsements, credential results, and your tier.'
 where category = 'trust';
