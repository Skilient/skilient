"use client";

import { CalendarBlank, ChatCircle, Globe, LinkSimple, MapPin, Megaphone, PushPin, RocketLaunch, UsersThree } from "@phosphor-icons/react";
import type { Route } from "next";
import Link from "next/link";
import { useRef, useState } from "react";
import { EventBlock } from "@/components/posts/event-block";
import { formatPublicLine, InsightsButton } from "@/components/posts/insights-button";
import { PollBlock } from "@/components/posts/poll-block";
import { PostMenu } from "@/components/posts/post-menu";
import { ShareSheet } from "@/components/posts/share-sheet";
import { SurveyStrip } from "@/components/posts/survey-strip";
import { useQualifiedView } from "@/components/posts/view-tracker";
import { FoldedPost, ViewerActions } from "@/components/posts/viewer-actions";
import { Avatar, Badge, Button, TierBadge } from "@/components/ui";
import { useOptionalToast } from "@/components/ui/toast";
import type { PostCardData, PostEvent, PostPoll } from "@/lib/data/posts";
import { SURVEYED_TYPES } from "@/lib/posts/constants";
import { linkify } from "@/lib/format/linkify";
import { cn } from "@/lib/cn";

const TYPE_LABEL: Partial<Record<PostCardData["type"], string>> = {
  invite: "Venture invite",
  announcement: "Announcement",
  event: "Event",
  poll: "Poll",
  shipped: "Shipped",
};

/**
 * One post (PRD 5.28, phase 14): a raised card, the author's name first, and Comment, Share and
 * Copy link as the visible actions, with the survey question beside them once the post has been
 * read (December rework); Not for me, Mute and Report sit
 * in the `⋯` menu. No like, reaction or save controls exist. Share sends the post into a chat (phase 18).
 * In `readOnly` mode (signed-out /post/[id] preview), all interactions are omitted.
 */
