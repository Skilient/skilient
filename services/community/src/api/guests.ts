import type { ServiceImpl } from "@connectrpc/connect";
import * as C from "@skilient/contracts/community/v1/community_pb";
import { requireCaptcha } from "@skilient/platform";
import { z } from "zod";
import { refused } from "../refusals";
import * as G from "../store/guests";
import type { Row } from "../store/db";
import { filler, id, json, onward, parse, Text, write, type ApiDeps } from "./util";

const Token = z.string().max(200);
const Email = z
  .string()
  .trim()
  .toLowerCase()
  .max(254)
  .pipe(z.email());

const iso = (v: unknown) => (v == null ? "" : v instanceof Date ? v.toISOString() : String(v));
const hostName = (h: unknown) => {
  const host = (h ?? {}) as { name?: unknown; type?: unknown };
  return typeof host.name === "string" ? host.name : "";
};

/**
 * Guests (December 2026 rework, part 3.2): the public event page, registering by email with a code from identity,
 * the guest's ticket page and its actions by token, and notify's read of guests' addresses.
 */
export function guestsApi(deps: ApiDeps): Partial<ServiceImpl<typeof C.CommunityService>> {
  const { sql } = deps;
  return {
    async publicEvent(req, ctx) {
      return { json: json(await G.publicEvent(sql, id(req.eventId), filler(deps, ctx))) };
    },

    async startGuestRegistration(req, ctx) {
      const p = parse(
        z.object({
          eventId: z.uuid(),
          name: z.string().trim().min(1).max(120),
          email: Email,
          ticketTypeId: z.uuid(),
          answersJson: Text(40_000),
          captchaToken: z.string().max(4096),
          ipHash: z.union([z.literal(""), z.string().regex(/^[0-9a-f]{64}$/)]),
        }),
        req,
      );
      let answers: unknown;
      try {
        answers = p.answersJson ? JSON.parse(p.answersJson) : [];
      } catch {
        answers = null;
      }
      if (!Array.isArray(answers)) throw refused("answer_the_form");
      await requireCaptcha(deps.turnstileSecret, p.captchaToken, p.ipHash || null);
      const form: G.GuestForm = { event_id: p.eventId, name: p.name, email: p.email, ticket_type_id: p.ticketTypeId, answers, network: p.ipHash || null };
      const resolved = await deps.ports.resolveEmail(p.email, onward(ctx));
      // The code goes out only once the form passes; the form is kept until it is entered (15 minutes).
      return write(
        deps,
        ctx,
        C.StartGuestRegistrationRequestSchema,
        C.StartGuestRegistrationResponseSchema,
        req,
        async (tx) => {
          const { title } = await G.checkGuestForm(tx, form, resolved);
          const challenge = await deps.ports.sendGuestCode(p.email, title, onward(ctx));
          return { pendingId: await G.holdGuestForm(tx, form, challenge), minutes: 15 };
        },
        { storeReply: false },
      );
    },

    async confirmGuestRegistration(req, ctx) {
      const p = parse(z.object({ pendingId: z.uuid(), code: z.string().trim().regex(/^\d{6}$/) }), { pendingId: req.pendingId, code: req.code });
      const held = await G.heldForm(sql, p.pendingId);
      if (!held) throw refused("guest_code_expired");
      const check = await deps.ports.checkGuestCode(held.challenge_id, held.email, p.code, onward(ctx));
      if (check === "wrong") throw refused("guest_code_wrong");
      if (check === "expired") throw refused("guest_code_expired");
      return write(
        deps,
        ctx,
        C.ConfirmGuestRegistrationRequestSchema,
        C.ConfirmGuestRegistrationResponseSchema,
        req,
        async (tx) => {
          const r = await G.registerGuest(tx, held, deps.tickets);
          return { status: r.status, waitlistPosition: r.waitlist_position ?? 0, eventId: held.event_id, token: r.token };
        },
        { storeReply: false },
      );
    },

    async guestTicket(req, ctx) {
      const token = parse(Token, req.token);
      return { json: json(await G.guestTicket(sql, token, deps.tickets, filler(deps, ctx))) };
    },

    async updateGuestRegistration(req, ctx) {
      const p = parse(z.object({ token: Token, action: z.enum(["cancel", "emails_off", "emails_on"]) }), { token: req.token, action: req.action });
      return write(
        deps,
        ctx,
        C.UpdateGuestRegistrationRequestSchema,
        C.UpdateGuestRegistrationResponseSchema,
        req,
        async (tx) => ({ status: await G.updateGuest(tx, p.token, p.action, deps.tickets) }),
        { storeReply: false },
      );
    },

    async guestContacts(req, ctx) {
      const ids = parse(z.array(z.uuid()).max(500), req.registrationIds);
      const rows = await G.guestContacts(sql, ids, deps.tickets, filler(deps, ctx));
      return {
        guests: rows.map((r: Row) => ({
          registrationId: String(r["registration_id"]),
          eventId: String(r["event_id"]),
          email: String(r["email"] ?? ""),
          name: String(r["name"] ?? ""),
          eventTitle: String(r["event_title"] ?? ""),
          startsAt: iso(r["starts_at"]),
          endsAt: iso(r["ends_at"]),
          location: String(r["location"] ?? ""),
          link: String(r["link"] ?? ""),
          host: hostName(r["host"]),
          status: String(r["status"] ?? ""),
          waitlistPosition: Number(r["waitlist_position"] ?? 0),
          token: String(r["token"] ?? ""),
          emailsOff: r["emails_off"] === true,
          eventCancelled: r["event_cancelled"] === true,
        })),
      };
    },
  };
}
