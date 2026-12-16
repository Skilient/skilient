"use client";

import type { Route } from "next";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { Button, FieldError, Textarea, useOptionalToast } from "@/components/ui";
import { addIdeaCommentAction, deleteIdeaCommentAction } from "@/lib/actions/ideas";
import type { IdeaCommentView } from "@/lib/data/ideas";

export function IdeaComments({
  ideaId,
  ideaAuthorId,
  viewerId,
  comments,
}: {
  ideaId: string;
  ideaAuthorId: string;
  viewerId: string | null;
  comments: IdeaCommentView[];
}) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [body, setBody] = useState("");
  const [replyTo, setReplyTo] = useState<string | null>(null);
  const [replyBody, setReplyBody] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const topLevel = comments.filter((c) => !c.parentId);
  const byParent = new Map<string, IdeaCommentView[]>();
  for (const c of comments) {
    if (c.parentId) byParent.set(c.parentId, [...(byParent.get(c.parentId) ?? []), c]);
  }

  const submit = (text: string, parentId?: string) => {
    setError(null);
    startTransition(async () => {
      const res = await addIdeaCommentAction({ ideaId, body: text, parentId });
      if (res.ok) {
        if (parentId) {
          setReplyBody("");
          setReplyTo(null);
        } else {
          setBody("");
        }
        router.refresh();
      } else {
        setError(res.message);
      }
    });
  };

  const remove = (commentId: string) => {
    startTransition(async () => {
      const res = await deleteIdeaCommentAction(commentId, ideaId);
      if (res.ok) {
        toast({ title: "Comment deleted.", tone: "info" });
        router.refresh();
      } else {
        toast({ title: res.message, tone: "error" });
      }
    });
  };

  return (
    <section aria-labelledby="idea-comments-h" className="flex flex-col gap-4" data-testid="idea-comments">
      <h2 id="idea-comments-h" className="text-h3">
        Discussion ({comments.length})
      </h2>

      {viewerId ? (
        <form
          method="post"
          className="flex flex-col gap-2"
          onSubmit={(e) => {
            e.preventDefault();
            if (body.trim()) submit(body);
          }}
        >
          <Textarea
            aria-label="Ask a question or add a comment"
            value={body}
            onChange={(e) => setBody(e.target.value)}
            rows={2}
            maxLength={1000}
            placeholder="Ask a question or share thoughts on this idea…"
          />
          {error ? <FieldError>{error}</FieldError> : null}
          <div className="flex justify-end">
            <Button type="submit" size="sm" loading={pending} disabled={!body.trim()}>
              Comment
            </Button>
          </div>
        </form>
      ) : null}

      {topLevel.length === 0 ? (
        <p className="text-body-sm text-text-secondary">No comments yet. Ask a question to get the conversation going.</p>
      ) : (
        <ul className="flex flex-col gap-3">
          {topLevel.map((c) => {
            const replies = byParent.get(c.id) ?? [];
            const canDelete = viewerId === c.authorId || viewerId === ideaAuthorId;
            return (
              <li key={c.id} className="neu-tile flex flex-col gap-2 p-3">
                <div className="flex items-center justify-between gap-2 text-caption text-text-secondary">
                  <span>
                    {c.authorUsername ? (
                      <Link href={`/profile/${c.authorUsername}` as Route} className="font-semibold text-text-primary underline-offset-4 hover:underline">
                        {c.authorName}
                      </Link>
                    ) : (
                      <span className="font-semibold text-text-primary">{c.authorName}</span>
                    )}
                    {c.timeLabel ? ` · ${c.timeLabel}` : ""}
                  </span>
                  <span className="flex gap-2">
                    {viewerId ? (
                      <button type="button" className="underline-offset-4 hover:underline" onClick={() => setReplyTo(replyTo === c.id ? null : c.id)}>
                        Reply
                      </button>
                    ) : null}
                    {canDelete ? (
                      <button type="button" className="text-text-error underline-offset-4 hover:underline" onClick={() => remove(c.id)}>
                        Delete
                      </button>
                    ) : null}
                  </span>
                </div>
                <p className="text-body-sm whitespace-pre-line">{c.body}</p>

                {replyTo === c.id ? (
                  <form
                    method="post"
                    className="mt-1 flex flex-col gap-2 border-l-2 border-border-default pl-3"
                    onSubmit={(e) => {
                      e.preventDefault();
                      if (replyBody.trim()) submit(replyBody, c.id);
                    }}
                  >
                    <Textarea
                      aria-label="Write a reply"
                      value={replyBody}
                      onChange={(e) => setReplyBody(e.target.value)}
                      rows={2}
                      maxLength={1000}
                      placeholder="Write a reply…"
                    />
                    <div className="flex justify-end gap-2">
                      <Button type="button" variant="ghost" size="sm" onClick={() => setReplyTo(null)}>
                        Cancel
                      </Button>
                      <Button type="submit" size="sm" loading={pending} disabled={!replyBody.trim()}>
                        Reply
                      </Button>
                    </div>
                  </form>
                ) : null}

                {replies.length ? (
                  <ul className="mt-1 flex flex-col gap-2 border-l-2 border-border-muted pl-3">
                    {replies.map((r) => {
                      const canDelReply = viewerId === r.authorId || viewerId === ideaAuthorId;
                      return (
                        <li key={r.id} className="flex flex-col gap-1 text-body-sm">
                          <div className="flex items-center justify-between gap-2 text-caption text-text-secondary">
                            <span>
                              <span className="font-semibold text-text-primary">{r.authorName}</span>
                              {r.timeLabel ? ` · ${r.timeLabel}` : ""}
                            </span>
                            {canDelReply ? (
                              <button type="button" className="text-text-error underline-offset-4 hover:underline" onClick={() => remove(r.id)}>
                                Delete
                              </button>
                            ) : null}
                          </div>
                          <p className="whitespace-pre-line">{r.body}</p>
                        </li>
                      );
                    })}
                  </ul>
                ) : null}
              </li>
            );
          })}
        </ul>
      )}
    </section>
  );
}
