import "server-only";

import { EmailChannel as ProtoChannel } from "@skilient/contracts/notify/v1/notify_pb";
import { describeNotification } from "@/lib/notifications/describe";
import { notify } from "@/lib/services/notify";
import { publicImageUrl } from "@/lib/storage";

/**
 * Notifications for /notifications and settings (PRD 5.11), from notify (W13). Notify returns only the
 * caller's own rows; the wording is `lib/notifications/describe.ts`.
 */

export interface NotificationItem {
  id: string;
  type: string;
  category: string;
  text: string;
  href: string;
  actorName: string | null;
  actorAvatarUrl: string | null;
  read: boolean;
  createdAt: string;
  /** "14:30" today, "12 Sep" before; formatted on the server. */
  timeLabel: string;
  today: boolean;
}

const timeFormat = new Intl.DateTimeFormat("en-GB", { hour: "2-digit", minute: "2-digit", timeZone: "Asia/Karachi" });
const dateFormat = new Intl.DateTimeFormat("en-GB", { day: "numeric", month: "short", timeZone: "Asia/Karachi" });
const dayKey = new Intl.DateTimeFormat("en-CA", { timeZone: "Asia/Karachi" });

export const PAGE_SIZE = 50;

function parseData(json: string): Record<string, unknown> {
  try {
    const v = JSON.parse(json || "{}") as unknown;
    return v && typeof v === "object" ? (v as Record<string, unknown>) : {};
  } catch {
    return {};
  }
}

export async function getUnreadNotificationCount(): Promise<number> {
  const r = await (await notify()).unreadCount({});
  return r.count;
}

export async function getNotifications(before: string | null = null): Promise<NotificationItem[]> {
  const r = await (await notify()).myNotifications({ before: before ?? "", limit: PAGE_SIZE });
  const todayKey = dayKey.format(new Date());
  return r.notifications.map((n) => {
    const d = describeNotification({
      type: n.type,
      actorName: n.actorName || null,
      entityType: n.entityType,
      entityId: n.entityId,
      data: parseData(n.dataJson),
    });
    const today = dayKey.format(new Date(n.createdAt)) === todayKey;
    return {
      id: n.id,
      type: n.type,
      category: n.category,
      text: d.text,
      href: d.href,
      actorName: n.actorName || null,
      actorAvatarUrl: publicImageUrl("avatars", n.actorAvatarPath || null),
      read: n.readAt !== "",
      createdAt: n.createdAt,
      today,
      timeLabel: today ? timeFormat.format(new Date(n.createdAt)) : dateFormat.format(new Date(n.createdAt)),
    };
  });
}

export type EmailChannel = "instant_email" | "digest" | "off";

export interface NotificationSetting {
  category: string;
  label: string;
  description: string;
  channel: EmailChannel;
  allowInstant: boolean;
}

const CHANNEL_NAMES: Record<number, EmailChannel> = {
  [ProtoChannel.INSTANT_EMAIL]: "instant_email",
  [ProtoChannel.DIGEST]: "digest",
  [ProtoChannel.OFF]: "off",
};

export async function getNotificationSettings(): Promise<NotificationSetting[]> {
  const r = await (await notify()).mySettings({});
  return r.categories.map((s) => ({
    category: s.category,
    label: s.label,
    description: s.description,
    channel: CHANNEL_NAMES[s.channel] ?? "digest",
    allowInstant: s.allowInstant,
  }));
}

export interface PushSettings {
  /** Devices subscribed to push on this account. */
  devices: number;
  categories: { category: string; label: string; push: boolean }[];
}

/** Web push (PRD 5.34): subscribed devices and the per-category switch. */
export async function getPushSettings(): Promise<PushSettings> {
  const r = await (await notify()).myPushSettings({});
  return { devices: r.devices, categories: r.categories.map((c) => ({ category: c.category, label: c.label, push: c.push })) };
}
