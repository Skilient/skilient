import {
  Bell,
  CaretRight,
  Certificate,
  ChatCircleDots,
  ChatsCircle,
  CloudSun,
  CreditCard,
  EyeSlash,
  FileText,
  GithubLogo,
  Lock,
  Scales,
  ShieldCheck,
  Trash,
  UserCircle,
} from "@phosphor-icons/react/dist/ssr";
import type { Icon } from "@phosphor-icons/react";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { ReplayTourButton } from "@/components/learn/replay-tour-button";
import { ShowChecklistButton } from "@/components/learn/show-checklist-button";
import { InstallAppCard } from "@/components/pwa/install-app-card";
import { getCurrentUser } from "@/lib/auth/current-user";

export const metadata: Metadata = { title: "Settings" };

type SettingsGroupKey = "account" | "privacy" | "notifications" | "help";

interface SettingsItem {
  href: string;
  title: string;
  description: string;
  icon: Icon;
  group: SettingsGroupKey;
  studentOnly?: boolean;
  recruiter?: boolean;
}

const ITEMS: SettingsItem[] = [
  // Account
  { href: "/settings/profile", title: "Profile", description: "Name, photo, bio, department and who can see your profile.", icon: UserCircle, group: "account" },
  { href: "/settings/github", title: "GitHub", description: "Connect GitHub, choose repositories, resync or disconnect.", icon: GithubLogo, group: "account" },
  { href: "/me/cv", title: "Verified CV", description: "Your signed CV: sections, share links, versions and PDF export.", icon: FileText, group: "account" },
  { href: "/me/credentials", title: "Credentials", description: "Certificates you've added and their review status.", icon: Certificate, group: "account" },
  { href: "/settings/billing", title: "Billing", description: "Student Pro, your free trial, payments and receipts.", icon: CreditCard, group: "account", studentOnly: true },
  { href: "/settings/security", title: "Security", description: "Two-factor, signed-in devices and recent account activity.", icon: ShieldCheck, group: "account", recruiter: true },
  { href: "/settings/account/delete", title: "Delete account", description: "Permanently delete your account after a 14-day cooling-off.", icon: Trash, group: "account" },
  // Privacy
  { href: "/settings/privacy", title: "Privacy centre", description: "Who sees your profile, CV and record, leaderboards and blocked people.", icon: EyeSlash, group: "privacy" },
  { href: "/settings/chat", title: "Chat", description: "Read receipts in direct messages.", icon: ChatsCircle, group: "privacy" },
  { href: "/appeals", title: "Appeals", description: "Check account standing, restrictions or submit an appeal.", icon: Scales, group: "privacy" },
  { href: "/privacy", title: "Privacy notice", description: "What we collect, how we use and share it, and how to delete it.", icon: Lock, group: "privacy", recruiter: true },
  // Notifications
  { href: "/settings/notifications", title: "Notifications", description: "Which notifications also reach your email, and how often.", icon: Bell, group: "notifications", recruiter: true },
  // Help
  { href: "/terms", title: "User agreement", description: "The terms you accepted when you signed up.", icon: Scales, group: "help", recruiter: true },
  { href: "/feedback?from=/settings", title: "Feedback", description: "Tell us what is confusing or broken.", icon: ChatCircleDots, group: "help", recruiter: true },
];

const GROUPS: { key: SettingsGroupKey; title: string }[] = [
  { key: "account", title: "Account" },
  { key: "privacy", title: "Privacy" },
  { key: "notifications", title: "Notifications" },
  { key: "help", title: "Help" },
];

export default async function SettingsPage() {
  const user = await getCurrentUser();
  const recruiter = user?.role === "recruiter";
  const isStudent = user?.role === "student";

  const visibleItems = ITEMS.filter((item) => {
    if (recruiter) return Boolean(item.recruiter);
    if (item.studentOnly) return isStudent;
    return true;
  });

  return (
    <main className="mx-auto flex w-full max-w-2xl min-w-0 flex-col gap-8 px-[var(--page-gutter)] py-8">
      <h1 className="font-display text-h1">Settings</h1>
      {GROUPS.map((group) => {
        const items = visibleItems.filter((item) => item.group === group.key);
        const showHelpExtras = group.key === "help";
        if (items.length === 0 && !showHelpExtras) return null;
        return (
          <section key={group.key} aria-labelledby={`settings-${group.key}`} className="flex flex-col gap-3">
            <h2 id={`settings-${group.key}`} className="text-h3">
              {group.title}
            </h2>
            <ul className="divide-y divide-border-muted overflow-hidden rounded-lg border border-border-default bg-bg-surface">
              {items.map(({ href, title, description, icon: Icon }) => (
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
              {showHelpExtras ? (
                <>
                  {recruiter ? null : (
                    <li>
                      <ReplayTourButton />
                    </li>
                  )}
                  {isStudent ? (
                    <li>
                      <ShowChecklistButton />
                    </li>
                  ) : null}
                  {isStudent ? (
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
                  <li>
                    <InstallAppCard />
                  </li>
                </>
              ) : null}
            </ul>
          </section>
        );
      })}
    </main>
  );
}
