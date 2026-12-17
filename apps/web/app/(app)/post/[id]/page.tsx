import { EyeSlash } from "@phosphor-icons/react/dist/ssr";
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Comments } from "@/components/posts/comments";
import { PostCard } from "@/components/posts/post-card";
import { PostTeaser, PublicComments, SignUpBar } from "@/components/posts/public-preview";
import { Button, EmptyState } from "@/components/ui";
import { getComments, getPost, getPublicPost } from "@/lib/data/posts";
import { viewerClaims } from "@/lib/services/server";

/** Shown in link previews (WhatsApp, Instagram): what a signed-out visitor may see, never more (scope 10). */
export async function generateMetadata({ params }: PageProps<"/post/[id]">): Promise<Metadata> {
  const { id } = await params;
  if (await viewerClaims()) return { title: "Post" };
  const view = await getPublicPost(id).catch(() => null);
  if (!view) return { title: "Post" };
  if (view.kind === "teaser") {
    const t = view.teaser;
    const title = `A post for ${t.universityName ? `${t.universityName} students` : "university students"}`;
    return { title, description: t.firstLine || undefined, openGraph: { title, description: t.firstLine || undefined, type: "article", siteName: "Skilient" } };
  }
  const title = `${view.post.society?.name ?? view.post.author.name} on Skilient`;
  const description = excerpt(view.post.body, 160);
  return { title, description, openGraph: { title, description, type: "article", siteName: "Skilient" }, twitter: { card: "summary_large_image", title, description } };
}

const excerpt = (text: string, max: number) => {
  const flat = text.replace(/\s+/g, " ").trim();
  return flat.length <= max ? flat : `${flat.slice(0, max - 1).replace(/\s+\S*$/, "")}…`;
};

/**
 * /post/[id] (screen spec 3.3): the full post for signed-in users. Signed out (scope 10): a global post in full with
 * its first three comments, a university-only post as a teaser, and the sign-up bar along the bottom.
 */
export default async function PostPage({ params }: PageProps<"/post/[id]">) {
  const { id } = await params;
  const claims = await viewerClaims();

  if (!claims) {
    const view = await getPublicPost(id);
    if (!view) notFound();
    const next = `/post/${id}`;
    return (
      <main id="main-content" tabIndex={-1} className="mx-auto flex max-w-[680px] flex-col gap-5 px-[var(--page-gutter)] pt-8 pb-44 sm:pb-32">
        <h1 className="sr-only">Post preview</h1>
        {view.kind === "post" ? (
          <>
            <PostCard post={view.post} showCommentsLink={false} readOnly />
            <PublicComments comments={view.comments} total={view.post.commentCount} next={next} />
          </>
        ) : (
          <PostTeaser teaser={view.teaser} />
        )}
        <SignUpBar next={next} />
      </main>
    );
  }

  const post = await getPost(id);
  const comments = post ? await getComments(post.id) : [];
  return (
    <main id="main-content" tabIndex={-1} className="mx-auto flex max-w-[680px] flex-col gap-5 px-[var(--page-gutter)] py-8">
      <h1 className="sr-only">Post</h1>
      {post ? (
        <>
          <PostCard post={post} showCommentsLink={false} showOwnSurveySummary />
          <Comments
            postId={post.id}
            comments={comments}
            isPostAuthor={post.isMine}
            postAuthor={!post.isMine ? post.author : undefined}
          />
        </>
      ) : (
        <EmptyState
          icon={<EyeSlash aria-hidden className="size-8" />}
          title="This post isn't available"
          description="It was deleted, or it's shared with another university's feed."
          action={
            <Button asChild variant="secondary">
              <Link href="/feed">Back to your feed</Link>
            </Button>
          }
        />
      )}
    </main>
  );
}
