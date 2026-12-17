"use client";

import { CalendarPlus, ChatCircleText, DotsThree, GearSix, SignOut } from "@phosphor-icons/react";
import type { Route } from "next";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useEffect, useId, useRef, useState } from "react";
import { ReportButton } from "@/components/reports/report-button";
import { Badge, Button, buttonClass, ConfirmDialog, useOptionalToast } from "@/components/ui";
import { followSociety, joinSociety, leaveSociety } from "@/lib/actions/societies";
import { safeAction } from "@/lib/actions/safe-call";
import { cn } from "@/lib/cn";

export interface SocietyHeaderActionsProps {
  societyId: string;
  slug: string;
  name: string;
  following: boolean;
  myRole: "president" | "officer" | "member" | null;
  officer: boolean;
  joinRequested: boolean;
  membershipMode: string;
  chatThreadId?: string | null;
}

/**
 * Society header actions (UX-064, UX-135):
 * - "Following" reveals "Unfollow" on hover/focus without shifting layout, with an Undo toast on unfollow
 *   and a confirmation toast on follow.
 * - Join / Ask to join shows a confirmation toast ("You joined <name>." / "Join request sent.").
 * - "Leave" lives inside a compact `⋯` menu away from Follow/Following and confirms via ConfirmDialog.
 */
