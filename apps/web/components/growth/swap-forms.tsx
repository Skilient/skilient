"use client";

import { X } from "@phosphor-icons/react/dist/ssr";
import { useRouter } from "next/navigation";
import { useId, useMemo, useRef, useState, useTransition, type KeyboardEvent } from "react";
import {
  Button,
  controlBase,
  Dialog,
  DialogClose,
  DialogContent,
  DialogFooter,
  DialogTrigger,
  FieldError,
  HelperText,
  Input,
  Label,
  Textarea,
} from "@/components/ui";
import { confirmSwapSession, proposeSwapSession, requestSwap, saveSwapWant } from "@/lib/actions/growth";
import { cn } from "@/lib/cn";
import { NO_SHOW_REASONS } from "@/lib/growth/constants";

function useSubmit() {
  const router = useRouter();
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();
  const run = (fn: () => Promise<{ ok: boolean; message?: string }>, after?: () => void) =>
    startTransition(async () => {
      setError(null);
      const r = await fn();
      if (!r.ok) return setError(r.message ?? "That didn't work.");
      after?.();
      router.refresh();
    });
  return { error, setError, pending, run };
}

const MAX_SUGGESTIONS = 12;

/** "I want to learn": searchable type-ahead combobox over the skill catalogue (UX-154). */
export function WantForm({ skills }: { skills: { id: string; name: string }[] }) {
  const uid = useId();
  const containerRef = useRef<HTMLDivElement>(null);
  const inputRef = useRef<HTMLInputElement>(null);
  const [query, setQuery] = useState("");
  const [skill, setSkill] = useState("");
  const [open, setOpen] = useState(false);
  const [activeIndex, setActiveIndex] = useState(-1);
  const { error, pending, run } = useSubmit();

  const listId = `${uid}-listbox`;
  const trimmed = query.trim().toLowerCase();

  const { matches, totalMatches } = useMemo(() => {
    if (!trimmed) return { matches: skills.slice(0, MAX_SUGGESTIONS), totalMatches: skills.length };
    const starts: { id: string; name: string }[] = [];
    const contains: { id: string; name: string }[] = [];
    for (const s of skills) {
      const lower = s.name.toLowerCase();
      if (lower.startsWith(trimmed)) starts.push(s);
      else if (lower.includes(trimmed)) contains.push(s);
    }
    const all = [...starts, ...contains];
    return { matches: all.slice(0, MAX_SUGGESTIONS), totalMatches: all.length };
  }, [skills, trimmed]);

  const exactMatch = useMemo(() => {
    if (!trimmed) return null;
    return skills.find((s) => s.name.toLowerCase() === trimmed || s.id.toLowerCase() === trimmed) ?? null;
  }, [skills, trimmed]);

  const selectedId = skill || exactMatch?.id || "";

  function choose(option: { id: string; name: string }) {
    setSkill(option.id);
    setQuery(option.name);
    setOpen(false);
    setActiveIndex(-1);
  }

  function onKeyDown(e: KeyboardEvent<HTMLInputElement>) {
    if (e.key === "ArrowDown") {
      e.preventDefault();
      if (!open) {
        setOpen(true);
        setActiveIndex(matches.length ? 0 : -1);
      } else if (matches.length) {
        setActiveIndex((i) => (i + 1) % matches.length);
      }
    } else if (e.key === "ArrowUp") {
      e.preventDefault();
      if (!open) {
        setOpen(true);
        setActiveIndex(matches.length ? matches.length - 1 : -1);
      } else if (matches.length) {
        setActiveIndex((i) => (i <= 0 ? matches.length - 1 : i - 1));
      }
    } else if (e.key === "Enter" && open && activeIndex >= 0 && matches[activeIndex]) {
      e.preventDefault();
      choose(matches[activeIndex]);
    } else if (e.key === "Escape" && open) {
      e.preventDefault();
      setOpen(false);
      setActiveIndex(-1);
    }
  }

  const activeOption = open && activeIndex >= 0 ? matches[activeIndex] : undefined;

  return (
    <form
      method="post"
      className="flex flex-wrap items-end gap-2"
      onSubmit={(e) => {
        e.preventDefault();
        if (!selectedId) return;
        run(
          () => saveSwapWant({ skill: selectedId, on: true }),
          () => {
            setSkill("");
            setQuery("");
            setOpen(false);
            setActiveIndex(-1);
          },
        );
      }}
    >
      <div
        ref={containerRef}
        className="relative flex min-w-56 flex-1 flex-col gap-2"
        onBlur={(e) => {
          if (!containerRef.current?.contains(e.relatedTarget as Node | null)) {
            setOpen(false);
            setActiveIndex(-1);
          }
        }}
      >
        <Label htmlFor={`${uid}-skill`}>I want to learn</Label>
        <div className="relative">
          <Input
            ref={inputRef}
            id={`${uid}-skill`}
            role="combobox"
            aria-expanded={open}
            aria-controls={listId}
            aria-autocomplete="list"
            aria-activedescendant={activeOption ? `${uid}-opt-${activeOption.id}` : undefined}
            autoComplete="off"
            value={query}
            placeholder="Type a skill, e.g. Kotlin or SQL"
            className={query ? "pr-10" : undefined}
            onFocus={() => setOpen(true)}
            onChange={(e) => {
              setQuery(e.target.value);
              setSkill("");
              setOpen(true);
              setActiveIndex(-1);
            }}
            onKeyDown={onKeyDown}
            data-testid="want-skill"
          />
          {query ? (
            <button
              type="button"
              onClick={() => {
                setQuery("");
                setSkill("");
                setActiveIndex(-1);
                inputRef.current?.focus();
              }}
              className="absolute top-1/2 right-2 inline-flex size-7 -translate-y-1/2 items-center justify-center rounded-sm text-text-secondary hover:bg-bg-subtle hover:text-text-primary focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-[var(--focus-ring)]"
              aria-label="Clear skill search"
            >
              <X aria-hidden weight="bold" className="size-4" />
            </button>
          ) : null}
        </div>
        {open ? (
          <div className="absolute top-full right-0 left-0 z-20 mt-1 overflow-hidden rounded-md border border-border-default bg-bg-surface shadow-2">
            {matches.length ? (
              <>
                <ul id={listId} role="listbox" aria-label="Skills" className="max-h-60 overflow-y-auto py-1">
                  {matches.map((s, idx) => {
                    const active = idx === activeIndex;
                    const chosen = s.id === selectedId;
                    return (
                      <li
                        key={s.id}
                        id={`${uid}-opt-${s.id}`}
                        role="option"
                        aria-selected={chosen}
                        data-testid="want-skill-option"
                        data-skill={s.id}
                        onMouseDown={(e) => e.preventDefault()}
                        onMouseEnter={() => setActiveIndex(idx)}
                        onClick={() => choose(s)}
                        className={cn(
                          "cursor-pointer px-3 py-2 text-body-sm text-text-primary",
                          active ? "bg-bg-subtle font-semibold" : "hover:bg-bg-subtle",
                          chosen && "text-signal-ink font-semibold",
                        )}
                      >
                        {s.name}
                      </li>
                    );
                  })}
                </ul>
                {totalMatches > MAX_SUGGESTIONS ? (
                  <p className="border-t border-border-muted px-3 py-1.5 text-caption text-text-secondary">
                    Showing {MAX_SUGGESTIONS} of {totalMatches} skills — keep typing to narrow.
                  </p>
                ) : null}
              </>
            ) : (
              <p id={listId} role="status" className="px-3 py-2 text-body-sm text-text-secondary">
                No skill matches “{query.trim()}”.
              </p>
            )}
          </div>
        ) : null}
      </div>
      <Button type="submit" loading={pending} disabled={!selectedId} data-testid="want-add">
        Add
      </Button>
      {error ? <FieldError className="w-full">{error}</FieldError> : null}
    </form>
  );
}

