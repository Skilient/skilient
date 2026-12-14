import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { UnsavedChangesProvider } from "@/components/ui";
import { getCurrentUser } from "@/lib/auth/current-user";
import type { LookingFor, Visibility } from "@/lib/profile/options";
import { publicImageUrl } from "@/lib/storage";
import { people } from "@/lib/services/people";
import { ProfileSettingsForm } from "./profile-settings-form";
import { getPortals } from "@/lib/data/portals";

export const metadata: Metadata = { title: "Edit profile" };

export default async function ProfileSettingsPage() {
  const user = await getCurrentUser();
  if (!user) notFound();
  const client = await people();
  const [mine, options] = await Promise.all([client.getMyProfile({}).catch(() => null), client.departmentOptions({}).catch(() => null)]);
  const error = mine === null;
  const p = mine
    ? {
        full_name: mine.fullName,
        username: mine.username || null,
        bio: mine.bio || null,
        department: mine.department || null,
        programme: mine.programme || null,
        graduation_year: mine.graduationYear || null,
        campus: mine.campus || null,
        visibility: mine.visibility as "friends" | "university" | "global",
        recruiter_visible: mine.recruiterVisible,
        looking_for: mine.lookingFor,
        avatar_path: mine.avatarPath || null,
        cover_path: mine.coverPath || null,
      }
    : null;

  // The university's own department list when it has one (PRD 5.23).
  const departments = options?.ownList ? options.departments.map((d) => d.name) : [];
  return (
    <main className="mx-auto flex max-w-2xl flex-col gap-6 px-[var(--page-gutter)] py-8">
      <div>
        <Link href="/settings" className="text-body-sm text-text-secondary underline underline-offset-4">
          Settings
        </Link>
        <h1 className="mt-1 font-display text-h1">Edit profile</h1>
      </div>
      {error || !p ? (
        <p role="alert" className="text-body text-text-error">
          We couldn&apos;t load your profile. Refresh to try again.
        </p>
      ) : (
        <UnsavedChangesProvider showBanner={false}>
          <ProfileSettingsForm
            departments={departments}
            universityName={user.universityName}
            avatarUrl={publicImageUrl("avatars", p.avatar_path)}
            coverUrl={publicImageUrl("covers", p.cover_path)}
            values={{
              fullName: p.full_name,
              username: p.username,
              bio: p.bio,
              department: p.department,
              programme: p.programme,
              graduationYear: p.graduation_year,
              campus: p.campus,
              visibility: p.visibility as Visibility,
              recruiterVisible: p.recruiter_visible,
              recruiterPortal: (await getPortals()).recruiter,
              lookingFor: p.looking_for as LookingFor[],
            }}
          />
        </UnsavedChangesProvider>
      )}
    </main>
  );
}