export function SocietyHeaderActions({
  societyId,
  slug,
  name,
  following,
  myRole,
  officer,
  joinRequested,
  membershipMode,
  chatThreadId,
}: SocietyHeaderActionsProps) {
  const router = useRouter();
  const toast = useOptionalToast();
  const menuId = useId();
  const triggerId = useId();
  const menuRoot = useRef<HTMLDivElement>(null);
  const triggerRef = useRef<HTMLButtonElement>(null);

  const [menuOpen, setMenuOpen] = useState(false);
  const [confirmLeave, setConfirmLeave] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [busy, setBusy] = useState<"follow" | "join" | "leave" | null>(null);

  useEffect(() => {
    if (!menuOpen) return;
    const onPointerDown = (e: PointerEvent) => {
      if (menuRoot.current && !menuRoot.current.contains(e.target as Node)) setMenuOpen(false);
    };
    const onKeyDown = (e: KeyboardEvent) => {
      if (e.key === "Escape") {
        setMenuOpen(false);
        triggerRef.current?.focus();
      }
    };
    document.addEventListener("pointerdown", onPointerDown);
    document.addEventListener("keydown", onKeyDown);
    return () => {
      document.removeEventListener("pointerdown", onPointerDown);
      document.removeEventListener("keydown", onKeyDown);
    };
  }, [menuOpen]);

  const handleFollowToggle = async () => {
    if (busy) return;
    setError(null);
    setBusy("follow");
    const nextOn = !following;
    try {
      const r = await safeAction(() => followSociety({ societyId, on: nextOn }));
      if (!r.ok) {
        setError(r.message);
        return;
      }
      if (nextOn) {
        toast({ title: `Following ${name}.`, tone: "success" });
      } else {
        toast({
          title: `Unfollowed ${name}`,
          tone: "info",
          duration: 6000,
          undo: {
            label: "Undo",
            onUndo: () => {
              void safeAction(() => followSociety({ societyId, on: true })).then((undoRes) => {
                if (undoRes.ok) router.refresh();
                else toast({ title: undoRes.message, tone: "error" });
              });
            },
          },
        });
      }
      router.refresh();
    } finally {
      setBusy(null);
    }
  };

  const handleJoin = async () => {
    if (busy) return;
    setError(null);
    setBusy("join");
    try {
      const r = await safeAction(() => joinSociety({ societyId }));
      if (!r.ok) {
        setError(r.message);
        return;
      }
      const joined = r.data === "member" || membershipMode === "open";
      toast({
        title: joined ? `You joined ${name}.` : "Join request sent.",
        tone: "success",
      });
      router.refresh();
    } finally {
      setBusy(null);
    }
  };

  const handleLeave = async () => {
    if (busy) return;
    setError(null);
    setBusy("leave");
    try {
      const r = await safeAction(() => leaveSociety({ societyId }));
      if (!r.ok) {
        setError(r.message);
        return;
      }
      setConfirmLeave(false);
      toast({ title: `You left ${name}.`, tone: "info" });
      router.refresh();
    } finally {
      setBusy(null);
    }
  };

  const canLeave = myRole === "member";

  return (
    <div className="flex flex-col items-start gap-1 sm:items-end">
      <div className="flex flex-wrap items-center gap-2">
        <Button
          type="button"
          variant={following ? "ghost" : "secondary"}
          size="sm"
          loading={busy === "follow"}
          data-testid="follow-society"
          aria-label={following ? `Following ${name}, click to unfollow` : `Follow ${name}`}
          className={cn(following && "group hover:border-error/40 hover:text-text-error focus-visible:text-text-error")}
          onClick={() => void handleFollowToggle()}
        >
          {following ? (
            <span className="inline-grid">
              <span className="col-start-1 row-start-1 group-hover:invisible group-focus-visible:invisible">Following</span>
              <span className="invisible col-start-1 row-start-1 text-text-error group-hover:visible group-focus-visible:visible">Unfollow</span>
            </span>
          ) : (
            "Follow"
          )}
        </Button>

        {myRole ? null : joinRequested ? (
          <Badge tone="info">Join request sent</Badge>
        ) : membershipMode === "inductions" ? (
          <Link href={`/societies/${slug}?tab=inductions` as Route} className={buttonClass("primary", "sm")}>
            Apply in a round
          </Link>
        ) : (
          <Button type="button" variant="primary" size="sm" loading={busy === "join"} data-testid="join-society" onClick={() => void handleJoin()}>
            {membershipMode === "open" ? "Join" : "Ask to join"}
          </Button>
        )}

        {chatThreadId ? (
          <Link href={`/chat/${chatThreadId}` as Route} className={buttonClass("secondary", "sm")} data-testid="open-society-chat">
            <ChatCircleText aria-hidden weight="bold" className="size-4" />
            Society chat
          </Link>
        ) : null}

        {officer ? (
          <>
            <Link href={`/societies/${slug}/manage` as Route} className={buttonClass("secondary", "sm")} data-testid="manage-society">
              <GearSix aria-hidden weight="bold" className="size-4" />
              Manage
            </Link>
            <Link href={`/societies/${slug}/events/new` as Route} className={buttonClass("accent", "sm")} data-testid="create-event">
              <CalendarPlus aria-hidden weight="bold" className="size-4" />
              Create event
            </Link>
          </>
        ) : (
          <ReportButton targetType="society" targetId={societyId} compact />
        )}

        {canLeave ? (
          <div ref={menuRoot} className="relative">
            <button
              ref={triggerRef}
              id={triggerId}
              type="button"
              aria-label={`More actions for ${name}`}
              aria-haspopup="menu"
              aria-expanded={menuOpen}
              aria-controls={menuId}
              onClick={() => setMenuOpen((o) => !o)}
              className="neu-icon-btn"
              data-testid="society-more"
            >
              <DotsThree aria-hidden weight="bold" className="size-5" />
            </button>
            <div
              id={menuId}
              role="menu"
              aria-labelledby={triggerId}
              hidden={!menuOpen}
              className={cn(
                "absolute right-0 top-12 z-20 w-48 flex-col gap-1 rounded-lg bg-bg-elevated p-2 shadow-[var(--raised-l)]",
                menuOpen ? "flex" : "hidden",
              )}
            >
              <Button
                role="menuitem"
                type="button"
                variant="ghost"
                size="sm"
                className="justify-start rounded-md text-text-error hover:text-text-error"
                data-testid="leave-society"
                onClick={() => {
                  setMenuOpen(false);
                  setError(null);
                  setConfirmLeave(true);
                }}
              >
                <SignOut aria-hidden weight="bold" className="size-4" />
                Leave society
              </Button>
            </div>
          </div>
        ) : null}
      </div>

      {error && !confirmLeave ? (
        <span role="alert" className="text-caption text-text-error">
          {error}
        </span>
      ) : null}

      <ConfirmDialog
        open={confirmLeave}
        onOpenChange={(next) => {
          setConfirmLeave(next);
          if (!next) setError(null);
        }}
        title={`Leave ${name}?`}
        description="You'll stop being a member of this society. You can rejoin later if membership is open."
        confirmLabel="Leave"
        danger
        loading={busy === "leave"}
        error={confirmLeave ? error : null}
        onConfirm={() => void handleLeave()}
      />
    </div>
  );
}
