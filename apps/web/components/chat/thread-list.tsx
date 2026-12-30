"use client";

import { Archive, BellSlash, CalendarBlank, PushPin, UsersThree } from "@phosphor-icons/react";
import type { Route } from "next";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useEffect, useId, useMemo, useRef, useState, useTransition } from "react";
import { Avatar, FieldError, Input, useOptionalToast } from "@/components/ui";
import { NewMessagePicker } from "@/components/chat/new-message-picker";
import { archiveThread, openDm, pinThread, searchChats, type ChatSearchHit } from "@/lib/actions/chat";
import type { ThreadRow } from "@/lib/data/chat";
import type { PersonRow } from "@/lib/data/friends";
import { cn } from "@/lib/cn";

type FilterTab = "all" | "unread" | "requests" | "ventures" | "events" | "societies" | "archived";

const SCROLL_KEY = "skilient:chat-list-scroll";

/** Combined people + messages search across your chats (PRD 5.28 + Part 5 scope 9.1). */
function ChatSearch({ threads, friends }: { threads: ThreadRow[]; friends: readonly PersonRow[] }) {
  const id = useId();
  const [q, setQ] = useState("");
  const [hits, setHits] = useState<ChatSearchHit[]>([]);
  const [note, setNote] = useState<string | null>(null);
  const [, startDmTransition] = useTransition();
  const seq = useRef(0);

  useEffect(() => {
    const query = q.trim();
    const run = ++seq.current;
    if (query.length < 2) return;
    const timer = setTimeout(async () => {
      const result = await searchChats(query);
      if (run !== seq.current) return;
      setHits(result.ok ? result.data : []);
      setNote(result.ok ? null : result.message);
    }, 250);
    return () => clearTimeout(timer);
  }, [q]);

  const query = q.trim().toLowerCase();
  const active = query.length >= 2;
  const matchedThreads = useMemo(
    () => (active ? threads.filter((t) => t.title.toLowerCase().includes(query) || (t.username ?? "").toLowerCase().includes(query)).slice(0, 5) : []),
    [active, query, threads],
  );
  const matchedFriends = useMemo(
    () =>
      active
        ? friends
            .filter(
              (f) =>
                (f.fullName.toLowerCase().includes(query) || f.username.toLowerCase().includes(query)) &&
                !matchedThreads.some((t) => t.username === f.username),
            )
            .slice(0, 5)
        : [],
    [active, query, friends, matchedThreads],
  );

  return (
    <div className="flex flex-col gap-2" role="search">
      <label htmlFor={id} className="sr-only">
        Search people and messages
      </label>
      <Input id={id} type="search" value={q} onChange={(e) => setQ(e.target.value)} placeholder="Search people and messages" />
      {note ? <FieldError>{note}</FieldError> : null}
      {active ? (
        <div className="flex flex-col gap-2">
          {matchedThreads.length || matchedFriends.length ? (
            <ul className="neu-tile divide-y divide-border-muted overflow-hidden" data-testid="chat-people-results">
              {matchedThreads.map((t) => (
                <li key={`t-${t.id}`}>
                  <Link href={`/chat/${t.id}` as Route} className="flex items-center gap-2 px-3 py-2 text-body-sm hover:bg-bg-subtle">
                    <Avatar name={t.title} src={t.avatarUrl} size="xs" />
                    <span className="truncate font-medium">{t.title}</span>
                  </Link>
                </li>
              ))}
              {matchedFriends.map((f) => (
                <li key={`f-${f.username}`}>
                  <button
                    type="button"
                    onClick={() => startDmTransition(() => void openDm(f.username))}
                    className="flex w-full items-center gap-2 px-3 py-2 text-left text-body-sm hover:bg-bg-subtle"
                  >
                    <Avatar name={f.fullName} src={f.avatarUrl} size="xs" />
                    <span className="truncate font-medium">{f.fullName}</span>
                    <span className="ml-auto text-caption text-text-secondary">@{f.username}</span>
                  </button>
                </li>
              ))}
            </ul>
          ) : null}
          {hits.length ? (
            <ul className="neu-tile divide-y divide-border-muted overflow-hidden" data-testid="chat-search-results">
              {hits.map((h) => (
                <li key={h.messageId}>
                  <Link href={`/chat/${h.threadId}#m-${h.messageId}` as Route} className="flex flex-col gap-0.5 px-3 py-2 hover:bg-bg-subtle">
                    <span className="flex justify-between gap-2 text-caption text-text-secondary">
                      <span className="truncate font-semibold text-text-primary">{h.threadTitle}</span>
                      <span className="shrink-0">{h.timeLabel}</span>
                    </span>
                    <span className="line-clamp-2 text-body-sm">
                      <span className="text-text-secondary">{h.senderName}: </span>
                      {h.excerpt}
                    </span>
                  </Link>
                </li>
              ))}
            </ul>
          ) : !matchedThreads.length && !matchedFriends.length ? (
            <p className="px-1 text-body-sm text-text-secondary">No people or messages match.</p>
          ) : null}
        </div>
      ) : null}
    </div>
  );
}

