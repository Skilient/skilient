import { BellSimple } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { NotificationRow } from "@/components/notifications/notification-row";
import { SyncNavBadge } from "@/components/shell/nav-badges";
import { ConfirmAction } from "@/components/ventures/confirm-action";
import { Button, EmptyState } from "@/components/ui";
import { markAllNotificationsRead } from "@/lib/actions/notifications";
import { cn } from "@/lib/cn";
import { getNotifications, getUnreadNotificationCount, PAGE_SIZE, type NotificationItem } from "@/lib/data/notifications";
import {
  countNotificationsByGroup,
  filterNotificationsByGroup,
  isNotificationGroup,
  NOTIFICATION_GROUPS,
  type NotificationGroup,
} from "@/lib/notifications/categories";

export const metadata: Metadata = { title: "Notifications" };

function notificationsHref(group: NotificationGroup, before: string | null): Route {
  const params = new URLSearchParams();
  if (group !== "all") params.set("group", group);
  if (before) params.set("before", before);
  const qs = params.toString();
  return (qs ? `/notifications?${qs}` : "/notifications") as Route;
}

/** /notifications (screen spec 3.3): the latest 50, filterable by type group and grouped Today / Earlier; older pages by cursor. */
export default async function NotificationsPage({ searchParams }: PageProps<"/notifications">) {
  const sp = await searchParams;
  const before = typeof sp.before === "string" && !Number.isNaN(Date.parse(sp.before)) ? sp.before : null;
  const group: NotificationGroup = isNotificationGroup(sp.group) ? sp.group : "all";
  const [items, unreadTotal] = await Promise.all([getNotifications(before), getUnreadNotificationCount()]);
  const groupCounts = countNotificationsByGroup(items);
  const visible = filterNotificationsByGroup(items, group);
  const today = visible.filter((n) => n.today);
  const earlier = visible.filter((n) => !n.today);
  const unreadOnPage = items.filter((n) => !n.read).length;
  const unreadOffPage = Math.max(0, unreadTotal - unreadOnPage);
  const older = items.length === PAGE_SIZE ? items[items.length - 1].createdAt : null;

  return (
    <main className="mx-auto flex max-w-[680px] flex-col gap-6 px-[var(--page-gutter)] py-8">
      <SyncNavBadge badge="notifications" count={unreadTotal} />
      <div className="flex flex-wrap items-end justify-between gap-3">
        <div>
          <h1 className="font-display text-h1">Notifications</h1>
          <p className="mt-1 text-body text-text-secondary">
            <span data-testid="notifications-unread-summary">
              {unreadTotal === 0
                ? "All caught up."
                : unreadOffPage > 0
                  ? `${unreadTotal} unread (${unreadOnPage} on this page, ${unreadOffPage} older).`
                  : `${unreadTotal} unread.`}
            </span>{" "}
            <Link href="/settings/notifications" className="underline underline-offset-4 hover:text-text-primary">
              Email settings
            </Link>
          </p>
        </div>
        {unreadTotal > 0 ? <ConfirmAction action={markAllNotificationsRead} label="Mark all read" variant="secondary" /> : null}
      </div>

      <nav aria-label="Notification categories" className="border-b border-border-default" data-testid="notifications-tabs">
        <ul className="-mb-px flex gap-1 overflow-x-auto">
          {NOTIFICATION_GROUPS.map((tab) => {
            const active = group === tab.key;
            const count = groupCounts[tab.key];
            return (
              <li key={tab.key}>
                <Link
                  href={notificationsHref(tab.key, before)}
                  aria-current={active ? "page" : undefined}
                  className={cn(
                    "inline-flex h-[44px] items-center gap-2 border-b-2 px-3 text-body font-semibold whitespace-nowrap",
                    active ? "border-primary text-text-primary" : "border-transparent text-text-secondary hover:text-text-primary",
                  )}
                >
                  {tab.label}
                  {count > 0 ? (
                    <span className="rounded-full bg-bg-subtle px-2 text-caption text-text-primary">{count}</span>
                  ) : null}
                </Link>
              </li>
            );
          })}
        </ul>
      </nav>

      {items.length === 0 ? (
        <EmptyState
          object={before ? undefined : "envelope"}
          icon={<BellSimple aria-hidden className="size-8" />}
          title={before ? "Nothing older" : "You're all caught up"}
          description={
            before
              ? "That's everything from the last few months."
              : "Friend requests, comments, societies, events and Record updates show up here."
          }
        />
      ) : visible.length === 0 ? (
        <EmptyState
          icon={<BellSimple aria-hidden className="size-8" />}
          title="Nothing in this category"
          description="No notifications on this page match this filter."
          action={
            <Button asChild variant="secondary" size="sm">
              <Link href={notificationsHref("all", before)}>Show all</Link>
            </Button>
          }
        />
      ) : null}

      <Group title="Today" items={today} />
      <Group title="Earlier" items={earlier} />

      {older ? (
        <Button asChild variant="ghost" className="self-center">
          <Link href={notificationsHref(group, older)}>Show older</Link>
        </Button>
      ) : null}
    </main>
  );
}

function Group({ title, items }: { title: string; items: NotificationItem[] }) {
  if (!items.length) return null;
  const id = `group-${title.toLowerCase()}`;
  return (
    <section aria-labelledby={id} className="flex flex-col gap-2">
      <h2 id={id} className="text-h4">
        {title}
      </h2>
      <ul className="neu-tile neu-list divide-y divide-border-muted overflow-hidden">
        {items.map((n) => (
          <NotificationRow
            key={n.id}
            id={n.id}
            text={n.text}
            href={n.href}
            actorName={n.actorName}
            actorAvatarUrl={n.actorAvatarUrl}
            read={n.read}
            createdAt={n.createdAt}
            timeLabel={n.timeLabel}
          />
        ))}
      </ul>
    </section>
  );
}
