import { PhotoView } from "@/components/posts/photo-view";

/** A post's photo opened from the feed (or any page): the viewer over that page, which keeps its scroll (scope 7). */
export default async function PhotoModalPage({ params }: { params: Promise<{ id: string; n: string }> }) {
  const { id, n } = await params;
  return <PhotoView id={id} n={n} mode="modal" />;
}
