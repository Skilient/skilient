import type { ActionConfirm } from "@/components/societies/action-button";

export interface TicketTeamInfo {
  name: string;
  code: string;
  isCaptain: boolean;
  otherMembers: number;
}

/**
 * Confirmation dialog copy when cancelling an event registration (UX-066).
 * Matches `services/community` `cancelRegistration`: teammates stay registered and, when a
 * captain cancels, the earliest remaining active member becomes captain.
 */
export function ticketCancelConfirm(team: TicketTeamInfo | null): ActionConfirm {
  if (team?.isCaptain) {
    const description =
      team.otherMembers > 0
        ? `Your ${team.otherMembers === 1 ? "teammate stays" : `${team.otherMembers} teammates stay`} registered on Team ${team.name}, and another member becomes team captain. Your seat will be freed.`
        : `You're the only member on Team ${team.name} so far. Cancelling frees your seat for the waitlist.`;
    return {
      title: "Cancel your registration?",
      description,
      confirmLabel: "Cancel registration",
      danger: true,
    };
  }
  if (team) {
    return {
      title: "Cancel your registration?",
      description: `You'll leave Team ${team.name}, while your teammates stay registered. Your seat will be freed.`,
      confirmLabel: "Cancel registration",
      danger: true,
    };
  }
  return {
    title: "Cancel your registration?",
    description: "Cancelling frees your seat for the next person on the waitlist.",
    confirmLabel: "Cancel registration",
    danger: true,
  };
}

/**
 * Hide `<PushOffer>` ("Get reminded on your phone?") once the event has ended, been cancelled,
 * or the attendee has already checked in to every session (UX-141).
 */
export function shouldShowTicketPushOffer(params: {
  eventStatus: string;
  regStatus: string;
  endsAt: string;
  sessions: readonly { id: string }[];
  checkedIn: readonly { sessionId: string }[];
  now?: Date;
}): boolean {
  if (params.eventStatus === "cancelled" || params.eventStatus === "ended") return false;
  if (params.regStatus === "cancelled" || params.regStatus === "declined") return false;
  const nowMs = (params.now ?? new Date()).getTime();
  const endsMs = Date.parse(params.endsAt);
  if (!Number.isNaN(endsMs) && endsMs <= nowMs) return false;
  if (params.sessions.length > 0) {
    const checked = new Set(params.checkedIn.map((c) => c.sessionId));
    if (params.sessions.every((s) => checked.has(s.id))) return false;
  }
  return true;
}
