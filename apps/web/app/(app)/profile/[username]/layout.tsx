import { LockSimple } from "@phosphor-icons/react/dist/ssr";
import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { ProfileFriendActions } from "@/components/friends/profile-friend-actions";
import { ReportButton } from "@/components/reports/report-button";
import { ProfileHeader } from "@/components/profile/profile-header";
import { ProfileTabs } from "@/components/profile/profile-tabs";
import { ProfileViewAs } from "@/components/profile/profile-view-as";
import { EmptyState } from "@/components/ui";
import { getFriendshipState } from "@/lib/data/friends";
import { getProfile } from "@/lib/data/profiles";
import { getTiers } from "@/lib/data/tiers";
import { getGithubLogin } from "@/lib/data/skills";
import { restrictedProfileNote } from "@/lib/profile/visibility-copy";

export async function generateMetadata({ params }: LayoutProps<"/profile/[username]">): Promise<Metadata> {
  const { username } = await params;
  const lookup = await getProfile(username);
  const name = lookup.kind === "full" ? lookup.profile.fullName : lookup.kind === "card" ? lookup.card.fullName : "Profile";
  return { title: name, robots: { index: false, follow: false } };
}

/**
 * Signed-in only (proxy.ts). What you see is decided by RLS alone (PRD 5.4): the full
 * profile, or the restricted card (name, department, batch) when its visibility excludes you.
 */
export default async function ProfileLayout({ params, children }: LayoutProps<"/profile/[username]">) {
  const { username } = await params;
  const lookup = await getProfile(username);

  if (lookup.kind === "not-found") notFound();
  if (lookup.kind === "rate-limited") {
    return (
      <main className="mx-auto w-full max-w-[680px] min-w-0 px-[var(--page-gutter)] py-10">
        <EmptyState
          title="That's a lot of profiles for one day"
          description="To protect students from scraping, you can open 300 profiles a day. Try again tomorrow."
        />
      </main>
    );
  }
  if (lookup.kind === "card") {
    const { card } = lookup;
    const [relation, tiers] = await Promise.all([getFriendshipState(card.username), getTiers([card.userId])]);
    return (
      <main className="mx-auto flex w-full max-w-[680px] min-w-0 flex-col gap-6 px-[var(--page-gutter)] py-8">
        <ProfileHeader
          fullName={card.fullName}
          username={card.username}
          department={card.department}
          graduationYear={card.graduationYear}
          tier={tiers.get(card.userId) ?? null}
          actions={relationActions(card.userId, card.username, card.fullName, relation)}
          note={
            <p className="flex items-start gap-2 rounded-md border border-border-default bg-bg-surface px-3 py-2.5 text-body-sm text-text-secondary" data-testid="restricted-card">
              <LockSimple aria-hidden weight="bold" className="mt-0.5 size-4 shrink-0" />
              {restrictedProfileNote(card.fullName, card.visibility)}
            </p>
          }
        />
      </main>
    );
  }

  const { profile } = lookup;
  const [githubLogin, relation, tiers] = await Promise.all([
    getGithubLogin(profile.userId),
    profile.isOwner ? null : getFriendshipState(profile.username),
    getTiers([profile.userId]),
  ]);
  const tier = tiers.get(profile.userId) ?? null;
  if (profile.isOwner) {
    const ownerHeader = (
      <ProfileHeader
        fullName={profile.fullName}
        username={profile.username}
        universityName={profile.universityName}
        department={profile.department}
        graduationYear={profile.graduationYear}
        avatarUrl={profile.avatarUrl}
        coverUrl={profile.coverUrl}
        isOwner
        githubLogin={githubLogin}
        tier={tier}
      />
    );
    const visitorHeader = (
      <ProfileHeader
        fullName={profile.fullName}
        username={profile.username}
        universityName={profile.universityName}
        department={profile.department}
        graduationYear={profile.graduationYear}
        avatarUrl={profile.avatarUrl}
        coverUrl={profile.coverUrl}
        isOwner={false}
        githubLogin={githubLogin}
        tier={tier}
      />
    );
    const restrictedHeader = (
      <ProfileHeader
        fullName={profile.fullName}
        username={profile.username}
        department={profile.department}
        graduationYear={profile.graduationYear}
        tier={tier}
        note={
          <p className="flex items-start gap-2 rounded-md border border-border-default bg-bg-surface px-3 py-2.5 text-body-sm text-text-secondary" data-testid="restricted-card">
            <LockSimple aria-hidden weight="bold" className="mt-0.5 size-4 shrink-0" />
            {restrictedProfileNote(profile.fullName, profile.visibility)}
          </p>
        }
      />
    );
    return (
      <main className="mx-auto flex w-full max-w-[680px] min-w-0 flex-col gap-6 px-[var(--page-gutter)] py-8">
        <ProfileViewAs
          visibility={profile.visibility}
          ownerHeader={ownerHeader}
          visitorHeader={visitorHeader}
          restrictedHeader={restrictedHeader}
          tabs={<ProfileTabs username={profile.username} />}
        >
          {children}
        </ProfileViewAs>
      </main>
    );
  }

  return (
    <main className="mx-auto flex w-full max-w-[680px] min-w-0 flex-col gap-6 px-[var(--page-gutter)] py-8">
      <ProfileHeader
        fullName={profile.fullName}
        username={profile.username}
        universityName={profile.universityName}
        department={profile.department}
        graduationYear={profile.graduationYear}
        avatarUrl={profile.avatarUrl}
        coverUrl={profile.coverUrl}
        isOwner={false}
        githubLogin={githubLogin}
        tier={tier}
        actions={relationActions(profile.userId, profile.username, profile.fullName, relation)}
      />
      <ProfileTabs username={profile.username} />
      <div className="min-w-0">{children}</div>
    </main>
  );
}

function relationActions(
  userId: string,
  username: string,
  fullName: string,
  relation: Awaited<ReturnType<typeof getFriendshipState>>,
) {
  if (!relation || relation.state === "self") return null;
  return (
    <div className="flex flex-wrap items-center gap-2">
      <ProfileFriendActions username={username} fullName={fullName} state={relation.state} requestId={relation.requestId} />
      <ReportButton targetType="profile" targetId={userId} />
    </div>
  );
}
