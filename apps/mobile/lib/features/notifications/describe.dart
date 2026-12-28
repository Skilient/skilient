import 'package:skilient/shared/time.dart';

/// What a notice says and the page it opens.
typedef NoticeText = ({String text, String href});

/// Notify's wording for every notice (services/notify/src/domain/describe.ts, which web copies in
/// lib/notifications/describe.ts). test/features/notifications/notice_vectors.json holds the two equal: a changed or new
/// notice there is made here too.
NoticeText describeNotice({required String type, required String actorName, required String entityId, required Map<String, Object?> data}) {
  final d = _Data(data);
  final who = actorName.isEmpty ? 'Someone' : actorName;
  final venture = d.str('venture_title') ?? 'a venture';
  final ventureId = d.str('venture_id');
  final venturePath = ventureId == null ? '/ventures' : '/ventures/$ventureId';
  final eventPath = '/events/$entityId';
  final ticketPath = '/events/$entityId/ticket';
  final slug = d.str('slug') ?? '';

  switch (type) {
    case 'friend_request':
      return (text: '$who sent you a friend request.', href: '/friends?tab=received');
    case 'friend_accepted':
      return (text: '$who accepted your friend request.', href: '/friends');
    case 'application_received':
      return (text: '$who applied to join $venture.', href: '/requests');
    case 'application_decided':
      return switch (d.str('status')) {
        'accepted' => (text: "You're in: your application to $venture was accepted.", href: venturePath),
        'closed' => (text: '$venture is no longer taking applications, so yours was closed.', href: '/requests?tab=sent'),
        _ => (text: "Your application to $venture wasn't accepted this time.", href: '/requests?tab=sent'),
      };
    case 'application_withdrawn':
      return (text: '$who withdrew their application to $venture.', href: '/requests');
    case 'invite_received':
      return (text: '$who invited you to join $venture.', href: '/requests?tab=invites');
    case 'invite_answered':
      return (text: d.str('status') == 'accepted' ? '$who accepted your invite to $venture.' : '$who declined your invite to $venture.', href: venturePath);
    case 'ownership_transferred':
      return (text: d.str('role') == 'old_owner' ? 'You no longer own $venture.' : "You're now the owner of $venture.", href: venturePath);
    case 'member_left':
      return (text: '$who left $venture.', href: '$venturePath/team');
    case 'member_removed':
      return (text: 'You were removed from $venture.', href: venturePath);
    case 'venture_completed':
      return (text: '$venture is complete. Well done.', href: venturePath);
    case 'comment_received':
      return (text: '$who commented on your post: "${d.excerpt}"', href: d.postPath);
    case 'comment_reply':
      return (text: '$who replied to your comment: "${d.excerpt}"', href: d.postPath);
    case 'comment_mention':
      return (text: '$who mentioned you in a comment: "${d.excerpt}"', href: d.postPath);
    case 'content_removed':
      return (
        text: switch (d['action']) {
          'cleared' => "A moderator removed your profile's bio and photo for breaking the community guidelines.",
          'unlisted' => 'A moderator unlisted your venture for breaking the community guidelines.',
          _ => 'A moderator removed your ${d.target} for breaking the community guidelines.',
        },
        href: '/moderation/$entityId',
      );
    case 'feedback_update':
      final status = switch (d.str('status')) {
        'received' => 'received',
        'reviewing' => 'being reviewed',
        'planned' => 'planned',
        'shipped' => 'shipped',
        'wont_do' => 'closed without a change',
        _ => 'updated',
      };
      return (text: d['replied'] == true ? "Skilient replied to your feedback. It's now $status." : 'Your feedback is now $status.', href: '/feedback');
    case 'deletion_requested':
      return (text: 'Your account will be deleted on ${d.day('delete_after') ?? 'in 14 days'}. You can cancel until then.', href: '/settings/account/delete');
    case 'deletion_cancelled':
      return (text: 'Account deletion cancelled. Your account is back as it was.', href: '/settings');
    case 'moderation_warning':
      return (text: 'A moderator sent you a warning about your ${d.target}.', href: '/moderation/$entityId');
    case 'account_restricted':
      final day = d.day('until');
      return (
        text: switch (d['kind']) {
          'ban' => day == null ? 'Your Skilient account is banned.' : 'Your Skilient account is banned until $day.',
          'suspend' => 'Your account is suspended${day == null ? '' : ' until $day'}. You can still read, appeal or delete your account.',
          _ => 'Skilient moderators sent you a warning about your account.',
        },
        href: '/appeals',
      );
    case 'restriction_lifted':
      return (text: d['kind'] == 'ban' ? 'The ban on your account was lifted.' : 'The suspension on your account was lifted.', href: '/feed');
    case 'org_sanctioned':
      final org = d.str('org_name') ?? 'your organisation';
      final day = d.day('until', year: false);
      final perDay = d['per_day'] is num ? '${d['per_day']}' : 'a few';
      return (
        text: switch (d['kind']) {
          'suspend' => 'Skilient suspended $org. Contact requests and job posts are paused until it is reinstated.',
          'throttle' => 'Skilient limited $org to $perDay contact requests a day${day == null ? '' : ' until $day'}.',
          _ => 'Skilient sent $org a warning.',
        },
        href: '/appeals',
      );
    case 'appeal_decided':
      return (
        text: d['outcome'] == 'overturned' ? 'Your appeal was accepted and the decision was reversed.' : 'Your appeal was reviewed and the decision stands. This is final.',
        href: '/appeals',
      );
    case 'account_viewed':
      return (text: 'Skilient support viewed your account on ${d.day('viewed_at') ?? 'today'} for ${d.str('reason') ?? 'support'}.', href: '/notifications');
    case 'mfa_reset':
      return (text: 'Skilient support reset two-factor on your account. Turn it on again in Settings, Security.', href: '/settings/security');
    case 'chat_message':
      final thread = d.str('thread_id'), where = d.str('venture_title');
      return (text: where == null ? '$who sent you a message: "${d.excerpt}"' : '$who in $where: "${d.excerpt}"', href: thread == null ? '/chat' : '/chat/$thread');
    case 'endorsement_received':
      final skills = d['skills'] is List ? (d['skills']! as List<Object?>).whereType<String>().join(', ') : '';
      final username = d.str('username');
      return (text: '$who endorsed you for ${skills.isEmpty ? 'a skill' : skills} on $venture.', href: username == null ? venturePath : '/profile/$username#endorsements');
    case 'endorse_teammates':
      return (text: '$venture is complete. Endorse your teammates for the skills you saw them use.', href: ventureId == null ? '/ventures' : '$venturePath/team?endorse=1');
    case 'credential_reviewed':
      final title = d.str('title') ?? 'your credential';
      return (
        text: d['approved'] == true ? '$title was approved and now shows on your profile.' : "$title wasn't approved. See why on your credentials page.",
        href: '/me/credentials',
      );
    case 'credential_expired':
      return (text: '${d.str('title') ?? 'A credential'} has expired, so it no longer counts.', href: '/me/credentials');
    case 'venture_abandoned':
      return (text: '$venture was closed without finishing.', href: venturePath);
    case 'cv_refreshed':
      return (text: "Your verified CV was refreshed with this month's work. It has a new code.", href: '/me/cv');
    case 'cv_revoked':
      return (text: d['count'] == 1 || !d.has('count') ? 'Skilient revoked a version of your verified CV.' : 'Skilient revoked your verified CV.', href: '/me/cv');
    // Recruiting. Notices to students name the company, never the recruiter.
    case 'contact_request':
      return (text: '${d.str('org_name') ?? 'A company'} would like to talk to you about ${d.str('role_title') ?? 'a role'}.', href: '/openings/contact-requests/$entityId');
    case 'contact_accepted':
      final thread = d.str('thread_id');
      return (text: 'A student accepted your request about ${d.str('role_title') ?? 'the role'}. Say hello.', href: thread == null ? '/recruit/contacts' : '/chat/$thread');
    case 'contact_declined':
      return (text: 'A student declined your request about ${d.str('role_title') ?? 'the role'}. You can ask again after 90 days.', href: '/recruit/contacts');
    case 'saved_search_matches':
      final count = d['count'] is num ? d['count']! as num : 1;
      return (text: '$count new ${count == 1 ? 'student matches' : 'students match'} ${d.str('name') ?? 'your saved search'}.', href: '/recruit/search');
    case 'org_decided':
      final org = d.str('org_name') ?? 'Your organisation';
      final status = d.str('status');
      return (
        text: status == 'verified'
            ? '$org is verified. Talent search, contact requests and jobs are open.'
            : '$org is ${status == 'suspended' ? 'suspended' : 'not verified'}${d.because}.',
        href: '/recruit',
      );
    case 'org_member_joined':
      return (text: 'A teammate accepted your invitation and joined your organisation.', href: '/org/members');
    case 'org_spam_review':
      return (text: "Your organisation's contact requests are under review.", href: '/recruit');
    case 'job_application_received':
      return (text: 'A student applied to ${d.str('job_title') ?? 'your job'}.', href: '/recruit/jobs');
    case 'application_stage':
      final job = d.str('job_title') ?? 'a job', org = d.str('org_name') ?? 'The company', stage = d.str('stage'), reason = d.str('reason');
      return (
        text: switch (stage) {
          'rejected' => "$org didn't take your application for $job forward.${reason == null ? '' : ' $reason'}",
          'hired' => '$org hired you for $job. Congratulations.',
          _ => 'Your application to $job at $org moved to ${stage ?? 'the next stage'}.',
        },
        href: '/openings/applications/$entityId',
      );
    case 'job_invite':
      return (text: '${d.str('org_name') ?? 'A company'} invited you to apply for ${d.str('job_title') ?? 'a job'}.', href: '/openings/jobs/$entityId');
    case 'hire_outcome_due':
      return (text: 'Is a hire from three months ago meeting expectations? Answer in one tap.', href: '/recruit');
    case 'competition_decided':
      final title = d.str('title') ?? 'Your competition';
      return (text: d['approved'] == true ? '$title was approved and opens on its start date.' : '$title needs changes${d.because}.', href: '/recruit/competitions/$entityId');
    case 'team_invite':
      final text = '$who invited you to team ${d.str('team') ?? ''} for ${d.str('title') ?? 'a competition'}.';
      return (text: text.replaceAll(RegExp(r'\s+'), ' '), href: '/competitions/$entityId');
    case 'competition_result':
      final title = d.str('title') ?? 'the competition';
      return (
        text: d['winner'] == true
            ? 'Your team won $title. The winner badge counts toward L4, and your submission earned L3 evidence.'
            : 'Results are in for $title. Your submission earned L3 evidence.',
        href: '/competitions/$entityId',
      );
    // The university portal.
    case 'uni_claim_decided':
      return d['approved'] == true
          ? (text: "Your university claim is approved. You're the owner of its portal.", href: '/uni')
          : (text: "Your university claim wasn't approved${d.because}.", href: '/uni/claim');
    case 'uni_admin_joined':
      return (text: '$who joined your university portal.', href: '/uni/settings/admins');
    case 'uni_domain_decided':
      final reason = d.str('reason');
      return (
        text:
            '${d.str('domain') ?? 'Your domain'} was ${d['approved'] == true ? 'added: people can sign up with it now' : 'not added'}'
            '${reason == null ? '' : ' ($reason)'}.',
        href: '/uni/settings/domains',
      );
    case 'uni_batch_decided':
      return (text: 'Your final-year batch request was ${d['approved'] == true ? 'applied' : 'not applied'}${d.because}.', href: '/uni/sponsorship');
    case 'uni_announcement':
      return (text: '${d.university}: ${d.str('excerpt') ?? 'a new announcement'}', href: '/post/$entityId');
    case 'uni_award':
      return (text: '${d.university} gave you the ${d.str('award') ?? 'an'} award. It shows on your profile and your next CV.', href: '/me');
    case 'uni_question_removed':
      return (text: 'Skilient removed your onboarding question "${d.str('prompt') ?? ''}": ${d.str('reason') ?? ''}', href: '/uni/settings/ecosphere');
    case 'uni_event_reminder':
      return (text: "Tomorrow: ${d.str('title') ?? "an event you're going to"}.", href: eventPath);
    case 'uni_event_cancelled':
      return (text: '${d.str('title') ?? 'An event you were going to'} was cancelled.', href: eventPath);
    case 'content_hidden_by_university':
      final post = d.str('post_id');
      return (
        text: '${d.university} hid your ${d.commentOrPost} in the University Feed: ${d.str('reason') ?? ''}. Skilient will review it.',
        href: post == null ? '/feed' : '/post/$post',
      );
    case 'content_restored':
      return (text: 'Skilient reviewed your ${d.commentOrPost} and restored it.', href: '/feed');
    case 'fair_invite':
      return (text: 'Your company was invited to a university job fair.', href: '/recruit');
    case 'fair_called':
      return (text: '${d.str('company') ?? 'A company'} is calling you at ${d.str('fair') ?? 'the job fair'}. Answer within 5 minutes.', href: '/fairs/$entityId');
    case 'billing_payment_succeeded':
      return (text: 'Payment received: ${d.amount()} for ${d.str('title') ?? 'your plan'}${d['live'] == false ? ' (test, no real money)' : ''}.', href: d.billingHome);
    case 'billing_payment_failed':
      return (
        text: d.truthy('renewal')
            ? "We couldn't renew ${d.str('title') ?? 'your plan'}. We'll retry; everything keeps working for 7 days. Check your payment method."
            : "The payment for ${d.str('title') ?? 'your checkout'} didn't go through. Nothing was charged.",
        href: d.billingHome,
      );
    case 'billing_trial_started':
      return (text: 'Your ${d['days'] ?? 7}-day Student Pro trial has started.', href: '/settings/billing');
    case 'billing_trial_ended':
      return (text: "Your Student Pro trial has ended. You're on Free; your proof and CV stay.", href: '/settings/billing');
    case 'billing_renewal_reminder':
      return (
        text:
            '${d.str('plan') ?? 'Your plan'} ends on ${d.str('ends') ?? 'soon'} (${d['days'] ?? 'undefined'} day${d['days'] == 1 ? '' : 's'}). '
            'Pay the next period to keep it.',
        href: d.billingHome,
      );
    case 'billing_subscription_ended':
      return (text: '${d.str('plan') ?? 'Your plan'} has ended${d['reason'] == 'payment_failed' ? ' because the payment failed' : ''}. Your data is kept.', href: d.billingHome);
    case 'billing_invoice_issued':
      return (text: 'Invoice for ${d.str('title') ?? 'your licence'}, due ${d.str('due') ?? 'in 30 days'}.', href: d.billingHome);
    case 'billing_hire_fee':
      return (
        text:
            'Hiring fee invoiced: ${d.amount(currency: 'PKR')} for a ${d['kind'] == 'intern' ? 'intern' : 'full-time'} hire, '
            'due ${d.str('due') ?? 'in 30 days'}.',
        href: '/org/billing',
      );
    case 'billing_hire_fee_overdue':
      return (text: "A hiring-fee invoice is overdue. New contact requests are paused until it's paid.", href: '/org/billing');
    case 'billing_refund':
      return (text: 'Refunded ${d.amount()}.', href: d.billingHome);
    case 'billing_plan_changed':
      return (text: 'Your plan changes to ${d.str('to') ?? 'a new plan'} at renewal.', href: d.billingHome);
    case 'billing_limits_applied':
      return (text: "Your plan's limits changed: some seats became inactive, posts paused or API tokens were revoked. Nothing was deleted.", href: '/org/billing');
    case 'billing_sponsorship_started':
      return (
        text: '${d.university} now sponsors your Student Pro.${d.truthy('paying') ? ' You can cancel your own plan at the end of its period.' : ''}',
        href: '/settings/billing',
      );
    case 'billing_sponsorship_ending':
      return (text: "${d.university}'s Student Pro sponsorship ends on ${d.str('ends') ?? 'soon'}. You can continue Pro yourself.", href: '/settings/billing');
    // Societies and events.
    case 'society_decided':
      final name = d.str('society') ?? 'Your society', reason = d.str('reason');
      return (
        text: switch (d['status']) {
          'verified' => "$name is verified. You're its President: invite your officers and set it up.",
          'more_info' => reason == null ? 'Skilient needs more information about $name.' : 'Skilient needs more information about $name: $reason',
          'suspended' => reason == null ? '$name was suspended.' : '$name was suspended: $reason',
          'rejected' => reason == null ? "$name wasn't approved." : "$name wasn't approved: $reason",
          _ => '$name is active again.',
        },
        href: slug.isEmpty || d['status'] == 'rejected' ? '/societies' : '/societies/$slug',
      );
    case 'society_invite':
      final society = d.str('society') ?? 'a society';
      return (
        text: d['kind'] == 'handover' ? '$who offered you the presidency of $society.' : '$who invited you to be ${d.str('title') ?? 'an officer'} of $society.',
        href: '/societies',
      );
    case 'society_invite_answered':
      return (
        text:
            '$who ${d.truthy('accepted') ? 'accepted' : 'declined'} ${d['kind'] == 'handover' ? 'the presidency' : 'your officer invitation'} '
            'for ${d.str('society') ?? 'your society'}.',
        href: '/societies/$slug/manage',
      );
    case 'society_join_request':
      return (text: '$who asked to join ${d.str('society') ?? 'your society'}.', href: '/societies/$slug/manage#membership');
    case 'society_joined':
      return (text: "You're a member of ${d.str('society') ?? 'a society'}.", href: '/societies/$slug');
    case 'society_post':
      return (text: '${d.str('society') ?? 'A society you follow'} posted.', href: '/post/$entityId');
    case 'induction_published':
      return (text: '${d.str('society') ?? 'A society'} opened inductions: ${d.str('round') ?? 'a new round'}.', href: '/societies/$slug/inductions/$entityId');
    case 'induction_applied':
      return (text: '$who applied to ${d.str('round') ?? 'your induction round'}.', href: '/societies/$slug/inductions/$entityId');
    case 'induction_decided':
      final society = d.str('society') ?? 'The society';
      if (d['shortlisted'] == true || d['status'] == 'shortlisted') {
        return (text: '$society shortlisted you in ${d.str('round') ?? 'its induction round'}.', href: '/societies/$slug/inductions/$entityId');
      }
      return (
        text: d.truthy('accepted')
            ? "$society accepted you in ${d.str('round') ?? 'its induction round'}. You're a member."
            : "$society didn't take you in ${d.str('round') ?? 'this round'}${d.truthy('expired') ? ' (no decision before it closed)' : ''}. Thanks for applying.",
        href: '/societies/$slug',
      );
    // The Record.
    case 'record_entry':
      final kind = _recordKinds[d.str('kind')];
      final title = d.str('title') ?? 'an entry', date = d.str('date');
      return (
        text:
            'New on your Record: ${kind == null ? '' : '$kind · '}$title · ${d.str('issuer') ?? 'Skilient'}${date == null ? '' : ' · $date'}'
            '${d.truthy('corrected') ? ' (corrected)' : ''}.',
        href: '/me/record',
      );
    case 'record_revoked':
      return (
        text:
            '${d.str('issuer') ?? 'The issuer'} revoked ${d.str('title') ?? 'an entry'} on your Record: ${d.str('reason') ?? 'no reason given'}. '
            'You can appeal within 30 days.',
        href: '/me/record?status=revoked',
      );
    case 'record_confirm':
      return (
        text: 'Confirm a Record entry for another officer of ${d.str('society') ?? 'your society'}: ${d.str('title') ?? 'an entry'}.',
        href: '/societies/$slug/manage#record',
      );
    case 'record_mistake':
      return (text: '$who reported a mistake on ${d.str('title') ?? 'a Record entry'} from ${d.str('society') ?? 'your society'}.', href: '/societies/$slug/manage#record');
    case 'record_mistake_declined':
      return (text: '${d.str('issuer') ?? 'The issuer'} kept ${d.str('title') ?? 'your entry'} as it is: ${d.str('note') ?? ''}'.trim(), href: '/me/record');
    case 'ranking_formula':
      return (
        text:
            'Your score now includes the Record: office-bearer terms, competition results and volunteer hours, up to 100 points. '
            'Attendance never counts, and no score goes down.',
        href: '/me/score',
      );
    case 'term_ended':
      return (text: "A term ended at ${d.str('society') ?? 'your society'}: confirm your officers' terms.", href: '/societies/$slug/manage#terms');
    case 'event_published':
      return (text: '${d.str('society') ?? 'A society you follow'} published ${d.str('event') ?? 'an event'}.', href: eventPath);
    case 'event_registration':
      final event = d.str('event') ?? 'the event';
      return (
        text: switch (d['status']) {
          'confirmed' => "You're registered for $event. Your ticket is ready.",
          'held' => 'Your seat for $event is held for 24 hours. Pay the society and upload the receipt.',
          'waitlisted' => "You're number ${d['position'] ?? '?'} on the waitlist for $event.",
          _ => "Your registration for $event is waiting for the host's approval.",
        },
        href: ticketPath,
      );
    case 'event_promoted':
      final event = d.str('event') ?? 'your event';
      return (
        text: d.truthy('paid')
            ? "A seat opened at $event: it's held for you for 24 hours. Pay and upload the receipt."
            : "A seat opened at $event: you're in. Your ticket is ready.",
        href: ticketPath,
      );
    case 'event_decided':
      final event = d.str('event') ?? 'the event';
      return switch (d['status']) {
        'declined' => (text: "The host didn't accept your registration for $event.", href: eventPath),
        'held' => (text: "You're approved for $event: your seat is held for 24 hours while you pay.", href: ticketPath),
        'waitlisted' => (text: "You're approved for $event and number ${d['position'] ?? '?'} on the waitlist.", href: ticketPath),
        _ => (text: "You're approved for $event. Your ticket is ready.", href: ticketPath),
      };
    case 'event_reminder':
      return (text: '${d['when'] == '1h' ? 'In an hour' : 'Tomorrow'}: ${d.str('event') ?? 'an event you registered for'}. Have your ticket ready.', href: ticketPath);
    case 'event_changed':
      return (text: '${d.str('event') ?? 'An event you registered for'} changed its time or place. Check the details.', href: eventPath);
    case 'event_cancelled':
      final reason = d.str('reason');
      return (
        text:
            '${d.str('event') ?? 'An event you registered for'} was cancelled${reason == null ? '.' : ': $reason'}'
            '${d.truthy('paid') ? ' The society will refund you.' : ''}',
        href: eventPath,
      );
    case 'event_message':
      return (text: '${d.str('event') ?? 'An event'}: ${d.str('body') ?? ''}', href: eventPath);
    case 'event_cohost':
      final host = d.str('society') ?? (d.has('society') && d['society'] == null ? who : 'A society');
      return (text: '$host asked ${d.truthy('you') ? 'you' : 'your society'} to co-host ${d.str('event') ?? 'an event'}.', href: eventPath);
    case 'event_staff_added':
      return (text: "You're on the check-in team for ${d.str('event') ?? 'an event'}.", href: '$eventPath/check-in');
    case 'payment_review':
      return (
        text: d.truthy('issue')
            ? '$who says they paid (${d.str('reference_code') ?? 'a ticket'}) and nobody has confirmed it.'
            : '$who uploaded a receipt for ${d.str('event') ?? 'your event'} (${d.reference}).',
        href: '$eventPath/manage?tab=payments',
      );
    case 'payment_decided':
      final event = d.str('event') ?? 'the event';
      return (
        text: d.truthy('approved')
            ? 'Your payment for $event is confirmed. Your ticket is ready.'
            : "Your receipt for $event wasn't accepted: ${d.str('reason') ?? ''}. Upload a new one within 24 hours.",
        href: ticketPath,
      );
    case 'hold_expired':
      return (text: 'Your held seat for ${d.str('event') ?? 'the event'} was released: no receipt arrived in time.', href: eventPath);
    case 'refund_requested':
      return (text: '$who cancelled and asked for a refund (${d.reference}).', href: '$eventPath/manage?tab=payments');
    case 'refund_sent':
      return (text: '${d.str('event') ?? 'The society'} says your refund was sent. Tell us if it arrived.', href: ticketPath);
    case 'refund_answered':
      return (
        text: d.truthy('received') ? '$who confirmed the refund arrived (${d.reference}).' : "$who says the refund didn't arrive (${d.reference}). Skilient will look at it.",
        href: '$eventPath/manage?tab=payments',
      );
    case 'payment_details_proposed':
      return (
        text: "$who proposed a change to ${d.str('society') ?? 'your society'}'s payment details. Another officer must confirm it.",
        href: '/societies/$slug/manage/payments',
      );
    case 'payment_details_confirmed':
      return (
        text: "$who ${d.truthy('accepted') ? 'confirmed' : 'rejected'} a change to ${d.str('society') ?? 'your society'}'s payment details.",
        href: '/societies/$slug/manage/payments',
      );
    default:
      return (text: 'You have a new notification.', href: '/notifications');
  }
}

const _recordKinds = {
  'attended': 'Attended',
  'completed': 'Completed',
  'result': 'Result',
  'office_bearer': 'Office bearer',
  'volunteer': 'Volunteer',
  'organised': 'Organised',
  'venture_completed': 'Venture completed',
};

/// A notice's facts, read as describe.ts reads them.
extension type _Data(Map<String, Object?> _data) {
  Object? operator [](String key) => _data[key];
  bool has(String key) => _data.containsKey(key);

  /// JavaScript's idea of true.
  bool truthy(String key) => !const [null, false, 0, ''].contains(_data[key]);

  /// Null for anything but words.
  String? str(String key) => _data[key] is String && (_data[key]! as String).trim().isNotEmpty ? _data[key]! as String : null;

  String get excerpt {
    final text = str('excerpt') ?? '';
    return text.length > 80 ? '${text.substring(0, 79).trimRight()}…' : text;
  }

  String get postPath => switch (str('post_id')) {
    final id? => '/post/$id#comments',
    null => '/feed',
  };

  String get target => switch (_data['target_type']) {
    final String type when const {'post', 'comment', 'message', 'venture'}.contains(type) => type,
    _ => 'profile',
  };

  String get commentOrPost => _data['kind'] == 'comment' ? 'comment' : 'post';
  String get university => str('university') ?? 'Your university';
  String get reference => str('reference_code') ?? '';
  String get because => switch (str('reason')) {
    final reason? => ': $reason',
    null => '',
  };

  String get billingHome => switch (_data['subject']) {
    'org' => '/org/billing',
    'university' => '/uni/billing',
    _ => '/settings/billing',
  };

  /// "13 September 2026", in Pakistan time.
  String? day(String key, {bool year = true}) {
    final time = DateTime.tryParse(str(key) ?? '');
    if (time == null) return null;
    final pkt = toPkt(time);
    return '${pkt.day} ${_months[pkt.month - 1]}${year ? ' ${pkt.year}' : ''}';
  }

  /// "PKR 1,234.5".
  String amount({String? currency}) {
    final raw = _data['amount'];
    final n = raw is num ? raw : num.tryParse('${raw ?? 0}') ?? 0;
    final fixed = n.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
    final at = fixed.indexOf('.');
    final whole = (at < 0 ? fixed : fixed.substring(0, at)).replaceAllMapped(RegExp(r'(?<=\d)(?=(\d{3})+$)'), (_) => ',');
    return '${currency ?? str('currency') ?? 'PKR'} $whole${at < 0 ? '' : fixed.substring(at)}';
  }
}

const _months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
