"use client";

import { X } from "@phosphor-icons/react";
import type { Route } from "next";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useMemo, useRef, useState } from "react";
import { AddFriendButton } from "@/components/friends/add-friend-button";
import { Avatar, useOptionalToast } from "@/components/ui";
import { dismissSuggestion } from "@/lib/actions/community";
import { safeAction } from "@/lib/actions/safe-call";

export interface SuggestionView {
  username: string;
  name: string;
  avatarUrl: string | null;
  meta: string;
  reason: string;
}

const EMPTY_USERNAMES: readonly string[] = [];

/**
 * People you may know (PRD 5.34, screen spec 3.14): cards with the reason they're suggested, Add friend
 * and Dismiss. A dismissed person never comes back. Empty: one line, nothing else.
 */
export function PeopleYouMayKnow({
  initial,
  pendingUsernames = EMPTY_USERNAMES,
  headingLevel = 2,
}: {
  initial: SuggestionView[];
  /** Usernames with a pending friend request in either direction, excluded from suggestions (UX-032). */
  pendingUsernames?: readonly string[];
  headingLevel?: 2 | 3;
}) {
  const router = useRouter();
  const pendingKey = pendingUsernames.map((u) => u.toLowerCase()).sort().join("\u0000");
  const pendingSet = useMemo(() => new Set(pendingKey ? pendingKey.split("\u0000") : []), [pendingKey]);
  const [people, setPeople] = useState(() => initial.filter((p) => !pendingSet.has(p.username.toLowerCase())));
  const [error, setError] = useState<string | null>(null);
  const toast = useOptionalToast();
  const pendingTimers = useRef(new Map<string, ReturnType<typeof setTimeout>>());

  // Keep suggestions in sync when server data refreshes (e.g. after sending a request via AddByUsername, UX-032).
  useEffect(() => {
    setPeople(initial.filter((p) => !pendingSet.has(p.username.toLowerCase()) && !pendingTimers.current.has(p.username)));
  }, [initial, pendingSet]);

  useEffect(() => {
    const timers = pendingTimers.current;
    return () => {
      for (const [username, timer] of timers.entries()) {
        clearTimeout(timer);
        void safeAction(() => dismissSuggestion({ username }));
      }
      timers.clear();
    };
  }, []);

  const dismiss = (person: SuggestionView, index: number) => {
    setError(null);
    setPeople((list) => list.filter((x) => x.username !== person.username));
    const timer = setTimeout(async () => {
      pendingTimers.current.delete(person.username);
      const r = await safeAction(() => dismissSuggestion({ username: person.username }));
      if (!r.ok) {
        setError(r.message);
        setPeople((list) => {
          if (list.some((x) => x.username === person.username)) return list;
          const next = [...list];
          next.splice(Math.min(index, next.length), 0, person);
          return next;
        });
      }
    }, 5000);
    pendingTimers.current.set(person.username, timer);
    toast({
      title: `Dismissed ${person.name}`,
      tone: "info",
      duration: 5000,
      undo: {
        label: "Undo",
        onUndo: () => {
          const active = pendingTimers.current.get(person.username);
          if (active) {
            clearTimeout(active);
            pendingTimers.current.delete(person.username);
          }
          setPeople((list) => {
            if (list.some((x) => x.username === person.username)) return list;
            const next = [...list];
            next.splice(Math.min(index, next.length), 0, person);
            return next;
          });
        },
      },
    });
  };
  const Heading = headingLevel === 2 ? "h2" : "h3";
  return (
    <section aria-labelledby="pymk-h" className="flex flex-col gap-3" data-testid="pymk">
      <Heading id="pymk-h" className="text-h3">
        People you may know
      </Heading>
      {people.length === 0 ? (
        <p className="text-body-sm text-text-secondary" data-testid="pymk-empty">
          No suggestions right now. They come from your batch, mutual friends, ventures and societies.
        </p>
      ) : (
        <ul className="grid grid-cols-1 gap-3 sm:grid-cols-2">
          {people.map((p, index) => (
            <li key={p.username} className="neu-tile flex items-start gap-3 p-4" data-testid="pymk-card">
              <Avatar name={p.name} src={p.avatarUrl} size="md" />
              <div className="flex min-w-0 flex-1 flex-col gap-1">
                <Link href={`/profile/${p.username}` as Route} className="truncate text-body font-semibold underline-offset-4 hover:underline">
                  {p.name}
                </Link>
                {p.meta ? <p className="truncate text-caption text-text-secondary">{p.meta}</p> : null}
                <p className="text-caption font-semibold text-[var(--signal-ink)]" data-testid="pymk-reason">
                  {p.reason}
                </p>
                <div className="mt-1">
                  <AddFriendButton username={p.username} fullName={p.name} onSent={() => router.refresh()} />
                </div>
              </div>
              <button
                type="button"
                className="neu-icon-btn size-11 shrink-0 text-text-secondary hover:text-text-primary"
                aria-label={`Dismiss ${p.name}`}
                data-testid="pymk-dismiss"
                onClick={() => dismiss(p, index)}
              >
                <X aria-hidden weight="bold" className="size-4" />
              </button>
            </li>
          ))}
        </ul>
      )}
      {error ? (
        <p role="alert" className="text-body-sm text-text-error">
          {error}
        </p>
      ) : null}
    </section>
  );
}
