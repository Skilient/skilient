"use client";

import type { Route } from "next";
import { usePathname, useRouter } from "next/navigation";
import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { ConfirmDialog } from "@/components/ui/confirm-dialog";

type SetDirtyFn = (key: string, dirty: boolean) => void;

const UnsavedContext = createContext<SetDirtyFn | null>(null);

/**
 * Guards against leaving a page with unsaved edits (UX-018, UX-043, UX-049):
 * warns on browser unload (`beforeunload`) and intercepts in-app link clicks with
 * an accessible ConfirmDialog rather than silently dropping edits.
 */
export function UnsavedChangesGuard({ dirty, labels = [] }: { dirty: boolean; labels?: string[] }) {
  const router = useRouter();
  const pathname = usePathname();
  const [pendingHref, setPendingHref] = useState<string | null>(null);
  const bypassRef = useRef(false);

  useEffect(() => {
    if (!dirty) return;
    const onBeforeUnload = (e: BeforeUnloadEvent) => {
      if (bypassRef.current) return;
      e.preventDefault();
      e.returnValue = "";
    };
    const onClick = (e: MouseEvent) => {
      if (bypassRef.current || e.defaultPrevented || e.button !== 0 || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
      const target = e.target as Element | null;
      const anchor = target?.closest("a[href]") as HTMLAnchorElement | null;
      if (!anchor) return;
      if (anchor.target && anchor.target !== "_self") return;
      if (anchor.hasAttribute("download")) return;
      const rawHref = anchor.getAttribute("href");
      if (!rawHref || rawHref.startsWith("#") || rawHref.startsWith("mailto:") || rawHref.startsWith("tel:")) return;
      let url: URL;
      try {
        url = new URL(anchor.href, window.location.href);
      } catch {
        return;
      }
      if (url.origin !== window.location.origin) return;
      if (url.pathname === pathname && url.search === window.location.search) return;
      e.preventDefault();
      e.stopPropagation();
      setPendingHref(`${url.pathname}${url.search}${url.hash}`);
    };
    window.addEventListener("beforeunload", onBeforeUnload);
    document.addEventListener("click", onClick, true);
    return () => {
      window.removeEventListener("beforeunload", onBeforeUnload);
      document.removeEventListener("click", onClick, true);
    };
  }, [dirty, pathname]);

  const description = labels.length
    ? `You have unsaved changes in ${labels.join(", ")}. Leaving now will drop them.`
    : "You have unsaved changes on this page. Leaving now will drop them.";

  return (
    <ConfirmDialog
      open={pendingHref !== null}
      onOpenChange={(open) => {
        if (!open) setPendingHref(null);
      }}
      title="Leave without saving?"
      description={description}
      confirmLabel="Leave page"
      cancelLabel="Stay"
      danger
      testId="unsaved-changes-dialog"
      onConfirm={() => {
        const href = pendingHref;
        bypassRef.current = true;
        setPendingHref(null);
        if (href) router.push(href as Route);
      }}
    />
  );
}

/**
 * Coordinates dirty state across multiple independent forms on one screen (e.g. /ventures/[id]/manage)
 * and shows a subtle banner listing which sections still need to be saved (UX-018).
 */
export function UnsavedChangesProvider({ children, showBanner = true }: { children: ReactNode; showBanner?: boolean }) {
  const [dirtyMap, setDirtyMap] = useState<Record<string, boolean>>({});
  const setDirty = useCallback((key: string, dirty: boolean) => {
    setDirtyMap((prev) => {
      if (Boolean(prev[key]) === dirty) return prev;
      if (!dirty) {
        const next = { ...prev };
        delete next[key];
        return next;
      }
      return { ...prev, [key]: true };
    });
  }, []);
  const dirtyKeys = useMemo(() => Object.keys(dirtyMap), [dirtyMap]);

  return (
    <UnsavedContext.Provider value={setDirty}>
      {showBanner && dirtyKeys.length > 0 ? (
        <div
          role="status"
          className="neu-well mb-6 flex flex-wrap items-center justify-between gap-2 border-l-4 border-accent px-4 py-3 text-body-sm"
          data-testid="unsaved-changes-banner"
        >
          <span>
            <strong className="font-semibold text-text-primary">Unsaved changes</strong> in {dirtyKeys.join(", ")}. Save each section before leaving.
          </span>
        </div>
      ) : null}
      {children}
      <UnsavedChangesGuard dirty={dirtyKeys.length > 0} labels={dirtyKeys} />
    </UnsavedContext.Provider>
  );
}

/** Register one form's dirty state with the enclosing UnsavedChangesProvider. */
export function useTrackDirty(key: string, dirty: boolean) {
  const setDirty = useContext(UnsavedContext);
  useEffect(() => {
    if (!setDirty) return;
    setDirty(key, dirty);
    return () => setDirty(key, false);
  }, [setDirty, key, dirty]);
}
