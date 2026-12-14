import { eventCode, manageMatches, manageToken, newSecret, openSecret, payloadMatches, sealSecret, shortCodeMatches, ticketPayload, ticketShortCode, windowOf } from "../domain/ticket";
import type { Db } from "./db";

/**
 * Ticket signing with the event's sealed secret (src/domain/ticket.ts), under the Key Vault key
 * `community-ticket-key` (tests generate one and pass it through TransportOptions.secrets).
 */
export interface Tickets {
  /** Seals a fresh secret for a new event. */
  seal(eventId: string): Buffer;
  payload(db: Db, eventId: string, registrationId: string, userId: string): Promise<string>;
  shortCode(db: Db, eventId: string, registrationId: string, userId: string): Promise<string>;
  matches(db: Db, eventId: string, registrationId: string, userId: string, payload: string): Promise<boolean>;
  matchShortCode(db: Db, eventId: string, candidates: { id: string; user_id: string }[], code: string): Promise<string[]>;
  /** The self check-in codes valid now (this window and the one before). */
  codes(db: Db, eventId: string, at?: Date): Promise<{ current: string; previous: string; changesAt: Date }>;
  /** A guest's ticket page token, and whether one matches (December 2026 rework, part 3.2). */
  manageToken(db: Db, eventId: string, registrationId: string, attendeeId: string): Promise<string>;
  manageMatches(db: Db, eventId: string, registrationId: string, attendeeId: string, token: string): Promise<boolean>;
}

export function tickets(key: Buffer): Tickets {
  if (key.length !== 32) throw new Error("community-ticket-key must be 32 bytes");
  const secretOf = async (db: Db, eventId: string) => {
    const [r] = await db<{ sealed: Uint8Array }[]>`select sealed from community.event_secrets where event_id = ${eventId}`;
    if (!r) throw new Error("event has no ticket secret");
    return openSecret(key, r.sealed, eventId);
  };
  return {
    seal: (eventId) => sealSecret(key, newSecret(), eventId),
    payload: async (db, eventId, registrationId, userId) => ticketPayload(await secretOf(db, eventId), eventId, registrationId, userId),
    shortCode: async (db, eventId, registrationId, userId) => ticketShortCode(await secretOf(db, eventId), eventId, registrationId, userId),
    matches: async (db, eventId, registrationId, userId, payload) => payloadMatches(await secretOf(db, eventId), eventId, registrationId, userId, payload),
    matchShortCode: async (db, eventId, candidates, code) => {
      if (!candidates.length) return [];
      const secret = await secretOf(db, eventId);
      return candidates.filter((c) => shortCodeMatches(secret, eventId, c.id, c.user_id, code)).map((c) => c.id);
    },
    codes: async (db, eventId, at = new Date()) => {
      const secret = await secretOf(db, eventId);
      const w = windowOf(at);
      return { current: eventCode(secret, eventId, w), previous: eventCode(secret, eventId, w - 1), changesAt: new Date((w + 1) * 30_000) };
    },
    manageToken: async (db, eventId, registrationId, attendeeId) => manageToken(await secretOf(db, eventId), eventId, registrationId, attendeeId),
    manageMatches: async (db, eventId, registrationId, attendeeId, token) => manageMatches(await secretOf(db, eventId), eventId, registrationId, attendeeId, token),
  };
}
