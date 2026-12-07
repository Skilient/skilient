import type { Metadata } from "next";
import { ChangePasswordForm } from "./change-password-form";
import Link from "next/link";
import { FormAlert } from "@/components/auth/form-alert";
import { Badge } from "@/components/ui";
import { describeDevice } from "@/lib/security/request-meta";
import { identity } from "@/lib/services/identity";
import { SignOutEverywhere, SignOutOtherDevices } from "./sign-out-everywhere";
import { TwoFactorPanel } from "./two-factor-panel";

export const metadata: Metadata = { title: "Security" };

const EVENT_LABELS: Record<string, string> = {
  signup: "Account created",
  sign_in: "Signed in",
  sign_in_failed: "Failed sign-in attempt",
  account_locked: "Sign-in locked for 15 minutes",
  sign_in_alert: "Many wrong passwords: we emailed you",
  mfa_backup_codes_created: "New two-factor backup codes made",
  mfa_backup_code_used: "Signed in with a backup code (two-factor turned off)",
  new_device: "Signed in from a new device",
  not_me: "Signed out everywhere (\"This wasn't me\")",
  password_changed: "Password changed",
  mfa_enrolled: "Two-factor turned on",
  mfa_unenrolled: "Two-factor turned off",
  signed_out_everywhere: "Signed out of all devices",
  github_connected: "GitHub connected",
  github_disconnected: "GitHub disconnected",
};

const when = new Intl.DateTimeFormat("en-GB", { dateStyle: "medium", timeStyle: "short", timeZone: "Asia/Karachi" });

export default async function SecurityPage({ searchParams }: PageProps<"/settings/security">) {
  const params = await searchParams;
  const id = await identity();
  const [factors, backup, activity, activeSessions] = await Promise.all([
    id.listAuthenticators({}).catch(() => null),
    id.backupCodesRemaining({}).catch(() => null),
    id.listSecurityEvents({}).catch(() => null),
    id.listSessions({}).catch(() => null),
  ]);
  // Named in the order they were added, as Supabase's friendly names were ("Authenticator app 2").
  const authenticators = (factors?.authenticators ?? []).map((f, i) => ({ id: f.factorId, name: i === 0 ? "Authenticator app" : `Authenticator app ${i + 1}`, addedAt: f.createdAt }));
  const backupCodesLeft = backup?.remaining ?? 0;
  const eventsError = activity === null;
  const events = (activity?.events ?? []).slice(0, 10).map((e, i) => ({ id: `${e.at}-${i}`, kind: e.kind, user_agent: e.userAgent, created_at: e.at }));
  const sessions = [...(activeSessions?.sessions ?? [])].sort((a, b) => Number(b.current) - Number(a.current));
  const otherSessionCount = sessions.filter((s) => !s.current).length;

  const twoFactorPrimary = Boolean(params.required) && authenticators.length === 0;

  return (
    <main className="mx-auto flex w-full max-w-2xl min-w-0 flex-col gap-8 px-[var(--page-gutter)] py-8">
      <div>
        <Link href="/settings" className="text-body-sm text-text-secondary underline underline-offset-4">
          Settings
        </Link>
        <h1 className="mt-1 font-display text-h1">Security</h1>
      </div>

      {params.required ? (
        <FormAlert>This area needs two-factor. Turn it on below, then open it again.</FormAlert>
      ) : null}
      {params.backup === "used" ? (
        <FormAlert>
          You signed in with a backup code, so two-factor is now off and your other backup codes no longer work. Set it
          up again below.
        </FormAlert>
      ) : null}

      <section aria-labelledby="password" className="rounded-lg border border-border-default bg-bg-surface p-5 sm:p-6">
        <h2 id="password" className="text-h3">
          Password
        </h2>
        <p className="mt-1 text-body text-text-secondary">
          At least 10 characters, and not one that has appeared in a data breach. Changing it signs out every other device.
        </p>
        <div className="mt-5">
          <ChangePasswordForm submitVariant={twoFactorPrimary ? "secondary" : "primary"} />
        </div>
      </section>

      <section aria-labelledby="two-factor" className="rounded-lg border border-border-default bg-bg-surface p-5 sm:p-6">
        <h2 id="two-factor" className="text-h3">
          Two-factor sign-in
        </h2>
        <p className="mt-1 text-body text-text-secondary">
          After your password, Skilient asks for a code from an authenticator app (Google Authenticator, Microsoft
          Authenticator, 1Password and similar). You can add more than one app, and keep backup codes for when you
          can&apos;t reach any of them. Optional for students.
        </p>
        <div className="mt-5">
          <TwoFactorPanel authenticators={authenticators} backupCodesLeft={backupCodesLeft} setupVariant={twoFactorPrimary ? "primary" : "secondary"} />
        </div>
      </section>

      <section aria-labelledby="devices" className="rounded-lg border border-border-default bg-bg-surface p-5 sm:p-6">
        <h2 id="devices" className="text-h3">
          Signed-in devices
        </h2>
        <p className="mt-1 text-body text-text-secondary">
          We email you whenever a new device signs in. If you don&apos;t recognise one, sign out other devices and change your
          password.
        </p>
        {sessions.length > 0 ? (
          <ul className="mt-4 divide-y divide-border-muted" data-testid="active-sessions">
            {sessions.map((s) => (
              <li key={s.sessionId} className="flex flex-wrap items-center justify-between gap-x-4 gap-y-1 py-3">
                <div className="flex flex-wrap items-center gap-2">
                  <span className="text-body font-semibold">{describeDevice(s.userAgent)}</span>
                  {s.current ? <Badge tone="verified">This device</Badge> : null}
                </div>
                <time dateTime={s.lastSeenAt} className="text-body-sm text-text-muted">
                  Last active {when.format(new Date(s.lastSeenAt))}
                </time>
              </li>
            ))}
          </ul>
        ) : null}
        <div className="mt-5 flex flex-wrap items-start gap-3">
          <SignOutOtherDevices otherCount={otherSessionCount} />
          <SignOutEverywhere />
        </div>
      </section>

      <section aria-labelledby="activity" className="rounded-lg border border-border-default bg-bg-surface p-5 sm:p-6">
        <h2 id="activity" className="text-h3">
          Recent activity
        </h2>
        {eventsError ? (
          <FormAlert className="mt-4">We couldn&apos;t load your activity. Refresh to try again.</FormAlert>
        ) : !events?.length ? (
          <p className="mt-3 text-body text-text-secondary">No account activity yet.</p>
        ) : (
          <ul className="mt-4 divide-y divide-border-muted">
            {events.map((e) => (
              <li key={e.id} className="flex flex-wrap items-baseline justify-between gap-x-4 gap-y-1 py-3">
                <span className="text-body">
                  {EVENT_LABELS[e.kind] ?? e.kind}
                  {e.user_agent ? <span className="text-text-secondary"> · {describeDevice(e.user_agent)}</span> : null}
                </span>
                <time dateTime={e.created_at} className="text-body-sm text-text-muted">
                  {when.format(new Date(e.created_at))}
                </time>
              </li>
            ))}
          </ul>
        )}
      </section>
    </main>
  );
}
