import { ArrowLeft } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { EventStepper } from "@/components/events/event-stepper";
import { PageTitle } from "@/components/uni/page-parts";
import { getEventEditPayload, getEventUniversities } from "@/lib/data/events";
import { getMyOfficerSocieties } from "@/lib/data/societies";
import { viewerId } from "@/lib/services/server";
import { publicImageUrl } from "@/lib/storage";

export const metadata: Metadata = { title: "Host an event" };

const UUID = /^[0-9a-f-]{36}$/;

/**
 * /events/new (December rework part 3.1): a student hosts an event as themself. The short form by default, the
 * full steps behind "More options"; `?edit=<id>` edits one of the student's own events, `?from=<id>` starts a
 * copy (dates cleared). Students run free events and issue no certificates; community checks who may host
 * (students, accounts 14 days old, at most 3 upcoming events).
 */
export default async function HostEventPage({ searchParams }: PageProps<"/events/new">) {
  const sp = await searchParams;
  const edit = typeof sp.edit === "string" && UUID.test(sp.edit) ? sp.edit : null;
  const from = typeof sp.from === "string" && UUID.test(sp.from) ? sp.from : null;
  const source = edit ?? from;
  const [me, universities, societies] = await Promise.all([viewerId(), getEventUniversities(), getMyOfficerSocieties().catch(() => [])]);
  let payload: Record<string, unknown> | null = null;
  if (source) {
    try {
      payload = await getEventEditPayload(source);
    } catch {
      notFound();
    }
    if (payload.host_user_id !== me) notFound();
  }
  return (
    <main className="mx-auto flex w-full max-w-3xl min-w-0 flex-col gap-6 px-[var(--page-gutter)] py-6" data-testid="host-event-page">
      <Link href={"/events" as Route} className="inline-flex items-center gap-1 text-body-sm font-semibold underline-offset-4 hover:underline">
        <ArrowLeft aria-hidden weight="bold" className="size-4" />
        Events
      </Link>
      <PageTitle title={edit ? "Edit event" : from ? "Duplicate event" : "Host an event"}>
        {edit ? "Changes to the time or place notify everyone registered." : "Hosted by you. It stays a draft until you publish it."}
      </PageTitle>
      {!source && societies.length ? (
        <p className="text-body-sm text-text-secondary">
          Hosting for a society instead?{" "}
          {societies.map((s, i) => (
            <span key={s.id}>
              {i ? ", " : ""}
              <Link href={`/societies/${s.slug}/events/new` as Route} className="font-semibold underline underline-offset-4">
                {s.name}
              </Link>
            </span>
          ))}
          .
        </p>
      ) : null}
      <EventStepper
        host={{ kind: "me" }}
        payload={payload}
        duplicate={Boolean(from && !edit)}
        coverUrl={payload ? publicImageUrl("society-media", (payload.cover_path as string | null) ?? null) : null}
        hasPaymentDetails={false}
        universities={universities}
      />
    </main>
  );
}
