import { getPublicEvent } from "@/lib/data/event-guests";
import { jpegDataUrl } from "@/lib/images/blur";
import { ogContentType, ogImage, ogSize, postOgImage } from "@/lib/og/image";
import { eventTypeLabel } from "@/lib/societies/constants";

export const alt = "An event on Skilient";
export const size = ogSize;
export const contentType = ogContentType;

/** The link-preview card of a shared event (December 2026 rework, part 3.2): only what a signed-out visitor may see. */
export default async function Image({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const e = await getPublicEvent(id).catch(() => null);
  if (!e) return ogImage("Events at universities across Pakistan", "Skilient");
  return postOgImage({
    name: e.host.name || "Skilient",
    text: `${e.title} · ${e.startsLabel}`,
    kicker: e.isPublic ? `${eventTypeLabel(e.type)} · open to everyone` : e.university ? `${eventTypeLabel(e.type)} for ${e.university} students` : eventTypeLabel(e.type),
    image: e.coverUrl ? await jpegDataUrl(e.coverUrl, 480, 630) : null,
    locked: !e.isPublic,
  });
}
