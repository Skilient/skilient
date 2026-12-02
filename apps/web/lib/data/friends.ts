import "server-only";

import { cache } from "react";
import type { PersonCard } from "@skilient/contracts/people/v1/people_pb";
import { people } from "@/lib/services/people";
import { publicImageUrl } from "@/lib/storage";

/**
 * Friends, requests and blocks for /friends and profile buttons (PRD 5.8), from people (W13). Every read works
 * from the token's user and only ever returns the caller's own relationships.
 */

export interface PersonRow {
  username: string;
  fullName: string;
  department: string | null;
  graduationYear: number | null;
  /** Only where the person's profile is visible to the viewer. */
  avatarUrl: string | null;
}

export interface FriendRequestRow extends PersonRow {
  id: string;
  direction: "received" | "sent";
  createdAt: string;
}

export interface BlockRow {
  username: string;
  fullName: string;
  createdAt: string;
}

export type FriendshipState = "self" | "friends" | "sent" | "received" | "blocked" | "none";

const row = (p: PersonCard | undefined): PersonRow => ({
  username: p?.username ?? "",
  fullName: p?.fullName ?? "",
  department: p?.department || null,
  graduationYear: p?.graduationYear || null,
  avatarUrl: publicImageUrl("avatars", p?.avatarPath || null),
});

export async function getFriends(): Promise<PersonRow[]> {
  const r = await (await people()).listFriends({});
  return r.friends.map((f) => row(f.person));
}

export async function getFriendRequests(): Promise<FriendRequestRow[]> {
  const r = await (await people()).listFriendRequests({});
  return r.requests.map((q) => ({ ...row(q.person), id: q.id, direction: q.direction === "received" ? "received" : "sent", createdAt: q.createdAt }));
}

export async function getBlocks(): Promise<BlockRow[]> {
  const r = await (await people()).listBlocks({});
  return r.blocked.map((b) => ({ username: b.username, fullName: b.fullName, createdAt: b.createdAt }));
}

/** The caller's relationship with one person, or null when that person can't be found. */
export const getFriendshipState = cache(async (username: string): Promise<{ state: FriendshipState; requestId: string | null } | null> => {
  const r = await (await people()).friendshipState({ username });
  if (!r.state) return null;
  return { state: r.state as FriendshipState, requestId: r.requestId || null };
});

export async function getPendingFriendRequestCount(): Promise<number> {
  return (await (await people()).pendingFriendRequestCount({}).catch(() => ({ count: 0 }))).count;
}

export interface Suggestion {
  username: string;
  name: string;
  avatarUrl: string | null;
  meta: string;
  reason: string;
}

/** People you may know (PRD 5.34): one people call; reasons come from the sources that matched. */
export async function getPeopleYouMayKnow(limit = 6): Promise<Suggestion[]> {
  const r = await (await people()).peopleYouMayKnow({ limit });
  return r.suggestions.map((s) => ({
    username: s.username,
    name: s.fullName,
    avatarUrl: publicImageUrl("avatars", s.avatarPath || null),
    meta: [s.department || null, s.graduationYear ? `Batch of ${s.graduationYear}` : null].filter(Boolean).join(" · "),
    reason: s.reason,
  }));
}