/** "Ask Ayesha to teach SQL": a note, required preferred times (UX-063) and optionally a skill offered back. */
export function RequestSwapButton({
  teacher,
  teacherName,
  skill,
  skillName,
  offerable,
}: {
  teacher: string;
  teacherName: string;
  skill: string;
  skillName: string;
  offerable: { id: string; name: string }[];
}) {
  const uid = useId();
  const timesRef = useRef<HTMLInputElement>(null);
  const [open, setOpen] = useState(false);
  const [note, setNote] = useState("");
  const [times, setTimes] = useState("");
  const [timesError, setTimesError] = useState<string | null>(null);
  const [offer, setOffer] = useState("");
  const { error, setError, pending, run } = useSubmit();
  const first = teacherName.split(/\s+/)[0] ?? teacherName;
  return (
    <Dialog
      open={open}
      onOpenChange={(next) => {
        setOpen(next);
        if (!next) {
          setTimesError(null);
          setError(null);
        }
      }}
    >
      <DialogTrigger asChild>
        <Button size="sm" data-testid="swap-ask">
          Ask {first}
        </Button>
      </DialogTrigger>
      <DialogContent title={`Ask ${first} to teach ${skillName}`} description="They have 7 days to accept. Once they do, a chat opens between you.">
        <form
          method="post"
          id={`${uid}-f`}
          noValidate
          className="mt-4 flex flex-col gap-3"
          onSubmit={(e) => {
            e.preventDefault();
            if (!times.trim()) {
              setTimesError("Add at least one time that suits you.");
              timesRef.current?.focus();
              return;
            }
            setTimesError(null);
            run(() => requestSwap({ teacher, skill, note, times: times.trim(), offer }), () => setOpen(false));
          }}
        >
          <div className="flex flex-col gap-2">
            <Label htmlFor={`${uid}-note`}>What do you want to learn? (optional)</Label>
            <Textarea id={`${uid}-note`} value={note} onChange={(e) => setNote(e.target.value)} maxLength={500} rows={3} data-testid="swap-note" />
          </div>
          <div className="flex flex-col gap-2">
            <Label htmlFor={`${uid}-times`}>Times that suit you</Label>
            <Input
              ref={timesRef}
              id={`${uid}-times`}
              value={times}
              onChange={(e) => {
                setTimes(e.target.value);
                if (timesError && e.target.value.trim()) setTimesError(null);
              }}
              required
              maxLength={200}
              placeholder="Weekday evenings, Saturday mornings"
              aria-invalid={timesError ? true : undefined}
              aria-describedby={timesError ? `${uid}-times-err` : undefined}
              data-testid="swap-times"
            />
            {timesError ? <FieldError id={`${uid}-times-err`}>{timesError}</FieldError> : null}
          </div>
          {offerable.length ? (
            <div className="flex flex-col gap-2">
              <Label htmlFor={`${uid}-offer`}>Offer a skill back (optional)</Label>
              <select id={`${uid}-offer`} className={cn(controlBase, "h-11")} value={offer} onChange={(e) => setOffer(e.target.value)} aria-describedby={`${uid}-offer-h`}>
                <option value="">No, just this</option>
                {offerable.filter((o) => o.id !== skill).map((o) => (
                  <option key={o.id} value={o.id}>
                    {o.name}
                  </option>
                ))}
              </select>
              <HelperText id={`${uid}-offer-h`}>A mutual swap: you teach it back, and each of you can earn a Taught entry.</HelperText>
            </div>
          ) : null}
          {error ? <FieldError>{error}</FieldError> : null}
        </form>
        <DialogFooter>
          <DialogClose asChild>
            <Button variant="secondary">Cancel</Button>
          </DialogClose>
          <Button type="submit" form={`${uid}-f`} loading={pending} data-testid="swap-send">
            Send request
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}

/** Either side proposes a session: date and time (Pakistan time), length, and a place or link. */
export function ProposeSessionForm({ swapId }: { swapId: string }) {
  const uid = useId();
  const [startsAt, setStartsAt] = useState("");
  const [minutes, setMinutes] = useState("60");
  const [place, setPlace] = useState("");
  const { error, pending, run } = useSubmit();
  return (
    <form
      method="post"
      className="grid gap-3 sm:grid-cols-3"
      aria-labelledby={`${uid}-h`}
      onSubmit={(e) => {
        e.preventDefault();
        run(() => proposeSwapSession({ swapId, startsAt, minutes, place }), () => {
          setStartsAt("");
          setPlace("");
        });
      }}
    >
      <h3 id={`${uid}-h`} className="text-h4 sm:col-span-3">
        Propose a session
      </h3>
      <div className="flex flex-col gap-2">
        <Label htmlFor={`${uid}-at`}>When</Label>
        <Input id={`${uid}-at`} type="datetime-local" value={startsAt} onChange={(e) => setStartsAt(e.target.value)} required data-testid="session-at" />
      </div>
      <div className="flex flex-col gap-2">
        <Label htmlFor={`${uid}-len`}>Length</Label>
        <select id={`${uid}-len`} className={cn(controlBase, "h-11")} value={minutes} onChange={(e) => setMinutes(e.target.value)}>
          {[30, 45, 60, 90, 120, 180].map((m) => (
            <option key={m} value={m}>
              {m < 60 ? `${m} min` : `${m / 60} h`}
            </option>
          ))}
        </select>
      </div>
      <div className="flex flex-col gap-2">
        <Label htmlFor={`${uid}-place`}>Where</Label>
        <Input id={`${uid}-place`} value={place} onChange={(e) => setPlace(e.target.value)} maxLength={200} placeholder="Library, or a call link" required data-testid="session-place" />
      </div>
      {error ? <FieldError className="sm:col-span-3">{error}</FieldError> : null}
      <Button type="submit" loading={pending} className="justify-self-start" data-testid="session-propose">
        Propose
      </Button>
    </form>
  );
}

/** "Did your session with Ayesha happen?" Yes (length, optional thank-you note) or No (a reason). */
export function ConfirmSessionForm({ sessionId, teacher, minutes }: { sessionId: string; teacher: string; minutes: number }) {
  const uid = useId();
  const [happened, setHappened] = useState<"yes" | "no">("yes");
  const [length, setLength] = useState(String(minutes));
  const [reason, setReason] = useState<string>("teacher_absent");
  const [note, setNote] = useState("");
  const { error, pending, run } = useSubmit();
  return (
    <form
      method="post"
      className="flex flex-col gap-3"
      onSubmit={(e) => {
        e.preventDefault();
        run(() =>
          confirmSwapSession(
            happened === "yes" ? { sessionId, happened: true, minutes: length, note } : { sessionId, happened: false, reason },
          ),
        );
      }}
    >
      <fieldset className="flex flex-col gap-2">
        <legend className="font-semibold">Did your session with {teacher} happen?</legend>
        <div className="flex gap-4">
          {(["yes", "no"] as const).map((v) => (
            <label key={v} className="inline-flex items-center gap-2">
              <input type="radio" name={`${uid}-h`} value={v} checked={happened === v} onChange={() => setHappened(v)} className="size-5 accent-[var(--primary)]" />
              {v === "yes" ? "Yes" : "No"}
            </label>
          ))}
        </div>
      </fieldset>
      {happened === "yes" ? (
        <>
          <div className="flex flex-col gap-2">
            <Label htmlFor={`${uid}-len`}>How long was it? (minutes)</Label>
            <Input id={`${uid}-len`} type="number" min={15} max={240} step={5} value={length} onChange={(e) => setLength(e.target.value)} className="w-32" data-testid="confirm-minutes" />
          </div>
          <div className="flex flex-col gap-2">
            <Label htmlFor={`${uid}-note`}>A thank-you note (optional)</Label>
            <Textarea id={`${uid}-note`} value={note} onChange={(e) => setNote(e.target.value)} maxLength={280} rows={2} aria-describedby={`${uid}-note-h`} data-testid="confirm-note" />
            <HelperText id={`${uid}-note-h`}>Up to 280 characters. It shows on {teacher}&apos;s profile once they approve it. No ratings, no stars.</HelperText>
          </div>
        </>
      ) : (
        <div className="flex flex-col gap-2">
          <Label htmlFor={`${uid}-why`}>What happened?</Label>
          <select id={`${uid}-why`} className={cn(controlBase, "h-11")} value={reason} onChange={(e) => setReason(e.target.value)}>
            {NO_SHOW_REASONS.map((r) => (
              <option key={r.value} value={r.value}>
                {r.label}
              </option>
            ))}
          </select>
        </div>
      )}
      {error ? <FieldError>{error}</FieldError> : null}
      <Button type="submit" loading={pending} className="self-start" data-testid="confirm-session">
        Save
      </Button>
    </form>
  );
}
