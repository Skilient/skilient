import { NextResponse, type NextRequest } from "next/server";
import { getAttendeeRows } from "@/lib/data/events";
import { logger, requestIdFrom } from "@/lib/log";
import { community } from "@/lib/services/community";
import { viewerId } from "@/lib/services/server";
import { toCsv } from "@/lib/uni/csv";

export const runtime = "nodejs";
export const dynamic = "force-dynamic";

type Raw = Record<string, unknown>;

function answer(a: unknown): string {
  if (typeof a !== "string") return "";
  if (!a.startsWith("[")) return a;
  try {
    return (JSON.parse(a) as string[]).join("; ");
  } catch {
    return a;
  }
}

/**
 * GET /api/events/[id]/export (PRD 5.31): the host's registrations as CSV, for its officers only
 * (EventManage and EventAttendeesRows check that in community). Every cell is quoted and formula-escaped.
 */
export async function GET(req: NextRequest, ctx: RouteContext<"/api/events/[id]/export">) {
  const requestId = requestIdFrom(req.headers);
  const { id } = await ctx.params;
  if (!/^[0-9a-f-]{36}$/.test(id)) return NextResponse.json({ error: "not found" }, { status: 404 });
  const userId = await viewerId();
  if (!userId) return NextResponse.json({ error: "sign in" }, { status: 401 });
  let m: Raw;
  let data: Raw[];
  try {
    const [manage, rows] = await Promise.all([(await community()).eventManage({ eventId: id }), getAttendeeRows(id)]);
    m = JSON.parse(manage.json) as Raw;
    data = rows;
  } catch (error) {
    logger.info("events.export", { request_id: requestId, user_id: userId, outcome: "refused", error_code: error instanceof Error ? error.message : "unknown" });
    return NextResponse.json({ error: "not found" }, { status: 404 });
  }
  const questions = (m.questions ?? []) as string[];
  const csv = toCsv([
    ["Name", "Username", "Department", "Batch", "Status", "Ticket", "Team", "Registered at", "Sessions checked in", ...questions],
    ...data.map((r) => [
      r.name,
      r.username,
      r.department,
      r.batch,
      r.status,
      r.ticket,
      r.team,
      r.registered_at,
      r.checked_in_sessions,
      ...questions.map((_, i) => answer(((r.answers ?? []) as unknown[])[i])),
    ]),
  ]);
  logger.info("events.export", { request_id: requestId, user_id: userId, outcome: "ok", rows: data.length });
  return new NextResponse(csv, {
    headers: {
      "content-type": "text/csv; charset=utf-8",
      "content-disposition": `attachment; filename="skilient-event-${id.slice(0, 8)}.csv"`,
      "cache-control": "no-store",
    },
  });
}