export function PostCard({
  post,
  headingLevel = 2,
  showCommentsLink = true,
  readOnly = false,
  showOwnSurveySummary = false,
  priority = false,
}: {
  post: PostCardData;
  headingLevel?: 2 | 3;
  showCommentsLink?: boolean;
  readOnly?: boolean;
  showOwnSurveySummary?: boolean;
  priority?: boolean;
}) {
  const [gone, setGone] = useState(false);
  const [folded, setFolded] = useState<"hidden" | "muted" | null>(null);
  const ref = useRef<HTMLElement>(null);
  const { qualified, qualifiedAt } = useQualifiedView(ref, post.id, !post.isMine && !readOnly);
  if (gone) return null;
  if (folded) {
    return <FoldedPost state={folded} postId={post.id} authorUsername={post.author.username} authorName={post.author.name} onUndo={() => setFolded(null)} />;
  }
  const Heading = headingLevel === 2 ? "h2" : "h3";
  const label = TYPE_LABEL[post.type];
  const pinned = post.pinned;
  const surveyed = (SURVEYED_TYPES as readonly string[]).includes(post.type);

  return (
    <article
      ref={ref}
      className={cn(
        "neu-card flex min-w-0 flex-col gap-3 border border-[var(--glass-border)] p-4 transition-[border-color,box-shadow] duration-200 hover:border-[var(--glass-border-hover)] hover:shadow-[var(--glass-shadow),var(--accent-glow)] sm:p-5",
        pinned && "ring-2 ring-primary/60",
      )}
      aria-labelledby={`post-${post.id}-by`}
      data-testid="post"
      data-post-id={post.id}
      data-type={post.type}
    >
      <header className="flex flex-wrap items-start gap-3">
        <Avatar name={post.society?.name ?? post.author.name} src={post.society ? post.society.logoUrl : post.author.avatarUrl} size="md" />
        <div className="min-w-0 flex-1">
          <div className="flex flex-wrap items-center gap-x-2 gap-y-1">
            <Heading id={`post-${post.id}-by`} className="text-body font-semibold">
              {readOnly ? (
                post.society ? post.society.name : post.author.name
              ) : post.society ? (
                <Link href={`/societies/${post.society.slug}` as Route} className="inline-flex min-h-[24px] items-center underline-offset-4 hover:underline" data-testid="post-society">
                  {post.society.name}
                </Link>
              ) : post.author.username ? (
                <Link href={`/profile/${post.author.username}` as Route} className="inline-flex min-h-[24px] items-center underline-offset-4 hover:underline">
                  {post.author.name}
                </Link>
              ) : (
                post.author.name
              )}
            </Heading>
            {post.society ? <span className="text-caption text-text-secondary">by {post.author.name}</span> : post.author.tier ? <TierBadge tier={post.author.tier} /> : null}
          </div>
          <p className="flex flex-wrap items-center gap-x-2 text-caption text-text-secondary">
            {readOnly ? (
              <time dateTime={post.createdAt}>{post.timeLabel}</time>
            ) : (
              <Link href={`/post/${post.id}` as Route} className="inline-flex min-h-[24px] min-w-[24px] items-center px-0.5 hover:underline">
                <time dateTime={post.createdAt}>{post.timeLabel}</time>
              </Link>
            )}
            {post.editedAt ? <span>· edited</span> : null}
            <span className="inline-flex items-center gap-1">
              ·{" "}
              {post.audience === "global" ? (
                <>
                  <Globe aria-hidden weight="bold" className="size-3.5" /> Global
                </>
              ) : (
                <>
                  <UsersThree aria-hidden weight="bold" className="size-3.5" /> University
                </>
              )}
            </span>
          </p>
        </div>
        {label ? (
          <Badge tone={post.type === "shipped" ? "verified" : post.type === "announcement" ? "primary" : "neutral"}>
            {post.type === "shipped" ? <RocketLaunch aria-hidden weight="bold" className="size-3.5" /> : null}
            {post.type === "announcement" ? <Megaphone aria-hidden weight="bold" className="size-3.5" /> : null}
            {label}
          </Badge>
        ) : null}
      </header>

      {pinned ? (
        <p className="flex items-center gap-1.5 text-caption font-semibold text-text-secondary">
          <PushPin aria-hidden weight="bold" className="size-3.5" /> Pinned
        </p>
      ) : null}

      {post.body ? (
        <p className="text-body break-words [overflow-wrap:anywhere] whitespace-pre-line">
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

      {post.images.length ? <PostImages postId={post.id} images={post.images} priority={priority} /> : null}
      {post.event ? (readOnly ? <ReadOnlyEventBlock event={post.event} /> : <EventBlock postId={post.id} event={post.event} />) : null}
      {post.poll ? (readOnly ? <ReadOnlyPollBlock poll={post.poll} /> : <PollBlock postId={post.id} poll={post.poll} isMine={post.isMine} />) : null}
      {post.type === "invite" || post.type === "shipped" ? <VentureBlock post={post} readOnly={readOnly} /> : null}

      {post.link && !post.images.length ? <LinkPreview link={post.link} /> : null}

      {!readOnly && post.survey ? null : post.publicLine.length ? (
        <p className="text-body-sm text-text-secondary">
          <PublicLine parts={post.publicLine} />
        </p>
      ) : !readOnly && post.isMine && showOwnSurveySummary && surveyed ? (
        <p className="text-body-sm text-text-secondary" data-testid="public-line-empty">
          Public summary appears after 3 answers.
        </p>
      ) : null}

      <footer className="proof-line flex-wrap gap-x-2 gap-y-1 pt-3">
        <div className="flex flex-wrap items-center gap-2 [&_[data-testid=post-share]]:border [&_[data-testid=post-share]]:border-[var(--glass-border)] [&_[data-testid=post-share]]:bg-[var(--unselected-bg)] [&_[data-testid=post-share]]:backdrop-blur-sm [&_[data-testid=post-share]]:transition-[border-color,background-color,color,transform,box-shadow] [&_[data-testid=post-share]]:duration-150 [&_[data-testid=post-share]]:hover:border-[var(--glass-border-hover)] [&_[data-testid=post-share]]:hover:bg-[image:var(--glass-bg)] [&_[data-testid=post-share]]:hover:text-[var(--signal-ink)] [&_[data-testid=post-share]]:active:scale-[0.97]">
          {!readOnly && showCommentsLink ? (
            <Link
              href={`/post/${post.id}#comments` as Route}
              className="inline-flex min-h-[44px] items-center gap-1.5 rounded-full border border-[var(--glass-border)] bg-[var(--unselected-bg)] px-4 text-body-sm font-semibold text-text-primary backdrop-blur-sm transition-[border-color,background-color,color,transform,box-shadow] duration-150 hover:border-[var(--glass-border-hover)] hover:bg-[image:var(--glass-bg)] hover:text-[var(--signal-ink)] active:scale-[0.97] active:shadow-[var(--pressed-s)]"
            >
              <ChatCircle aria-hidden weight="bold" className="size-4" />
              {post.commentCount === 0 ? "Comment" : `${post.commentCount} ${post.commentCount === 1 ? "comment" : "comments"}`}
            </Link>
          ) : null}
          {!readOnly ? <ShareSheet postId={post.id} /> : null}
          <CopyLinkButton postId={post.id} />
        </div>
        {!readOnly && post.survey ? (
          <SurveyStrip
            postId={post.id}
            survey={post.survey}
            shownAt={qualifiedAt}
            qualified={qualified}
            publicLine={post.publicLine.length ? <PublicLine parts={post.publicLine} /> : null}
            className="max-sm:order-last max-sm:basis-full sm:flex-1"
          />
        ) : null}
        {readOnly ? null : post.isMine ? (
          <div className="ml-auto flex flex-wrap items-center gap-1">
            {surveyed ? <InsightsButton postId={post.id} publicLine={post.publicLine} /> : null}
            {post.type !== "shipped" ? <PostMenu postId={post.id} body={post.body} canEdit={post.canEdit} onDeleted={() => setGone(true)} /> : null}
          </div>
        ) : (
          <div className="ml-auto">
            <ViewerActions postId={post.id} authorUsername={post.author.username} authorName={post.author.name} onChange={setFolded} />
          </div>
        )}
      </footer>
    </article>
  );
}

function CopyLinkButton({ postId }: { postId: string }) {
  const toast = useOptionalToast();
  const copy = async () => {
    const url = `${window.location.origin}/post/${postId}`;
    try {
      await navigator.clipboard.writeText(url);
      toast({ title: "Link copied", tone: "success", dedupeKey: `copy-post-${postId}`, duration: 3000 });
    } catch {
      toast({
        title: "Couldn't copy link",
        description: "Copy the URL from your address bar.",
        tone: "error",
        dedupeKey: `copy-post-${postId}`,
      });
    }
  };
  return (
    <button
      type="button"
      onClick={copy}
      className="inline-flex min-h-[44px] items-center gap-1.5 rounded-full border border-[var(--glass-border)] bg-[var(--unselected-bg)] px-4 text-body-sm font-semibold text-text-primary backdrop-blur-sm transition-[border-color,background-color,color,transform,box-shadow] duration-150 hover:border-[var(--glass-border-hover)] hover:bg-[image:var(--glass-bg)] hover:text-[var(--signal-ink)] active:scale-[0.97] active:shadow-[var(--pressed-s)]"
      data-testid="post-copy-link"
    >
      <LinkSimple aria-hidden weight="bold" className="size-4" />
      Copy link
    </button>
  );
}

/** "12 people find this informative · 8 find this interesting" (raw people, 3+ only). */
function PublicLine({ parts }: { parts: PostCardData["publicLine"] }) {
  if (!parts.length) return null;
  return <span data-testid="public-line">{formatPublicLine(parts)}</span>;
}

function ReadOnlyEventBlock({ event }: { event: PostEvent }) {
  return (
    <div className="flex flex-col gap-3 rounded-md border border-border-default bg-bg-subtle p-3" data-testid="event">
      <p className="flex items-center gap-2 text-body-sm font-semibold">
        <CalendarBlank aria-hidden weight="bold" className="size-4 shrink-0" />
        {event.startsLabel}
      </p>
      {event.place ? (
        <p className="flex items-center gap-2 text-body-sm">
          <MapPin aria-hidden weight="bold" className="size-4 shrink-0" />
          {event.place}
        </p>
      ) : null}
      {event.url ? (
        <a href={event.url} target="_blank" rel="noopener noreferrer nofollow ugc" className="flex items-center gap-2 text-body-sm underline underline-offset-4">
          <LinkSimple aria-hidden weight="bold" className="size-4 shrink-0" />
          <span className="truncate">{event.url}</span>
        </a>
      ) : null}
      <p className="text-caption text-text-secondary">
        {event.going} going · {event.interested} interested
        {event.past ? " · This event has happened." : " · Sign in to RSVP"}
      </p>
    </div>
  );
}

function ReadOnlyPollBlock({ poll }: { poll: PostPoll }) {
  return (
    <div className="flex flex-col gap-2" data-testid="poll">
      <ul className="flex flex-col gap-2">
        {poll.options.map((o) => {
          const pct = poll.closed && poll.total ? Math.round(((o.votes ?? 0) / poll.total) * 100) : null;
          return (
            <li key={o.position} className="relative overflow-hidden rounded-md border border-border-default px-3 py-2">
              {pct !== null ? <span aria-hidden className="absolute inset-y-0 left-0 bg-primary-subtle" style={{ width: `${pct}%` }} /> : null}
              <span className="relative flex justify-between gap-3 text-body-sm">
                <span>{o.label}</span>
                {pct !== null ? <span className="tabular-nums">{pct}%</span> : null}
              </span>
            </li>
          );
        })}
      </ul>
      <p className="text-caption text-text-secondary">
        {poll.total} {poll.total === 1 ? "vote" : "votes"} · {poll.closed ? "Closed" : `Closes ${poll.closesLabel} · Sign in to vote`}
      </p>
    </div>
  );
}

function LinkPreview({ link }: { link: NonNullable<PostCardData["link"]> }) {
  return (
    <a
      href={link.url}
      target="_blank"
      rel="noopener noreferrer nofollow ugc"
      className="neu-well-s flex overflow-hidden hover:shadow-[var(--pressed)]"
      data-testid="link-preview"
    >
      {/* No third-party preview image: the CSP allows images only from Skilient, and loading
          one would tell the linked site who is reading (decisions.md 2026-09-29). */}
      <span className="flex min-w-0 flex-col gap-0.5 p-3">
        {link.siteName ? <span className="text-caption text-text-secondary">{link.siteName}</span> : null}
        <span className="line-clamp-2 text-body-sm font-semibold">{link.title ?? link.url}</span>
        {link.description ? <span className="line-clamp-2 text-caption text-text-secondary">{link.description}</span> : null}
      </span>
    </a>
  );
}

/** The post's photos; each opens the viewer (scope 7) over this page, never the file itself. */
function PostImages({ postId, images, priority = false }: { postId: string; images: PostCardData["images"]; priority?: boolean }) {
  return (
    <div className={cn("grid max-w-full gap-1 overflow-hidden rounded-md", images.length > 1 ? "grid-cols-2" : "grid-cols-1")}>
      {images.map((img, i) => (
        <Link
          key={img.url}
          href={`/post/${postId}/photo/${i + 1}` as Route}
          scroll={false}
          className={cn("min-w-0 cursor-zoom-in focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring", images.length === 3 && i === 0 && "row-span-2")}
          data-testid="post-photo"
        >
          {/* eslint-disable-next-line @next/next/no-img-element -- user image from our public bucket, already sized */}
          <img
            src={img.url}
            alt=""
            width={img.width}
            height={img.height}
            loading={priority && i === 0 ? "eager" : "lazy"}
            fetchPriority={priority && i === 0 ? "high" : undefined}
            decoding="async"
            className={cn("size-full max-w-full bg-bg-subtle object-cover", images.length > 1 ? "aspect-square" : "max-h-[520px]")}
          />
          <span className="sr-only">Open photo {i + 1} of {images.length}</span>
        </Link>
      ))}
    </div>
  );
}

function VentureBlock({ post, readOnly }: { post: PostCardData; readOnly: boolean }) {
  const v = post.venture;
  if (!v) {
    return <p className="rounded-md border border-dashed border-border-default px-3 py-2 text-body-sm text-text-secondary">This venture is no longer available.</p>;
  }
  const href = `/ventures/${v.id}` as Route;
  if (post.type === "shipped") {
    return (
      <div className="neu-well-s flex flex-col gap-2 p-4" data-testid="shipped">
        {readOnly ? (
          <p className="text-h4">{v.title}</p>
        ) : (
          <Link href={href} className="inline-flex min-h-[24px] items-center text-h4 underline-offset-4 hover:underline">
            {v.title}
          </Link>
        )}
        {v.team?.length ? (
          <p className="text-body-sm text-text-secondary">
            Built by{" "}
            {v.team.map((m, i) => (
              <span key={`${m.name}-${i}`}>
                {i > 0 ? (i === v.team!.length - 1 ? " and " : ", ") : ""}
                {!readOnly && m.username ? (
                  <Link href={`/profile/${m.username}` as Route} className="font-semibold text-text-primary underline-offset-4 hover:underline">
                    {m.name}
                  </Link>
                ) : (
                  <span className="font-semibold text-text-primary">{m.name}</span>
                )}
              </span>
            ))}
          </p>
        ) : null}
      </div>
    );
  }
  const state = v.isMember
    ? "You're on the team"
    : v.myApplication === "pending"
      ? "Requested"
      : v.myApplication === "accepted"
        ? "Accepted"
        : null;
  const open = v.roles.reduce((n, r) => n + r.open, 0);
  return (
    <div className="neu-well-s flex flex-col gap-3 p-4" data-testid="invite">
      <div>
        {readOnly ? (
          <p className="text-h4">{v.title}</p>
        ) : (
          <Link href={href} className="inline-flex min-h-[24px] items-center text-h4 underline-offset-4 hover:underline">
            {v.title}
          </Link>
        )}
        <p className="text-body-sm text-text-secondary">
          {v.type === "startup" ? "Startup" : "Project"} · {v.members} of {v.teamSize} members
          {open ? ` · ${open} open ${open === 1 ? "role" : "roles"}` : ""}
        </p>
      </div>
      {v.roles.length ? (
        <ul className="flex flex-wrap gap-2">
          {v.roles.map((r) => (
            <li key={r.title}>
              <Badge>{r.title}</Badge>
            </li>
          ))}
        </ul>
      ) : null}
      {readOnly ? null : (
        <div>
          {state ? (
            <Badge tone={state === "Requested" ? "neutral" : "success"}>{state}</Badge>
          ) : v.status === "recruiting" || v.status === "in_progress" ? (
            <Button asChild size="sm">
              <Link href={href}>Apply</Link>
            </Button>
          ) : (
            <span className="text-body-sm text-text-secondary">Not taking applications.</span>
          )}
        </div>
      )}
    </div>
  );
}
