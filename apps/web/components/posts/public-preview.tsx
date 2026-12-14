import { ChatCircle, Images, LockSimple, UsersThree } from "@phosphor-icons/react/dist/ssr";
import type { Route } from "next";
import Link from "next/link";
import { Avatar, Button } from "@/components/ui";
import type { PublicComment, PublicTeaser } from "@/lib/data/posts";

/**
 * Signed-out pieces of /post/[id] (scope 10): the sign-up bar fixed to the bottom of the screen, a global post's first
 * three comments, and the teaser of a university-only post. Server components: nothing here reaches the browser but
 * what is drawn.
 */

const plural = (n: number, one: string, many = `${one}s`) => `${n} ${n === 1 ? one : many}`;

/** The bar along the bottom of a signed-out post page. `next` brings the visitor back to the post afterwards. */
export function SignUpBar({ next }: { next: string }) {
  const to = encodeURIComponent(next);
  return (
    <section
      aria-labelledby="public-post-cta-heading"
      className="fixed inset-x-0 bottom-0 z-40 border-t border-[var(--glass-border)] bg-bg-surface/95 pb-[max(env(safe-area-inset-bottom),0.75rem)] pt-3 shadow-[0_-8px_24px_rgb(0_0_0/0.08)] backdrop-blur-md"
      data-testid="public-post-cta"
    >
      <div className="mx-auto flex max-w-[680px] flex-col gap-3 px-[var(--page-gutter)] sm:flex-row sm:items-center sm:justify-between">
        <h2 id="public-post-cta-heading" className="text-body-sm font-semibold text-text-primary sm:max-w-[22rem]">
          Discover more of what&apos;s going on in your university&apos;s social sphere
        </h2>
        <div className="flex shrink-0 items-center gap-2">
          <Button asChild size="md" className="flex-1 sm:flex-none">
            <Link href={`/signup?next=${to}` as Route}>Sign up</Link>
          </Button>
          <Button asChild variant="secondary" size="md" className="flex-1 sm:flex-none">
            <Link href={`/signin?next=${to}` as Route}>Sign in</Link>
          </Button>
        </div>
      </div>
    </section>
  );
}

/** A global post's first three comments, read-only, then the count and the way in. */
export function PublicComments({ comments, total, next }: { comments: PublicComment[]; total: number; next: string }) {
  const to = encodeURIComponent(next);
  return (
    <section aria-labelledby="public-comments-heading" className="flex flex-col gap-3" data-testid="public-comments">
      <h2 id="public-comments-heading" className="text-body font-semibold">
        Comments
      </h2>
      {comments.length ? (
        <ol className="flex flex-col gap-3">
          {comments.map((c) => (
            <li key={c.id} className="flex gap-3" data-testid="public-comment">
              <Avatar name={c.author.name} src={c.author.avatarUrl} size="sm" />
              <div className="min-w-0 flex-1 rounded-md bg-bg-subtle px-3 py-2">
                <p className="flex flex-wrap items-baseline gap-x-2">
                  <span className="text-body-sm font-semibold">{c.author.name}</span>
                  <time dateTime={c.createdAt} className="text-caption text-text-secondary">
                    {c.timeLabel}
                  </time>
                </p>
                <p className="text-body-sm break-words [overflow-wrap:anywhere] whitespace-pre-line">{c.body}</p>
              </div>
            </li>
          ))}
        </ol>
      ) : (
        <p className="text-body-sm text-text-secondary">No comments yet.</p>
      )}
      <p className="text-body-sm text-text-secondary">
        {total > comments.length ? `${plural(total, "comment")} in all. ` : null}
        <Link href={`/signup?next=${to}` as Route} className="font-semibold text-text-primary underline underline-offset-4">
          Sign up to join the conversation
        </Link>
      </p>
    </section>
  );
}

/**
 * A university-only post for someone without an account: who posted and when, the first line, a blur of the first
 * image made on the server (never the image itself), and why the rest is hidden.
 */
export function PostTeaser({ teaser }: { teaser: PublicTeaser }) {
  const audience = teaser.universityName ? `${teaser.universityName} students` : "students at its university";
  const ratio = teaser.blur && teaser.blur.width > 0 && teaser.blur.height > 0 ? `${teaser.blur.width} / ${teaser.blur.height}` : "16 / 9";
  return (
    <article className="neu-card flex min-w-0 flex-col gap-3 p-4 sm:p-5" aria-labelledby={`teaser-${teaser.id}-by`} data-testid="post-teaser">
      <header className="flex items-start gap-3">
        <Avatar name={teaser.author.name} src={teaser.author.avatarUrl} size="md" />
        <div className="min-w-0 flex-1">
          <h2 id={`teaser-${teaser.id}-by`} className="text-body font-semibold">
            {teaser.author.name}
          </h2>
          <p className="flex flex-wrap items-center gap-x-2 text-caption text-text-secondary">
            <time dateTime={teaser.createdAt}>{teaser.timeLabel}</time>
            <span className="inline-flex items-center gap-1">
              · <UsersThree aria-hidden weight="bold" className="size-3.5" /> University
            </span>
          </p>
        </div>
      </header>

      {teaser.firstLine ? <p className="text-body break-words [overflow-wrap:anywhere]">{teaser.firstLine}</p> : null}

      {teaser.blur ? (
        <div className="relative max-h-[420px] overflow-hidden rounded-md bg-bg-subtle" style={{ aspectRatio: ratio }} data-testid="post-teaser-image">
          {teaser.blur.dataUrl ? (
            // eslint-disable-next-line @next/next/no-img-element -- a 24 px data URL made on the server, blurred on purpose
            <img src={teaser.blur.dataUrl} alt="" aria-hidden className="size-full scale-110 object-cover blur-2xl" />
          ) : null}
          <div className="absolute inset-0 flex items-center justify-center">
            <span className="inline-flex items-center gap-1.5 rounded-full bg-bg-surface/90 px-3 py-1.5 text-caption font-semibold text-text-primary">
              <Images aria-hidden weight="bold" className="size-4" />
              {plural(teaser.imageCount, "photo")}
            </span>
          </div>
        </div>
      ) : null}

      <div className="neu-well-s flex items-start gap-3 p-4" data-testid="post-teaser-note">
        <LockSimple aria-hidden weight="bold" className="mt-0.5 size-5 shrink-0 text-text-secondary" />
        <p className="text-body-sm">
          This post is for {audience}. Sign up with your university email to see it.
        </p>
      </div>

      {teaser.commentCount > 0 ? (
        <p className="flex items-center gap-1.5 text-caption text-text-secondary">
          <ChatCircle aria-hidden weight="bold" className="size-4" /> {plural(teaser.commentCount, "comment")}
        </p>
      ) : null}
    </article>
  );
}
