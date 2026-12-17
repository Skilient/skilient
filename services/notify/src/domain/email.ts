/**
 * Notification emails (instant, daily digest and the one-off emails): the templates of apps/web's
 * supabase/functions/_shared/notify/email.ts, ported verbatim (test/unit/wording.test.ts holds them equal).
 */

import type { EmailCategory, EmailMessage } from "./mail";
export type { EmailMessage } from "./mail";

export function escapeHtml(value: string): string {
  return value
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&#39;");
}

function layout(title: string, bodyHtml: string, footer: string): string {
  return `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><title>${escapeHtml(title)}</title></head>
<body style="margin:0;padding:0;background:#F0EFED;color:#0E0D0B;font-family:Arial,Helvetica,sans-serif;">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#F0EFED;padding:32px 16px;"><tr><td align="center">
<table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:520px;background:#FFFFFF;border:1px solid #DAD8D3;border-radius:12px;">
<tr><td style="padding:32px 32px 8px 32px;">
<p style="margin:0 0 24px 0;font-family:Georgia,'Times New Roman',serif;font-size:22px;font-weight:700;">Skilient<span style="color:#C03910;">.</span></p>
<h1 style="margin:0 0 16px 0;font-family:Georgia,'Times New Roman',serif;font-size:24px;line-height:32px;">${escapeHtml(title)}</h1>
${bodyHtml}
</td></tr>
<tr><td style="padding:16px 32px 32px 32px;border-top:1px solid #ECEAE6;"><p style="margin:0;font-size:13px;line-height:20px;color:#5C5A55;">${escapeHtml(footer)}</p></td></tr>
</table></td></tr></table></body></html>`;
}

const p = (text: string) => `<p style="margin:0 0 16px 0;font-size:15px;line-height:24px;">${escapeHtml(text)}</p>`;
const button = (href: string, label: string) =>
  `<table role="presentation" cellpadding="0" cellspacing="0" style="margin:0 0 24px 0;"><tr><td style="border-radius:8px;background:#0E0D0B;"><a href="${escapeHtml(href)}" style="display:inline-block;padding:12px 20px;font-size:15px;font-weight:700;color:#FFFFFF;text-decoration:none;border-radius:8px;">${escapeHtml(label)}</a></td></tr></table>`;

function footerFor(appUrl: string): string {
  return `You get this because of your notification settings. Change them any time: ${appUrl}/settings/notifications`;
}

/** One notification, sent straight away. */
export function instantEmail(to: string, appUrl: string, item: { subject: string; text: string; href: string }, category: EmailCategory = "notification"): EmailMessage {
  const url = `${appUrl}${item.href}`;
  const footer = footerFor(appUrl);
  return {
    category,
    to,
    subject: item.subject,
    html: layout(item.subject, p(item.text) + button(url, "Open Skilient"), footer),
    text: `${item.text}\n\nOpen Skilient: ${url}\n\n${footer}\n`,
  };
}

/** The daily digest: up to 20 unread items, then a count of the rest. Never sent empty. */
export function digestEmail(
  to: string,
  appUrl: string,
  items: { text: string; href: string }[],
  more: number,
  category: EmailCategory = "notification",
): EmailMessage {
  const total = items.length + more;
  const subject = total === 1 ? "1 thing waiting for you on Skilient" : `${total} things waiting for you on Skilient`;
  const title = "Since you were last here";
  const listHtml = `<ul style="margin:0 0 16px 0;padding-left:20px;font-size:15px;line-height:24px;">${items
    .map((i) => `<li style="margin:0 0 8px 0;"><a href="${escapeHtml(`${appUrl}${i.href}`)}" style="color:#0E0D0B;">${escapeHtml(i.text)}</a></li>`)
    .join("")}</ul>`;
  const moreLine = more > 0 ? `And ${more} more.` : null;
  const footer = footerFor(appUrl);
  return {
    category,
    to,
    subject,
    html: layout(title, listHtml + (moreLine ? p(moreLine) : "") + button(`${appUrl}/notifications`, "See all notifications"), footer),
    text: `${title}\n\n${items.map((i) => `- ${i.text} ${appUrl}${i.href}`).join("\n")}\n${moreLine ? `\n${moreLine}\n` : ""}\nSee all: ${appUrl}/notifications\n\n${footer}\n`,
  };
}

