-- Hackathons are now community events with no judging in Skilient (docs/scope-2026-12-rework.md, section 4.1 & round 12):
-- the hackathon_judge notice, any queued pushes or emails for it, and its type go. Forward-only.

delete from notify.push_queue q
 using notify.notifications n
 where n.id = q.notification_id
   and n.type = 'hackathon_judge';

delete from notify.email_queue q
 using notify.notifications n
 where q.kind = 'instant'
   and n.id::text = q.payload ->> 'notification_id'
   and n.type = 'hackathon_judge';

delete from notify.notifications
 where type = 'hackathon_judge';

delete from notify.types
 where type = 'hackathon_judge';
