import { Bell, CaretRight, Certificate, CloudSun, ChatsCircle, CreditCard, EyeSlash, FileText, GithubLogo, Lock, Scales, ShieldCheck, Trash, UserCircle } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { ReplayTourButton } from "@/components/learn/replay-tour-button";
import { ShowChecklistButton } from "@/components/learn/show-checklist-button";
import { getCurrentUser } from "@/lib/auth/current-user";

export const metadata: Metadata = { title: "Settings" };

const sections = [
  { href: "/settings/profile", title: "Profile", description: "Name, photo, bio, department and who can see your profile.", icon: UserCircle },
  { href: "/settings/github", title: "GitHub", description: "Connect GitHub, choose repositories, resync or disconnect.", icon: GithubLogo },
  { href: "/me/cv", title: "Verified CV", description: "Your signed CV: sections, share links, versions and PDF export.", icon: FileText },
  { href: "/me/credentials", title: "Credentials", description: "Certificates you've added and their review status.", icon: Certificate },
  { href: "/settings/notifications", title: "Notifications", description: "Which notifications also reach your email, and how often.", icon: Bell },
  { href: "/settings/chat", title: "Chat", description: "Read receipts in direct messages.", icon: ChatsCircle },
  { href: "/settings/privacy", title: "Privacy centre", description: "Who sees your profile, CV and record, leaderboards and blocked people.", icon: EyeSlash },
  { href: "/settings/billing", title: "Billing", description: "Student Pro, your free trial, payments and receipts.", icon: CreditCard },
  { href: "/settings/security", title: "Security", description: "Two-factor, signed-in devices and recent account activity.", icon: ShieldCheck },
  { href: "/appeals", title: "Appeals", description: "Check account standing, restrictions or submit an appeal.", icon: Scales },
  { href: "/terms", title: "User agreement", description: "The terms you accepted when you signed up.", icon: Scales },
  { href: "/privacy", title: "Privacy notice", description: "What we collect, how we use and share it, and how to delete it.", icon: Lock },
  { href: "/settings/account/delete", title: "Delete account", description: "Permanently delete your account after a 14-day cooling-off.", icon: Trash },
] as const;

// Recruiter accounts have no profile, GitHub or CV: they manage their sign-in, which notices email them and the
// legal texts (the organisation's own settings live under /org).
const recruiterSections = sections.filter((s) => ["/settings/notifications", "/settings/security", "/terms", "/privacy"].includes(s.href));

export default async function SettingsPage() {
  const user = await getCurrentUser();
  const recruiter = user?.role === "recruiter";
  // Student Pro is for students; organisations and universities pay at /org/billing and /uni/billing.
  const shown = recruiter ? recruiterSections : sections.filter((s) => s.href !== "/settings/billing" || user?.role === "student");
  return (
    <main className="mx-auto flex max-w-2xl flex-col gap-6 px-[var(--page-gutter)] py-8">
      <h1 className="font-display text-h1">Settings</h1>
      <ul className="divide-y divide-border-muted overflow-hidden rounded-lg border border-border-default bg-bg-surface">
        {shown.map(({ href, title, description, icon: Icon }) => (
          <li key={href}>
            <Link href={href as Route} className="flex items-center gap-4 px-5 py-4 hover:bg-bg-subtle">
              <Icon aria-hidden weight="bold" className="size-6 shrink-0 text-text-muted" />
              <span className="min-w-0 flex-1">
                <span className="block text-h4">{title}</span>
                <span className="block text-body-sm text-text-secondary">{description}</span>
              </span>
              <CaretRight aria-hidden weight="bold" className="size-4 shrink-0 text-text-muted" />
            </Link>
          </li>
        ))}
        {recruiter ? null : (
          <li>
            <ReplayTourButton />
          </li>
        )}
        {user?.role === "student" ? (
          <li>
            <ShowChecklistButton />
          </li>
        ) : null}
        {user?.role === "student" ? (
          <li>
            <Link href={"/onboarding/done?replay=1" as Route} className="flex items-center gap-4 px-5 py-4 hover:bg-bg-subtle" data-testid="replay-welcome">
              <CloudSun aria-hidden weight="bold" className="size-6 shrink-0 text-text-muted" />
              <span className="min-w-0 flex-1">
                <span className="block text-h4">Replay welcome</span>
                <span className="block text-body-sm text-text-secondary">See the welcome screen again, then take the tour from there.</span>
              </span>
              <CaretRight aria-hidden weight="bold" className="size-4 shrink-0 text-text-muted" />
            </Link>
          </li>
        ) : null}
      </ul>
    </main>
  );
}