/** Thread list (screen spec 3.5 + Part 5 scope 9.1): filters, pins (up to 3), archive, requests, scroll memory. */
export function ThreadList({ threads: loaded, friends = [] }: { threads: ThreadRow[]; friends?: readonly PersonRow[] }) {
  const pathname = usePathname();
  const router = useRouter();
  const toast = useOptionalToast();
  const inThread = pathname !== "/chat";
  const [filter, setFilter] = useState<FilterTab>("all");
  const [busyId, setBusyId] = useState<string | null>(null);
  // The layout keeps this list while you move between chats, so its counts are from when it loaded. A chat opened since
  // then has been read: without this its count came back as soon as you opened another one.
  const activeId = pathname.match(/^\/chat\/([^/]+)/)?.[1] ?? null;
  const [opened, setOpened] = useState<{ list: ThreadRow[]; ids: ReadonlySet<string> }>({ list: loaded, ids: new Set() });
  if (opened.list !== loaded) setOpened({ list: loaded, ids: new Set(activeId ? [activeId] : []) });
  else if (activeId && !opened.ids.has(activeId)) setOpened({ list: loaded, ids: new Set([...opened.ids, activeId]) });
  const threads = useMemo(() => loaded.map((t) => (t.unread && opened.ids.has(t.id) ? { ...t, unread: 0 } : t)), [loaded, opened.ids]);
  const listRef = useRef<HTMLUListElement>(null);

  // Restore scroll position on the thread list (scope 9.1).
  useEffect(() => {
    const el = listRef.current;
    if (!el || inThread) return;
    try {
      const saved = Number(window.sessionStorage.getItem(SCROLL_KEY) ?? "0");
      if (saved > 0) el.scrollTop = saved;
    } catch {
      /* ignore storage errors */
    }
  }, [inThread]);

  const requestCount = useMemo(() => threads.filter((t) => t.requestIncoming && !t.archivedAt).length, [threads]);
  const archivedCount = useMemo(() => threads.filter((t) => Boolean(t.archivedAt)).length, [threads]);

  const filtered = useMemo(() => {
    return threads.filter((t) => {
      if (filter === "archived") return Boolean(t.archivedAt);
      if (t.archivedAt) return false;
      if (filter === "requests") return t.requestIncoming;
      if (t.requestIncoming) return false; // Incoming requests live in the Requests tab until accepted.
      if (filter === "unread") return t.unread > 0;
      if (filter === "ventures") return t.type === "group";
      if (filter === "events") return t.type === "event";
      if (filter === "societies") return t.type === "society";
      return true;
    });
  }, [threads, filter]);

  const tabs: { key: FilterTab; label: string; count?: number }[] = [
    { key: "all", label: "All" },
    { key: "unread", label: "Unread" },
    { key: "requests", label: "Requests", count: requestCount },
    { key: "ventures", label: "Ventures" },
    { key: "events", label: "Events" },
    { key: "societies", label: "Societies" },
    ...(archivedCount > 0 ? [{ key: "archived" as const, label: "Archived", count: archivedCount }] : []),
  ];

  const handlePin = async (t: ThreadRow) => {
    setBusyId(t.id);
    const res = await pinThread(t.id, !t.pinnedAt);
    setBusyId(null);
    if (res.ok) {
      toast({ title: t.pinnedAt ? "Unpinned chat." : "Chat pinned to top.", tone: "info" });
      router.refresh();
    } else {
      toast({ title: res.message, tone: "error" });
    }
  };

  const handleArchive = async (t: ThreadRow) => {
    setBusyId(t.id);
    const res = await archiveThread(t.id, !t.archivedAt);
    setBusyId(null);
    if (res.ok) {
      toast({ title: t.archivedAt ? "Unarchived chat." : "Chat archived.", tone: "info" });
      router.refresh();
    } else {
      toast({ title: res.message, tone: "error" });
    }
  };

  return (
    <nav
      aria-label="Conversations"
      className={cn("min-w-0 flex-col gap-3 px-[var(--page-gutter)] py-4 md:flex md:px-0 md:py-0", inThread ? "hidden" : "flex")}
    >
      <div className="flex items-center justify-between gap-2">
        <h2 className="text-h4">Messages</h2>
        <NewMessagePicker friends={friends} />
      </div>
      <ChatSearch threads={threads} friends={friends} />
      <div className="flex gap-1 overflow-x-auto pb-1" role="tablist" aria-label="Filter conversations" data-testid="chat-filters">
        {tabs.map((tab) => (
          <button
            key={tab.key}
            type="button"
            role="tab"
            aria-selected={filter === tab.key}
            onClick={() => setFilter(tab.key)}
            className={cn(
              "inline-flex shrink-0 items-center gap-1 rounded-full px-3 py-1.5 text-caption font-semibold transition-all",
              filter === tab.key ? "glass-pill-selected" : "glass-pill-unselected",
            )}
          >
            {tab.label}
            {tab.count ? <span className="font-mono">({tab.count})</span> : null}
          </button>
        ))}
      </div>

      {filtered.length ? (
        <ul
          ref={listRef}
          onScroll={(e) => {
            try {
              window.sessionStorage.setItem(SCROLL_KEY, String(e.currentTarget.scrollTop));
            } catch {
              /* ignore */
            }
          }}
          className="neu-tile neu-list max-h-[calc(100dvh-16rem)] divide-y divide-border-muted overflow-y-auto"
          data-testid="thread-list"
        >
          {filtered.map((t) => {
            const active = pathname === `/chat/${t.id}`;
            return (
              <li key={t.id} className="group relative flex items-center">
                <Link
                  href={`/chat/${t.id}` as Route}
                  aria-current={active ? "page" : undefined}
                  className={cn("flex min-w-0 flex-1 items-center gap-3 px-3 py-3 hover:bg-bg-subtle", active && "bg-bg-subtle")}
                  data-testid="thread-row"
                >
                  {t.type === "event" ? (
                    <span className="neu-well-s inline-flex size-10 shrink-0 items-center justify-center rounded-full text-text-secondary">
                      <CalendarBlank aria-hidden weight="bold" className="size-5" />
                    </span>
                  ) : t.type === "group" || t.type === "society" ? (
                    <span className="neu-well-s inline-flex size-10 shrink-0 items-center justify-center rounded-full text-text-secondary">
                      <UsersThree aria-hidden weight="bold" className="size-5" />
                    </span>
                  ) : (
                    <Avatar name={t.title} src={t.avatarUrl} size="md" />
                  )}
                  <span className="min-w-0 flex-1">
                    <span className="flex items-center justify-between gap-2">
                      <span className={cn("flex items-center gap-1 truncate text-body-sm", t.unread ? "font-semibold" : "font-medium")}>
                        {t.pinnedAt ? <PushPin aria-label="Pinned" weight="fill" className="size-3 shrink-0 text-primary" /> : null}
                        <span className="truncate">{t.title}</span>
                      </span>
                      <span className="shrink-0 text-caption text-text-secondary">{t.timeLabel}</span>
                    </span>
                    <span className="flex items-center justify-between gap-2">
                      <span className="truncate text-caption text-text-secondary">
                        {t.lastMessage ? `${t.lastSenderIsMe ? "You: " : ""}${t.lastMessage}` : "No messages yet"}
                      </span>
                      {t.muted ? <BellSlash aria-label="Muted" weight="bold" className="size-3.5 shrink-0 text-text-secondary" /> : null}
                      {t.unread ? (
                        <span className="shrink-0 rounded-full bg-primary px-1.5 font-mono text-[0.6875rem] leading-5 text-text-on-primary" data-testid="thread-unread">
                          {t.unread}
                          <span className="sr-only"> unread</span>
                        </span>
                      ) : null}
                    </span>
                  </span>
                </Link>
                <div className="flex shrink-0 items-center gap-0.5 pr-1 opacity-70 transition-opacity group-hover:opacity-100">
                  {!t.archivedAt && !t.requestIncoming ? (
                    <button
                      type="button"
                      disabled={busyId === t.id}
                      aria-label={t.pinnedAt ? `Unpin ${t.title}` : `Pin ${t.title}`}
                      onClick={() => void handlePin(t)}
                      className="inline-flex size-7 items-center justify-center rounded-md text-text-secondary hover:bg-bg-subtle hover:text-text-primary"
                    >
                      <PushPin aria-hidden weight={t.pinnedAt ? "fill" : "bold"} className="size-3.5" />
                    </button>
                  ) : null}
                  <button
                    type="button"
                    disabled={busyId === t.id}
                    aria-label={t.archivedAt ? `Unarchive ${t.title}` : `Archive ${t.title}`}
                    onClick={() => void handleArchive(t)}
                    className="inline-flex size-7 items-center justify-center rounded-md text-text-secondary hover:bg-bg-subtle hover:text-text-primary"
                  >
                    <Archive aria-hidden weight="bold" className="size-3.5" />
                  </button>
                </div>
              </li>
            );
          })}
        </ul>
      ) : (
        <div className="neu-well px-4 py-8 text-center text-body-sm text-text-secondary">
          {filter === "requests"
            ? "No pending message requests."
            : filter === "archived"
              ? "No archived chats."
              : "No conversations in this view."}
        </div>
      )}
    </nav>
  );
}
