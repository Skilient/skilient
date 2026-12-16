import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { EventStepper } from "@/components/events/event-stepper";
import { getEventEditPayload, getEventUniversities } from "@/lib/data/events";
import { getMyOrg } from "@/lib/features/organizations/data";
import { publicObjectUrl } from "@/lib/services/media";

export const metadata: Metadata = { title: "Create event" };

/** /org/events/new (December 2026 rework, part 3.4): create or edit an outside organisation's event. */
export default async function OrgNewEventPage({ searchParams }: PageProps<"/org/events/new">) {
  const [org, sp] = await Promise.all([getMyOrg(), searchParams]);
  if (!org || org.member_status !== "active") redirect("/org/join");
  const editId = typeof sp.edit === "string" ? sp.edit : null;
  const fromId = typeof sp.from === "string" ? sp.from : null;
  const sourceId = editId ?? fromId;
  const [payload, universities] = await Promise.all([
    sourceId ? getEventEditPayload(sourceId).catch(() => null) : Promise.resolve(null),
    getEventUniversities().catch(() => []),
  ]);
  const coverPath = typeof payload?.cover_path === "string" ? payload.cover_path : null;
  return (
    <main className="mx-auto flex w-full max-w-3xl flex-col gap-6">
      <div>
        <h1 className="text-h1">{editId ? "Edit event" : "Create event"}</h1>
        <p className="mt-1 text-body text-text-secondary">
          Hosted by <strong className="text-text-primary">{org.name}</strong>
          {org.status === "verified" ? " · Verified organisation" : " · Under review (save as draft until verified)"}.
        </p>
      </div>
      <EventStepper
        host={{ kind: "org", orgId: org.id, slug: org.slug, name: org.name, verified: org.status === "verified" }}
        payload={payload}
        duplicate={Boolean(fromId && !editId)}
        coverUrl={coverPath ? publicObjectUrl("society-media", coverPath) : null}
        hasPaymentDetails={false}
        universities={universities}
      />
    </main>
  );
}
