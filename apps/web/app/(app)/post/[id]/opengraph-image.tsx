import { jpegDataUrl } from "@/lib/images/blur";
import { getPublicPost } from "@/lib/data/posts";
import { ogContentType, ogImage, ogSize, postOgImage } from "@/lib/og/image";

export const alt = "A post on Skilient";
export const size = ogSize;
export const contentType = ogContentType;

const cut = (text: string, max: number) => {
  const flat = text.replace(/\s+/g, " ").trim();
  return flat.length <= max ? flat : `${flat.slice(0, max - 1).replace(/\s+\S*$/, "")}…`;
};

/** The link-preview card of a shared post (scope 10): only what a signed-out visitor may see. */
export default async function Image({ params }: { params: Promise<{ id: string }> }) {
  const { id } = await params;
  const view = await getPublicPost(id).catch(() => null);
  if (!view) return ogImage("What's going on in your university's social sphere", "Skilient");
  if (view.kind === "teaser") {
    const t = view.teaser;
    return postOgImage({
      name: t.author.name,
      text: cut(t.firstLine || "A post for students at its university", 120),
      kicker: t.universityName ? `For ${t.universityName} students` : "For university students",
      image: null,
      locked: true,
    });
  }
  const p = view.post;
  const first = p.images[0];
  return postOgImage({
    name: p.society?.name ?? p.author.name,
    text: cut(p.body, p.images.length ? 140 : 220),
    kicker: "On Skilient",
    image: first ? await jpegDataUrl(first.url, 480, 630) : null,
    locked: false,
  });
}
