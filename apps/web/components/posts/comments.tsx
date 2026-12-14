"use client";

import { PushPin } from "@phosphor-icons/react";
import { ReportButton } from "@/components/reports/report-button";
import type { Route } from "next";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useId, useMemo, useRef, useState, useTransition } from "react";
import { Avatar, Button, ConfirmDialog, FieldError, Label, Textarea, useOptionalToast } from "@/components/ui";
import { addComment, deleteComment, loadMentionFriends, pinComment } from "@/lib/actions/posts";
import { safeAction } from "@/lib/actions/safe-call";
import type { CommentItem } from "@/lib/data/posts";
import { linkify } from "@/lib/format/linkify";
import {
  applyMention,
  filterMentionCandidates,
  findActiveMention,
  mergeMentionCandidates,
  type ActiveMention,
  type MentionCandidate,
} from "@/lib/posts/mentions";
import { cn } from "@/lib/cn";

/**
 * Comments under a post (PRD 5.28): oldest first, pinned on top, one level of replies,
 * @mentions notify, 10 s between comments. No reactions on comments.
 */
export function Comments({
  postId,
  comments,
  isPostAuthor,
  postAuthor,
  anchorId = "comments",
}: {
  postId: string;
  comments: CommentItem[];
  isPostAuthor: boolean;
  postAuthor?: { username: string | null; name: string | null; avatarUrl: string | null };
  /** The section's id (`#comments` on the post page); the photo viewer, shown over that page, uses its own. */
  anchorId?: string;
}) {
  const top = comments.filter((c) => !c.parentId);
  const replies = (id: string) => comments.filter((c) => c.parentId === id);
  const live = comments.filter((c) => !c.deleted).length;
  const [friends, setFriends] = useState<MentionCandidate[] | null>(null);
  const friendsRequestedRef = useRef(false);

  const ensureFriendsLoaded = () => {
    if (friendsRequestedRef.current) return;
    friendsRequestedRef.current = true;
    void loadMentionFriends()
      .then((res) => {
        setFriends(res.ok ? res.data : []);
      })
      .catch(() => {
        setFriends([]);
      });
  };

  const threadParticipants = useMemo<MentionCandidate[]>(() => {
    const list: MentionCandidate[] = [];
    if (postAuthor?.username) {
      list.push({
        username: postAuthor.username,
        name: postAuthor.name ?? postAuthor.username,
        avatarUrl: postAuthor.avatarUrl,
        source: "thread",
      });
    }
    for (const c of comments) {
      if (!c.deleted && !c.isMine && c.author.username) {
        list.push({
          username: c.author.username,
          name: c.author.name ?? c.author.username,
          avatarUrl: c.author.avatarUrl,
          source: "thread",
        });
      }
    }
    return mergeMentionCandidates(list, []);
  }, [comments, postAuthor]);

  const mentionCandidates = useMemo(
    () => mergeMentionCandidates(threadParticipants, friends ?? []),
    [threadParticipants, friends],
  );

  return (
    <section id={anchorId} aria-labelledby={`${anchorId}-heading`} className="flex flex-col gap-4">
      <h2 id={`${anchorId}-heading`} className="text-h4">
        {live === 0 ? "Comments" : `${live} ${live === 1 ? "comment" : "comments"}`}
      </h2>
      <CommentForm
        postId={postId}
        parentId={null}
        label="Add a comment"
        mentionCandidates={mentionCandidates}
        onMentionTrigger={ensureFriendsLoaded}
      />
      {top.length ? (
        <ol className="flex flex-col gap-3">
          {top.map((c) => (
            <li key={c.id} className="flex flex-col gap-2">
              <CommentRow
                comment={c}
                postId={postId}
                isPostAuthor={isPostAuthor}
                canReply
                mentionCandidates={mentionCandidates}
                onMentionTrigger={ensureFriendsLoaded}
              />
              {replies(c.id).length ? (
                <ol className="ml-8 flex flex-col gap-2 border-l border-border-muted pl-3 sm:ml-11">
                  {replies(c.id).map((r) => (
                    <li key={r.id}>
                      <CommentRow
                        comment={r}
                        postId={postId}
                        isPostAuthor={isPostAuthor}
                        canReply={false}
                        mentionCandidates={mentionCandidates}
                        onMentionTrigger={ensureFriendsLoaded}
                      />
                    </li>
                  ))}
                </ol>
              ) : null}
            </li>
          ))}
        </ol>
      ) : (
        <p className="text-body-sm text-text-secondary">No comments yet. Start the conversation.</p>
      )}
    </section>
  );
}

