import type { Route } from "next";
import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { Comments } from "@/components/posts/comments";
import { PhotoModal, PhotoPage } from "@/components/posts/photo-viewer";
import { PublicComments } from "@/components/posts/public-preview";
import { Avatar } from "@/components/ui";
import { getComments, getPost, getPublicPost, type PostCardData } from "@/lib/data/posts";
import { linkify } from "@/lib/format/linkify";
import { viewerClaims } from "@/lib/services/server";

/**
 * /post/[id]/photo/[n] (scope 7), as its own page or as the modal over the page it was opened from: the photo, and
 * beside it the post's author, text and comments. Signed out, a global post shows its first three comments; a
 * university-only post goes back to its teaser.
 */
export async function PhotoView({ id, n, mode }: { id: string; n: string; mode: "modal" | "page" }) {
  const index = Number(n) - 1;
  if (!Number.isInteger(index) || index < 0 || index > 3) notFound();

  let post: PostCardData;
  let comments: React.ReactNode;
  if (await viewerClaims()) {
    const found = await getPost(id);
    if (!found) notFound();
    post = found;
    const list = await getComments(post.id);
    comments = <Comments anchorId="photo-comments" postId={post.id} comments={list} isPostAuthor={post.isMine} postAuthor={!post.isMine ? post.author : undefined} />;
  } else {
    const view = await getPublicPost(id);
    if (!view) notFound();
    if (view.kind === "teaser") redirect(`/post/${id}` as Route);
    post = view.post;
    comments = <PublicComments comments={view.comments} total={post.commentCount} next={`/post/${id}`} />;
  }
  if (index >= post.images.length) notFound();

  const name = post.society?.name ?? post.author.name;
  const props = {
    postId: post.id,
    images: post.images,
    start: index,
    title: `Photo from ${name}'s post`,
    commentCount: post.commentCount,
    panel: (
      <div className="flex flex-col gap-5">
        <PanelHeader post={post} />
        {comments}
      </div>
    ),
  };
  return mode === "modal" ? <PhotoModal {...props} /> : <PhotoPage {...props} />;
}

function PanelHeader({ post }: { post: PostCardData }) {
  const name = post.society?.name ?? post.author.name;
  const profile = !post.society && post.author.username ? (`/profile/${post.author.username}` as Route) : null;
  return (
    <div className="flex flex-col gap-3" data-testid="photo-panel-post">
      <div className="flex items-center gap-3">
        <Avatar name={name} src={post.society ? post.society.logoUrl : post.author.avatarUrl} size="sm" />
        <div className="min-w-0">
          <p className="text-body-sm font-semibold">
            {profile ? (
              <Link href={profile} className="inline-flex min-h-[24px] items-center underline-offset-4 hover:underline">
                {name}
              </Link>
            ) : (
              name
            )}
          </p>
          <p className="text-caption text-text-secondary">
            <Link href={`/post/${post.id}` as Route} className="inline-flex min-h-[24px] min-w-[24px] items-center hover:underline">
              <time dateTime={post.createdAt}>{post.timeLabel}</time>
            </Link>
          </p>
        </div>
      </div>
      {post.body ? (
        <p className="text-body-sm break-words [overflow-wrap:anywhere] whitespace-pre-line">
          {linkify(post.body).map((part, i) =>
            part.kind === "link" ? (
              <a key={i} href={part.href} target="_blank" rel="noopener noreferrer nofollow ugc" className="break-all underline underline-offset-4">
                {part.value}
              </a>
            ) : (
              <span key={i}>{part.value}</span>
            ),
          )}
        </p>
      ) : null}
    </div>
  );
}