/** The one email a university requester gets (PRD 5.1): their university is now open for signup. */
export function universityLaunchEmail(to: string, appUrl: string, university: string): EmailMessage {
  const subject = `${university} is on Skilient`;
  const join = `${appUrl}/signup?email=${encodeURIComponent(to)}`;
  const footer = "You asked us to email you when your university joined. This is the only email we send about it.";
  const body = `<p style="margin:0 0 16px 0;font-size:15px;line-height:24px;">You can now join with your university email: build with classmates, prove your skills with real work, and get a CV recruiters can check.</p>`;
  return {
    category: "notification",
    to,
    subject,
    html: layout(subject, body + button(join, "Join Skilient"), footer),
    text: `${subject}\n\nYou can now join with your university email: build with classmates, prove your skills with real work, and get a CV recruiters can check.\n\nJoin Skilient: ${join}\n\n${footer}\n`,
  };
}

/**
 * A walk-in's held Record entry (PRD 5.30): the one claim email for this event. The link is a
 * plain signup page (nothing a scanner can consume); the entry joins the Record only after
 * signing up and verifying this same address.
 */
export function recordClaimEmail(to: string, appUrl: string, event: string, society: string): EmailMessage {
  const subject = `Your entry for ${event} is waiting`;
  const join = `${appUrl}/signup?email=${encodeURIComponent(to)}`;
  const footer = "You were checked in with this address. This is the only email we send about this event; the entry is held for 180 days.";
  const line = `${society} checked you in at ${event}. Your Attended entry is held for this address. Sign up with this university email to claim it onto your Record.`;
  return {
    category: "notification",
    to,
    subject,
    html: layout(subject, `<p style="margin:0 0 16px 0;font-size:15px;line-height:24px;">${escapeHtml(line)}</p>` + button(join, "Sign up to claim it"), footer),
    text: `${subject}\n\n${line}\n\nSign up to claim it: ${join}\n\n${footer}\n`,
  };
}

/** A guest's registration as the email needs it (community's GuestContacts). */
export interface GuestEmailFacts {
  eventId: string;
  eventTitle: string;
  startsAt: string;
  location: string | null;
  link: string | null;
  host: string;
  token: string;
  waitlistPosition: number;
}

const karachi = new Intl.DateTimeFormat("en-GB", { timeZone: "Asia/Karachi", weekday: "short", day: "numeric", month: "short", hour: "numeric", minute: "2-digit", hour12: true });
/** "Sat 21 Dec, 6:00 pm" in Pakistan time. */
export function guestWhen(iso: string): string {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return "";
  const parts = Object.fromEntries(karachi.formatToParts(d).map((x) => [x.type, x.value]));
  return `${parts["weekday"]} ${parts["day"]} ${parts["month"]}, ${parts["hour"]}:${parts["minute"]} ${String(parts["dayPeriod"] ?? "").toLowerCase()}`.trim();
}

/**
 * A guest's event email (December 2026 rework, part 3.2): a guest registered without an account, so their ticket,
 * waitlist and host's decision, reminders, the host's messages, changes and a cancellation come by email, each with
 * the link to their ticket page (QR, calendar, cancel, emails off).
 */
