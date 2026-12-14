-- The faculty portal is removed (docs/scope-2026-12-rework.md, section 3): its notices (teacher approvals, supervision,
-- reviews), their queued pushes and emails, their types and the "Faculty supervision and reviews" category with
-- everyone's choices for it go. Hackathon judge notices stay with the (closed) university portal, in "Your university",
-- until it is decided who judges. Forward-only.

delete from notify.push_queue q
 using notify.notifications n
 where n.id = q.notification_id
   and n.type in ('review_expired', 'review_received', 'review_reminder', 'review_requested', 'supervision_answered',
                  'supervision_requested', 'supervisor_comment', 'supervisor_confirmed', 'teacher_decided');

delete from notify.email_queue q
 using notify.notifications n
 where q.kind = 'instant'
   and n.id::text = q.payload ->> 'notification_id'
   and n.type in ('review_expired', 'review_received', 'review_reminder', 'review_requested', 'supervision_answered',
                  'supervision_requested', 'supervisor_comment', 'supervisor_confirmed', 'teacher_decided');

delete from notify.notifications
 where type in ('review_expired', 'review_received', 'review_reminder', 'review_requested', 'supervision_answered',
                'supervision_requested', 'supervisor_comment', 'supervisor_confirmed', 'teacher_decided');

delete from notify.types
 where type in ('review_expired', 'review_received', 'review_reminder', 'review_requested', 'supervision_answered',
                'supervision_requested', 'supervisor_comment', 'supervisor_confirmed', 'teacher_decided');

update notify.types set category = 'university' where type = 'hackathon_judge';

delete from notify.prefs where category = 'faculty';
delete from notify.push_prefs where category = 'faculty';
delete from notify.categories where category = 'faculty';
