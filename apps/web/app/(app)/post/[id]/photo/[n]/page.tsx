import type { Metadata } from "next";
import { PhotoView } from "@/components/posts/photo-view";

export const metadata: Metadata = { title: "Photo" };

/** /post/[id]/photo/[n] (scope 7): a post's photo on its own page (a shared link or a refresh). */
export default async function PhotoPage({ params }: PageProps<"/post/[id]/photo/[n]">) {
  const { id, n } = await params;
  return <PhotoView id={id} n={n} mode="page" />;
}
