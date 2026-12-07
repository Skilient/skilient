"use client";

import { DotsThree } from "@phosphor-icons/react/dist/ssr";
import { useRouter } from "next/navigation";
import { useEffect, useId, useRef, useState, useTransition } from "react";
import { FormAlert } from "@/components/auth/form-alert";
import { Button, Dialog, DialogClose, DialogContent, DialogFooter } from "@/components/ui";
import { blockUser, unfriend } from "@/lib/actions/friends";

/**
 * Compact `⋯` overflow menu for destructive relationship actions (UX-035): keeps Unfriend and Block
 * tucked away from the primary Message button, with confirmation dialogs before either runs.
 */
export function FriendOverflowMenu({
  username,
  fullName,
  showUnfriend,
}: {
  username: string;
  fullName: string;
  showUnfriend: boolean;
}) {
  const router = useRouter();
  const menuId = useId();
  const root = useRef<HTMLDivElement>(null);
  const [menuOpen, setMenuOpen] = useState(false);
  const [confirmKind, setConfirmKind] = useState<"unfriend" | "block" | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();
  const first = fullName.split(" ")[0] || fullName;

  useEffect(() => {
    if (!menuOpen) return;
    const onDown = (e: PointerEvent) => {
      if (root.current && !root.current.contains(e.target as Node)) setMenuOpen(false);
    };
    const onKey = (e: KeyboardEvent) => {
      if (e.key === "Escape") setMenuOpen(false);
    };
    document.addEventListener("pointerdown", onDown);
    document.addEventListener("keydown", onKey);
    return () => {
      document.removeEventListener("pointerdown", onDown);
      document.removeEventListener("keydown", onKey);
    };
  }, [menuOpen]);

  function openConfirm(kind: "unfriend" | "block") {
    setMenuOpen(false);
    setError(null);
    setConfirmKind(kind);
  }

  function runConfirmed() {
    if (!confirmKind) return;
    setError(null);
    startTransition(async () => {
      const result = confirmKind === "unfriend" ? await unfriend(username) : await blockUser(username);
      if (result.ok) {
        setConfirmKind(null);
        router.refresh();
      } else {
        setError(result.message);
      }
    });
  }

  return (
    <>
      <div ref={root} className="relative">
        <Button
          type="button"
          variant="ghost"
          size="sm"
          aria-label={`More actions for ${fullName}`}
          aria-expanded={menuOpen}
          aria-controls={menuId}
          aria-haspopup="menu"
          onClick={() => setMenuOpen((o) => !o)}
          data-testid="friend-overflow-trigger"
        >
          <DotsThree aria-hidden weight="bold" className="size-5" />
        </Button>
        {menuOpen ? (
          <div
            id={menuId}
            role="menu"
            className="absolute top-11 right-0 z-40 flex min-w-44 flex-col gap-1 rounded-lg border border-border-default bg-bg-elevated p-1.5 shadow-[var(--raised-l)]"
            data-testid="friend-overflow-menu"
          >
            {showUnfriend ? (
              <button
                type="button"
                role="menuitem"
                onClick={() => openConfirm("unfriend")}
                className="flex min-h-10 w-full items-center rounded-md px-3 text-left text-body-sm font-semibold text-text-primary hover:bg-bg-subtle"
              >
                Unfriend
              </button>
            ) : null}
            <button
              type="button"
              role="menuitem"
              onClick={() => openConfirm("block")}
              className="flex min-h-10 w-full items-center rounded-md px-3 text-left text-body-sm font-semibold text-text-error hover:bg-bg-subtle"
            >
              Block
            </button>
          </div>
        ) : null}
      </div>

      <Dialog open={confirmKind !== null} onOpenChange={(o) => !o && setConfirmKind(null)}>
        <DialogContent
          title={confirmKind === "unfriend" ? `Unfriend ${fullName}?` : `Block ${fullName}?`}
          description={
            confirmKind === "unfriend"
              ? "You'll go back to being strangers. Either of you can send a new request later."
              : `You'll stop seeing each other's profiles, posts and ventures, and any friendship or request between you ends. ${first} isn't told. In a venture you share, you'll see each other only as "Blocked member".`
          }
        >
          {error ? <FormAlert>{error}</FormAlert> : null}
          <DialogFooter>
            <DialogClose asChild>
              <Button variant="ghost">Cancel</Button>
            </DialogClose>
            <Button variant="danger" loading={pending} onClick={runConfirmed}>
              {confirmKind === "unfriend" ? "Unfriend" : "Block"}
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </>
  );
}