function CommentRow({
  comment: c,
  postId,
  isPostAuthor,
  canReply,
  mentionCandidates,
  onMentionTrigger,
}: {
  comment: CommentItem;
  postId: string;
  isPostAuthor: boolean;
  canReply: boolean;
  mentionCandidates: MentionCandidate[];
  onMentionTrigger: () => void;
}) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [replying, setReplying] = useState(false);
  const [confirmDelete, setConfirmDelete] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();
  const act = (fn: () => ReturnType<typeof deleteComment>, onOk?: () => void) =>
    startTransition(async () => {
      setError(null);
      const result = await safeAction(fn);
      if (result.ok) {
        onOk?.();
        router.refresh();
      } else setError(result.message);
    });

  if (c.deleted) {
    return <p className="rounded-md bg-bg-subtle px-3 py-2 text-body-sm text-text-secondary italic" data-testid="comment-deleted">Comment deleted</p>;
  }
  return (
    <article className={cn("flex gap-3", c.pinned && "rounded-md border border-border-default p-2")} data-testid="comment" aria-label={`Comment by ${c.author.name ?? "someone"}`}>
      <Avatar name={c.author.name ?? "?"} src={c.author.avatarUrl} size="sm" />
      <div className="flex min-w-0 flex-1 flex-col gap-1">
        <p className="flex flex-wrap items-center gap-x-2 text-body-sm">
          {c.author.username ? (
            <Link href={`/profile/${c.author.username}` as Route} className="inline-flex min-h-[24px] items-center font-semibold underline-offset-4 hover:underline">
              {c.author.name}
            </Link>
          ) : (
            <span className="font-semibold">{c.author.name}</span>
          )}
          <time dateTime={c.createdAt} className="text-caption text-text-secondary">
            {c.timeLabel}
          </time>
          {c.pinned ? (
            <span className="inline-flex items-center gap-1 text-caption font-semibold text-text-secondary">
              <PushPin aria-hidden weight="bold" className="size-3.5" /> Pinned by the author
            </span>
          ) : null}
        </p>
        <p className="text-body-sm break-words whitespace-pre-line">
          {linkify(c.body).map((part, i) =>
            part.kind === "link" ? (
              <a key={i} href={part.href} target="_blank" rel="noopener noreferrer nofollow ugc" className="underline underline-offset-4">
                {part.value}
              </a>
            ) : (
              <span key={i}>{part.value}</span>
            ),
          )}
        </p>
        <div className="flex flex-wrap gap-1">
          {canReply ? (
            <Button variant="ghost" size="sm" onClick={() => setReplying((r) => !r)} aria-expanded={replying}>
              Reply
            </Button>
          ) : null}
          {isPostAuthor && canReply ? (
            <Button variant="ghost" size="sm" disabled={pending} onClick={() => act(() => pinComment(c.id, !c.pinned))}>
              {c.pinned ? "Unpin" : "Pin"}
            </Button>
          ) : null}
          {c.canDelete ? (
            <>
              <Button variant="ghost" size="sm" disabled={pending} onClick={() => { setError(null); setConfirmDelete(true); }}>
                Delete
              </Button>
              <ConfirmDialog
                open={confirmDelete}
                onOpenChange={setConfirmDelete}
                title="Delete this comment?"
                description="It will be replaced with 'Comment deleted' and can't be restored."
                confirmLabel="Delete comment"
                danger
                loading={pending}
                error={confirmDelete ? error : null}
                onConfirm={() =>
                  act(() => deleteComment(c.id), () => {
                    setConfirmDelete(false);
                    toast({ title: "Comment deleted", tone: "info" });
                  })
                }
              />
            </>
          ) : null}
          {!c.isMine && !c.deleted ? <ReportButton targetType="comment" targetId={c.id} /> : null}
        </div>
        {error ? <FieldError>{error}</FieldError> : null}
        {replying ? (
          <CommentForm
            postId={postId}
            parentId={c.id}
            label={`Reply to ${c.author.name ?? "this comment"}`}
            mentionCandidates={mentionCandidates}
            onMentionTrigger={onMentionTrigger}
            onDone={() => setReplying(false)}
            autoFocus
          />
        ) : null}
      </div>
    </article>
  );
}

