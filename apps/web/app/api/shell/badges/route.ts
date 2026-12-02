import { NextResponse } from "next/server";
import { NO_BADGES } from "@/lib/nav";
import { people } from "@/lib/services/people";
import { viewerId } from "@/lib/services/server";

export const dynamic = "force-dynamic";

/** The nav's counts for the signed-in user (people's GetShell), refreshed by the client on focus and navigation. */
export async function GET() {
  if (!(await viewerId())) return NextResponse.json(NO_BADGES, { status: 401, headers: { "cache-control": "no-store" } });
  const shell = await (await people()).getShell({}).catch(() => null);
  const b = shell?.badges;
  const badges = b ? { chat: b.chat, notifications: b.notifications, friends: b.friends, ventures: b.ventures, openings: b.openings } : NO_BADGES;
  return NextResponse.json(badges, { headers: { "cache-control": "no-store" } });
}