export function guestEventEmail(
  to: string,
  appUrl: string,
  g: GuestEmailFacts,
  what: { kind: "status"; status: string; reason: string } | { kind: "reminder"; when: string } | { kind: "message"; body: string } | { kind: "changed" } | { kind: "cancelled"; reason: string | null },
): EmailMessage {
  const ticket = `${appUrl}/events/${g.eventId}/guest?t=${encodeURIComponent(g.token)}`;
  const when = guestWhen(g.startsAt);
  const where = g.link ? "Online" : (g.location ?? "");
  const details = [when, where, g.host ? `Hosted by ${g.host}` : ""].filter(Boolean).join(". ") + ".";
  let subject: string;
  let lines: string[];
  let cta: string | null = "Open your ticket";
  switch (what.kind) {
    case "status":
      if (what.status === "confirmed") {
        subject = what.reason === "promoted" ? `A spot opened: you're in for ${g.eventTitle}` : `You're registered: ${g.eventTitle}`;
        lines = [details, "Open your ticket to show its QR code at the door and add the event to your calendar."];
      } else if (what.status === "pending") {
        subject = `Registration received: ${g.eventTitle}`;
        lines = ["The host reviews registrations for this event. We'll email you when they decide.", details];
      } else if (what.status === "waitlisted") {
        subject = `You're on the waitlist: ${g.eventTitle}`;
        lines = [`You're number ${g.waitlistPosition || 1} on the waitlist. If a spot opens, it's yours and we'll email you.`, details];
      } else {
        subject = `Your registration for ${g.eventTitle}`;
        lines = ["The host couldn't offer you a place at this event."];
        cta = null;
      }
      break;
    case "reminder":
      subject = what.when === "1h" ? `Starting in an hour: ${g.eventTitle}` : `Tomorrow: ${g.eventTitle}`;
      lines = [details, g.link ? "The online link is on your ticket page." : "Show the QR code on your ticket page at the door."];
      break;
    case "message":
      subject = `Message from ${g.host || "the host"}: ${g.eventTitle}`;
      lines = [what.body];
      break;
    case "changed":
      subject = `${g.eventTitle} has changed`;
      lines = ["The host updated the event's details. Check the time and place before you go.", details];
      break;
    case "cancelled":
      subject = `Cancelled: ${g.eventTitle}`;
      lines = ["The host cancelled this event.", ...(what.reason ? [`Their note: ${what.reason}`] : [])];
      cta = null;
      break;
  }
  const footer = `You registered for this event with this address. Turn off reminders and messages, or cancel, from your ticket page: ${ticket}. Your name and email are deleted 180 days after the event.`;
  return {
    category: "notification",
    to,
    subject,
    html: layout(subject, lines.map(p).join("") + (cta ? button(ticket, cta) : ""), footer),
    text: `${subject}\n\n${lines.join("\n\n")}\n\n${cta ? `${cta}: ${ticket}\n\n` : ""}${footer}\n`,
  };
}

/** An operational alert for staff (PRD 10 "Alerts — email only"), queued by private.job_watchdog. */
export function opsAlertEmail(
  to: string,
  appUrl: string,
  alert: { state: "firing" | "resolved"; title: string; detail: string; since: string },
): EmailMessage {
  const subject = alert.state === "firing" ? `[Skilient alert] ${alert.title}` : `[Skilient resolved] ${alert.title}`;
  const since = new Date(alert.since);
  const when = Number.isNaN(since.getTime()) ? "" : since.toISOString().replace("T", " ").slice(0, 16) + " UTC";
  const lead = alert.state === "firing" ? `Since ${when}.` : `This has cleared (it started ${when}).`;
  const footer = "You get this because your address is in alerts.recipients (/ops/config). What each alert means: docs/alerts.md.";
  const body =
    `<p style="margin:0 0 12px 0;font-size:15px;line-height:24px;">${escapeHtml(alert.detail)}</p>` +
    `<p style="margin:0 0 16px 0;font-size:13px;line-height:20px;color:#5C5A55;">${escapeHtml(lead)}</p>`;
  return {
    category: "notification",
    to,
    subject,
    html: layout(subject, body + button(`${appUrl}/ops/metrics`, "Open /ops"), footer),
    text: `${subject}\n\n${alert.detail}\n${lead}\n\nOpen /ops: ${appUrl}/ops/metrics\n\n${footer}\n`,
  };
}

