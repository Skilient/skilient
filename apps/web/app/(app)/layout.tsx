import type { Metadata } from "next";
import { after } from "next/server";
import { AnalyticsIdentity } from "@/components/analytics/analytics-identity";
import { CurrentUserProvider } from "@/components/providers/current-user-provider";
import { UpgradeSheetHost } from "@/components/billing/upgrade-sheet";
import { ServiceWorkerRegistrar } from "@/components/pwa/service-worker";
import { AppShell } from "@/components/shell/app-shell";
import { RestrictionBanner } from "@/components/shell/restriction-banner";
import { getCurrentUser } from "@/lib/auth/current-user";
import { getNextBestAction, getTourState } from "@/lib/data/portal";
import { eventTime } from "@/lib/format/time";
import { notify } from "@/lib/services/notify";
import { viewerClaims } from "@/lib/services/server";

// PRD 10: signed-in pages are never indexed.
const NO_TOUR = { started: false, step: 0, completed: false, skipped: false };

export const metadata: Metadata = { robots: { index: false, follow: false } };

/**
 * Signed-in area. proxy.ts has already gated the request; this seeds identity from the
 * server (getUser()) for useCurrentUser(). Keyed by user id so another account never
 * inherits client state. AppShell is the five-area student shell (phase 6). A suspended account
 * sees a banner on every page (phase 11). `modal` is the photo viewer opened over the current page (scope 7).
 */
export default async function AppLayout({ children, modal }: LayoutProps<"/">) {
  const user = await getCurrentUser();
  if (user) {
    // Last-active time (at most one write an hour) decides who gets the daily digest.
    // notify keeps the time (one write an hour); the client is bound now, before the response ends.
    const n = await notify();
    after(async () => {
      await n.touchActivity({}).catch(() => undefined);
    });
  }
  // A suspension or ban travels in the access token (`rst`, identity): no call per page (W13).
  const rst = user ? (await viewerClaims())?.rst : null;
  const restriction = rst ? { id: "", kind: rst.kind, untilLabel: rst.until ? eventTime(rst.until) : null } : null;
  const isOnboardedStudent = Boolean(user && user.role === "student" && user.onboardingComplete);
  const tour = isOnboardedStudent ? await getTourState("student") : NO_TOUR;
  // UX-120: only fetch nextBestAction when the student tour may still run (uncompleted/unskipped or replayed).
  const nextAction = isOnboardedStudent && !tour.completed && !tour.skipped ? await getNextBestAction() : null;
  return (
    <CurrentUserProvider key={user?.id ?? "signed-out"} initialUser={user}>
      <AppShell tour={tour} nextAction={nextAction}>
        {restriction ? <RestrictionBanner restriction={restriction} /> : null}
        {children}
      </AppShell>
      {modal}
      <UpgradeSheetHost />
      <AnalyticsIdentity />
      <ServiceWorkerRegistrar />
    </CurrentUserProvider>
  );
}
