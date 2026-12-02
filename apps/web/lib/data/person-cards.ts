import "server-only";

import { people } from "@/lib/services/people";
import { publicImageUrl } from "@/lib/storage";

/**
 * Names, usernames and faces for a set of user ids, from people's ProfileCards in one call (W13). Slice C's
 * services (work, ranking, community, credentials) return ids; web composes the cards. Ids people cannot show
 * (deleted accounts) are absent from the map.
 */

export interface Card {
  userId: string;
  username: string | null;
  name: string;
  avatarUrl: string | null;
  department: string | null;
  graduationYear: number | null;
  universityId: string | null;
  university: string | null;
}

export async function cardsFor(ids: readonly (string | null | undefined)[]): Promise<Map<string, Card>> {
  const unique = [...new Set(ids.filter((id): id is string => Boolean(id)))];
  const out = new Map<string, Card>();
  if (!unique.length) return out;
  const p = await people();
  const batches: string[][] = [];
  for (let i = 0; i < unique.length; i += 500) batches.push(unique.slice(i, i + 500));
  const results = await Promise.all(batches.map((userIds) => p.profileCards({ userIds })));
  for (const r of results) {
    for (const u of r.users) {
      out.set(u.userId, {
        userId: u.userId,
        username: u.username || null,
        name: u.fullName,
        avatarUrl: publicImageUrl("avatars", u.avatarPath || null),
        department: u.department || null,
        graduationYear: u.graduationYear || null,
        universityId: u.universityId || null,
        university: u.universityName || null,
      });
    }
  }
  return out;
}