/** "Request it" confirmation (PRD 5.1, W13 Q2): one email per new request, with confirm and unsubscribe links. */
export function universityRequestEmail(to: string, d: { university: string | null; confirmUrl: string; unsubscribeUrl: string }): EmailMessage {
  const name = d.university || "your university";
  const title = `Confirm your request for ${name}`;
  const body = `You asked for ${name} to join Skilient. Confirm your email address and we'll email you once, on the day it joins.`;
  const footer = "Didn't ask for this? Ignore this email and nothing else happens.";
  return {
    category: "security",
    to,
    subject: title,
    html: layout(
      title,
      p(body) +
        button(d.confirmUrl, "Confirm my request") +
        `<p style="margin:0 0 16px 0;font-size:13px;line-height:20px;color:#5C5A55;">Don't want the launch email? <a href="${escapeHtml(d.unsubscribeUrl)}" style="color:#0E0D0B;">Unsubscribe</a>.</p>`,
      footer,
    ),
    text: `${body}\n\nConfirm: ${d.confirmUrl}\n\nUnsubscribe: ${d.unsubscribeUrl}\n\n${footer}\n`,
  };
}

/** An organisation admin invites a teammate (PRD 5.20, W13 Q2); the link works once and expires in 7 days. */
export function orgInviteEmail(to: string, d: { orgName: string; role: string; link: string }): EmailMessage {
  const title = `${d.orgName} invited you to Skilient`;
  const body = `${d.orgName} added you as ${d.role === "admin" ? "an admin" : `a ${d.role}`} on their Skilient recruiter account. Create your account with this work email address to join.`;
  return {
    category: "security",
    to,
    subject: title,
    html: layout(title, p(body) + button(d.link, "Create my account") + p("This link works once and expires in 7 days."), "If you weren't expecting this, you can ignore the email."),
    text: `${body}\n\nCreate your account: ${d.link}\n\nThis link works once and expires in 7 days.\n`,
  };
}

/** A university admin invites a colleague to the university portal (PRD 5.22, W13 Q2). */
export function uniAdminInviteEmail(to: string, d: { university: string; role: string; link: string }): EmailMessage {
  const title = `${d.university} invited you to its Skilient portal`;
  const body = `You've been added as ${d.role} on ${d.university}'s university portal on Skilient. Sign in, or create your account with this official email address, then turn on two-factor sign-in to join.`;
  return {
    category: "security",
    to,
    subject: title,
    html: layout(title, p(body) + button(d.link, "Open the invite") + p("This link works once and expires in 7 days."), "If you weren't expecting this, you can ignore the email."),
    text: `${body}\n\nOpen the invite: ${d.link}\n\nThis link works once and expires in 7 days.\n`,
  };
}

/** A university invites a company to its job fair (PRD 5.22, W13 Q2). */
export function fairInviteEmail(to: string, d: { university: string; fair: string; link: string }): EmailMessage {
  const title = `${d.university} invites you to ${d.fair}`;
  const body = `${d.university} invites your company to its job fair "${d.fair}" on Skilient. Fair access is free. Sign in or create a recruiter account with this work email, then accept the invite to open your booth.`;
  return {
    category: "notification",
    to,
    subject: title,
    html: layout(title, p(body) + button(d.link, "Open the invite"), "If you weren't expecting this, you can ignore the email."),
    text: `${body}\n\nOpen the invite: ${d.link}\n`,
  };
}

export type TransactionalTemplate = "university_request" | "org_invite" | "uni_admin_invite" | "fair_invite";

/** Builds one of the four transactional emails web queues through notify (W13 Q2); null on malformed payload. */
export function transactionalEmail(template: string, to: string, params: Record<string, string | null | undefined>): EmailMessage | null {
  switch (template) {
    case "university_request": {
      if (!params["confirm_url"] || !params["unsubscribe_url"]) return null;
      return universityRequestEmail(to, {
        university: params["university"] || null,
        confirmUrl: params["confirm_url"],
        unsubscribeUrl: params["unsubscribe_url"],
      });
    }
    case "org_invite": {
      if (!params["org_name"] || !params["role"] || !params["link"]) return null;
      return orgInviteEmail(to, { orgName: params["org_name"], role: params["role"], link: params["link"] });
    }
    case "uni_admin_invite": {
      if (!params["university"] || !params["role"] || !params["link"]) return null;
      return uniAdminInviteEmail(to, { university: params["university"], role: params["role"], link: params["link"] });
    }
    case "fair_invite": {
      if (!params["university"] || !params["fair"] || !params["link"]) return null;
      return fairInviteEmail(to, { university: params["university"], fair: params["fair"], link: params["link"] });
    }
    default:
      return null;
  }
}