function CommentForm({
  postId,
  parentId,
  label,
  mentionCandidates,
  onMentionTrigger,
  onDone,
  autoFocus,
}: {
  postId: string;
  parentId: string | null;
  label: string;
  mentionCandidates: MentionCandidate[];
  onMentionTrigger: () => void;
  onDone?: () => void;
  autoFocus?: boolean;
}) {
  const router = useRouter();
  const id = useId();
  const listboxId = `${id}-mentions`;
  const textareaRef = useRef<HTMLTextAreaElement>(null);
  const [text, setText] = useState("");
  const [activeMention, setActiveMention] = useState<ActiveMention | null>(null);
  const [activeIndex, setActiveIndex] = useState(0);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const suggestions = useMemo(
    () => (activeMention ? filterMentionCandidates(mentionCandidates, activeMention.query, 6) : []),
    [activeMention, mentionCandidates],
  );
  const safeIndex = suggestions.length > 0 ? Math.min(activeIndex, suggestions.length - 1) : 0;

  const updateMentionState = (value: string, caret: number) => {
    const found = findActiveMention(value, caret);
    setActiveMention(found);
    setActiveIndex(0);
    if (found) onMentionTrigger();
  };

  const selectMention = (candidate: MentionCandidate) => {
    if (!activeMention) return;
    const { text: nextText, caret } = applyMention(text, activeMention, candidate.username);
    setText(nextText);
    setActiveMention(null);
    setActiveIndex(0);
    requestAnimationFrame(() => {
      const el = textareaRef.current;
      if (el) {
        el.focus();
        el.setSelectionRange(caret, caret);
      }
    });
  };

  return (
    <form
      method="post"
      className="flex flex-col gap-2"
      onSubmit={(e) => {
        e.preventDefault();
        startTransition(async () => {
          setError(null);
          const result = await safeAction(() => addComment(postId, parentId, text));
          if (result.ok) {
            setText("");
            setActiveMention(null);
            onDone?.();
            router.refresh();
          } else setError(result.message);
        });
      }}
    >
      <Label htmlFor={id} className={parentId ? "sr-only" : undefined}>
        {label}
      </Label>
      <div className="relative">
        <Textarea
          ref={textareaRef}
          id={id}
          value={text}
          onChange={(e) => {
            const value = e.target.value;
            setText(value);
            updateMentionState(value, e.target.selectionStart ?? value.length);
          }}
          onSelect={(e) => {
            const el = e.currentTarget;
            updateMentionState(el.value, el.selectionStart ?? el.value.length);
          }}
          onKeyDown={(e) => {
            if (!suggestions.length) return;
            if (e.key === "ArrowDown") {
              e.preventDefault();
              setActiveIndex((i) => (i + 1) % suggestions.length);
            } else if (e.key === "ArrowUp") {
              e.preventDefault();
              setActiveIndex((i) => (i - 1 + suggestions.length) % suggestions.length);
            } else if (e.key === "Enter" || e.key === "Tab") {
              const picked = suggestions[safeIndex];
              if (picked) {
                e.preventDefault();
                selectMention(picked);
              }
            } else if (e.key === "Escape") {
              e.preventDefault();
              setActiveMention(null);
            }
          }}
          rows={parentId ? 2 : 3}
          maxLength={1000}
          placeholder={parentId ? "Write a reply. Mention someone with @username." : "Write a comment. Mention someone with @username."}
          aria-invalid={error ? true : undefined}
          aria-autocomplete="list"
          aria-controls={suggestions.length > 0 ? listboxId : undefined}
          aria-expanded={suggestions.length > 0 ? true : undefined}
          autoFocus={autoFocus}
        />
        {suggestions.length > 0 ? (
          <ul
            id={listboxId}
            role="listbox"
            aria-label="Mention suggestions"
            data-testid="mention-suggestions"
            className="mt-1 max-h-56 overflow-y-auto rounded-md border border-border-default bg-bg-elevated p-1 shadow-2"
          >
            {suggestions.map((c, index) => (
              <li key={c.username} role="option" aria-selected={index === safeIndex}>
                <button
                  type="button"
                  onMouseDown={(e) => {
                    e.preventDefault();
                    selectMention(c);
                  }}
                  onClick={() => selectMention(c)}
                  className={cn(
                    "flex w-full items-center gap-2.5 rounded px-2.5 py-2 text-left text-body-sm",
                    index === safeIndex ? "bg-primary-subtle text-text-primary" : "text-text-primary hover:bg-bg-subtle",
                  )}
                >
                  <Avatar name={c.name || c.username} src={c.avatarUrl} size="sm" />
                  <span className="min-w-0 flex-1 truncate">
                    <span className="font-semibold">{c.name}</span>{" "}
                    <span className="text-caption text-text-secondary">@{c.username}</span>
                  </span>
                  <span className="shrink-0 text-caption text-text-secondary">
                    {c.source === "thread" ? "In thread" : "Friend"}
                  </span>
                </button>
              </li>
            ))}
          </ul>
        ) : null}
      </div>
      {error ? <FieldError>{error}</FieldError> : null}
      <Button type="submit" size="sm" loading={pending} className="self-end">
        {parentId ? "Reply" : "Comment"}
      </Button>
    </form>
  );
}
