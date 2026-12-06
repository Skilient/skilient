import { EyeSlash } from "@phosphor-icons/react/dist/ssr";
import type { Metadata, Route } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Comments } from "@/components/posts/comments";
import { PostCard } from "@/components/posts/post-card";
import { Button, EmptyState } from "@/components/ui";
import { getComments, getPost, getPublicPost } from "@/lib/data/posts";
import { viewerClaims } from "@/lib/services/server";

export const metadata: Metadata = { title: "Post" };

/** /post/[id] (screen spec 3.3): full post for signed-in users, or a read-only preview with sign-up CTA when signed out. */
export default async function PostPage({ params }: PageProps<"/post/[id]">) {
  const { id } = await params;
  const claims = await viewerClaims();

  if (!claims) {
    const post = await getPublicPost(id);
    if (!post) notFound();
    const next = encodeURIComponent(`/post/${post.id}`);
    return (
      <main id="main-content" tabIndex={-1} className="mx-auto flex max-w-[680px] flex-col gap-5 px-[var(--page-gutter)] py-8">
        <h1 className="sr-only">Post preview</h1>
        <PostCard post={post} showCommentsLink={false} readOnly />
        <section
          aria-labelledby="public-post-cta-heading"
          className="neu-card flex flex-col gap-4 p-5 sm:p-6"
          data-testid="public-post-cta"
        >
          <div className="flex flex-col gap-1">
            <h2 id="public-post-cta-heading" className="text-h3 font-semibold">
              Join Skilient to take part
            </h2>
            <p className="text-body-sm text-text-secondary">
              Sign up with your Pakistani university email to comment, vote in polls, RSVP to events, and see your campus feed.
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-3">
            <Button asChild size="lg">
              <Link href={`/signup?next=${next}` as Route}>Create an account</Link>
            </Button>
            <Button asChild variant="secondary" size="lg">
              <Link href={`/signin?next=${next}` as Route}>Sign in</Link>
            </Button>
          </div>
        </section>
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
