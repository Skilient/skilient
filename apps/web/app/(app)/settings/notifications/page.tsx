import type { Metadata } from "next";
import { NotificationPrefsList } from "@/components/notifications/notification-prefs";
import { PushSettings } from "@/components/notifications/push-settings";
import { getNotificationSettings, getPushSettings } from "@/lib/data/notifications";
import { getPortals } from "@/lib/data/portals";
import { filterNotificationCategories } from "@/lib/notifications/categories";

export const metadata: Metadata = { title: "Notification settings" };

/** /settings/notifications (screen spec 3.10): per category, instant email / daily digest / off; phone push per category (PRD 5.34). */
export default async function NotificationSettingsPage() {
  const [settings, push, portals] = await Promise.all([getNotificationSettings(), getPushSettings(), getPortals()]);
  const visibleSettings = filterNotificationCategories(settings, portals);
  const visiblePushCategories = filterNotificationCategories(push.categories, portals);
  return (
    <main className="mx-auto flex w-full max-w-2xl min-w-0 flex-col gap-6 px-[var(--page-gutter)] py-8">
      <div>
        <h1 className="font-display text-h1">Notifications</h1>
        <p className="mt-1 text-body text-text-secondary">
          Everything always shows under the bell. Pick what also goes to your inbox: straight away, a daily email when
          you&apos;re away, or off. Instant email is kept for items that need an answer.
        </p>
      </div>
      <NotificationPrefsList settings={visibleSettings} />
      <PushSettings devices={push.devices} categories={visiblePushCategories} />
    </main>
  );
}
