"use client";

import { NotePencil } from "@phosphor-icons/react";
import type { Route } from "next";
import Link from "next/link";
import { useId, useMemo, useState, useTransition } from "react";
import { Avatar, Button, Dialog, DialogContent, DialogTrigger, FieldError, Input } from "@/components/ui";
import { openDm } from "@/lib/actions/chat";
import type { PersonRow } from "@/lib/data/friends";

/**
 * /chat "New message" friend picker (UX-078): filter friends and open/create a DM in one click.
 */
export function NewMessagePicker({ friends }: { friends: readonly PersonRow[] }) {
  const searchId = useId();
  const [open, setOpen] = useState(false);
  const [query, setQuery] = useState("");
  const [opening, setOpening] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase().replace(/^@/, "");
    if (!q) return friends;
    return friends.filter(
      (f) => f.fullName.toLowerCase().includes(q) || f.username.toLowerCase().includes(q) || (f.department ?? "").toLowerCase().includes(q),
    );
  }, [friends, query]);

  const pick = (username: string) => {
    setError(null);
    setOpening(username);
    startTransition(async () => {
      const result = await openDm(username);
      if (result && !result.ok) {
        setError(result.message);
        setOpening(null);
      }
    });
  };

  return (
    <Dialog
      open={open}
      onOpenChange={(next) => {
        setOpen(next);
        if (!next) {
          setQuery("");
          setError(null);
          setOpening(null);
        }
      }}
    >
      <DialogTrigger asChild>
        <Button type="button" variant="primary" size="sm" data-testid="new-message-button">
          <NotePencil aria-hidden weight="bold" className="size-4" />
          New message
        </Button>
      </DialogTrigger>
      <DialogContent title="New message" description="Pick a friend to start or open a direct message.">
        {friends.length === 0 ? (
          <div className="flex flex-col items-start gap-3" data-testid="new-message-empty">
            <p className="text-body-sm text-text-secondary">
              You don&apos;t have any friends on Skilient yet. Add classmates on Friends to start a direct message.
            </p>
            <Button asChild size="sm" variant="secondary">
              <Link href={"/friends" as Route} onClick={() => setOpen(false)}>
                Go to Friends
              </Link>
            </Button>
          </div>
        ) : (
          <div className="flex flex-col gap-3">
            <div>
              <label htmlFor={searchId} className="sr-only">
                Filter friends
              </label>
              <Input
                id={searchId}
                type="search"
                autoFocus
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="Search friends by name or @username"
              />
            </div>
            {error ? <FieldError>{error}</FieldError> : null}
            {filtered.length === 0 ? (
              <p className="py-3 text-body-sm text-text-secondary">No friends match &ldquo;{query.trim()}&rdquo;.</p>
            ) : (
              <ul className="max-h-72 divide-y divide-border-muted overflow-y-auto" data-testid="new-message-friends">
                {filtered.map((f) => {
                  const busy = pending && opening === f.username;
                  return (
                    <li key={f.username}>
                      <button
                        type="button"
                        disabled={pending}
                        onClick={() => pick(f.username)}
                        aria-label={`Message ${f.fullName}`}
                        className="flex min-h-12 w-full items-center gap-3 rounded-md px-2 py-2 text-left hover:bg-bg-subtle disabled:opacity-60"
                      >
                        <Avatar name={f.fullName} src={f.avatarUrl} size="sm" />
                        <span className="min-w-0 flex-1">
                          <span className="block truncate text-body-sm font-semibold text-text-primary">{f.fullName}</span>
                          <span className="block truncate text-caption text-text-secondary">@{f.username}</span>
                        </span>
                        <span className="shrink-0 text-caption font-semibold text-text-secondary">{busy ? "Opening…" : "Message"}</span>
                      </button>
                    </li>
                  );
                })}
              </ul>
            )}
          </div>
        )}
      </DialogContent>
    </Dialog>
  );
}
