"use client";

import * as DialogPrimitive from "@radix-ui/react-dialog";
import { CaretLeft, CaretRight, ChatCircle, SidebarSimple, X } from "@phosphor-icons/react";
import type { Route } from "next";
import Link from "next/link";
import { useRouter } from "next/navigation";
import { useCallback, useEffect, useRef, useState, type ReactNode } from "react";
import { cn } from "@/lib/cn";

export interface ViewerImage {
  url: string;
  width: number;
  height: number;
}

type Close = { kind: "back" } | { kind: "link"; href: string } | { kind: "callback"; onClose: () => void };

/**
 * The photo viewer (scope 7). The image fills the dark stage; arrows, arrow keys or a swipe move between a post's
 * photos; pinch, double-tap or double-click zooms. With `panel` (a post's author, text and comments) it sits in a
 * 360 px column on the right that can be hidden, or in a bottom sheet behind "Comments (n)" on phones. The images'
 * own URLs are only ever `src`: nothing opens them in a tab.
 */
function Stage({
  images,
  start,
  title,
  panel,
  commentCount,
  close,
  onIndex,
}: {
  images: ViewerImage[];
  start: number;
  title: string;
  panel?: ReactNode;
  commentCount?: number;
  close: Close;
  onIndex?: (i: number) => void;
}) {
  const [index, setIndex] = useState(Math.min(Math.max(start, 0), images.length - 1));
  const [sideOpen, setSideOpen] = useState(true);
  const [sheetOpen, setSheetOpen] = useState(false);
  const [zoom, setZoom] = useState({ scale: 1, x: 0, y: 0 });
  const pointers = useRef(new Map<number, { x: number; y: number }>());
  const gesture = useRef<{ x: number; y: number; dist: number; scale: number; ox: number; oy: number } | null>(null);
  const lastTap = useRef(0);
  const router = useRouter();
  const many = images.length > 1;
  const image = images[index]!;

  const doClose = useCallback(() => {
    if (close.kind === "back") router.back();
    else if (close.kind === "link") router.push(close.href as Route);
    else close.onClose();
  }, [close, router]);

  const go = useCallback(
    (next: number) => {
      if (!many) return;
      const i = (next + images.length) % images.length;
      setIndex(i);
      setZoom({ scale: 1, x: 0, y: 0 });
      onIndex?.(i);
    },
    [images.length, many, onIndex],
  );

  useEffect(() => {
    const onKey = (e: KeyboardEvent) => {
      const t = e.target as HTMLElement | null;
      if (t && (t.isContentEditable || ["INPUT", "TEXTAREA", "SELECT"].includes(t.tagName))) return;
      if (e.key === "ArrowRight") go(index + 1);
      else if (e.key === "ArrowLeft") go(index - 1);
      else return;
      e.preventDefault();
    };
    window.addEventListener("keydown", onKey);
    return () => window.removeEventListener("keydown", onKey);
  }, [go, index]);

  const distance = () => {
    const [a, b] = [...pointers.current.values()];
    return a && b ? Math.hypot(a.x - b.x, a.y - b.y) : 0;
  };

  const onPointerDown = (e: React.PointerEvent) => {
    if ((e.target as HTMLElement).closest("button, a")) return;
    (e.currentTarget as HTMLElement).setPointerCapture(e.pointerId);
    pointers.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
    gesture.current = { x: e.clientX, y: e.clientY, dist: distance(), scale: zoom.scale, ox: zoom.x, oy: zoom.y };
  };

  const onPointerMove = (e: React.PointerEvent) => {
    if (!pointers.current.has(e.pointerId) || !gesture.current) return;
    pointers.current.set(e.pointerId, { x: e.clientX, y: e.clientY });
    const g = gesture.current;
    if (pointers.current.size === 2 && g.dist > 0) {
      const scale = Math.min(4, Math.max(1, (g.scale * distance()) / g.dist));
      setZoom((z) => ({ ...z, scale, ...(scale === 1 ? { x: 0, y: 0 } : {}) }));
    } else if (pointers.current.size === 1 && zoom.scale > 1) {
      setZoom((z) => ({ ...z, x: g.ox + e.clientX - g.x, y: g.oy + e.clientY - g.y }));
    }
  };

  const onPointerUp = (e: React.PointerEvent) => {
    const g = gesture.current;
    const wasPinch = pointers.current.size > 1;
    pointers.current.delete(e.pointerId);
    if (pointers.current.size > 0) {
      // One finger left after a pinch: start panning from here.
      const [rest] = [...pointers.current.values()];
      if (rest) gesture.current = { x: rest.x, y: rest.y, dist: 0, scale: zoom.scale, ox: zoom.x, oy: zoom.y };
      return;
    }
    gesture.current = null;
    if (!g || wasPinch || zoom.scale > 1) return;
    const dx = e.clientX - g.x;
    const dy = e.clientY - g.y;
    if (Math.abs(dx) > 50 && Math.abs(dx) > Math.abs(dy)) go(index + (dx < 0 ? 1 : -1));
    else if (dy > 90 && Math.abs(dy) > Math.abs(dx)) doClose();
    else if (Math.abs(dx) < 10 && Math.abs(dy) < 10 && e.pointerType !== "mouse") {
      // A double tap zooms in and out.
      if (e.timeStamp - lastTap.current < 300) toggleZoom();
      lastTap.current = e.timeStamp;
    }
  };

  const toggleZoom = () => setZoom((z) => (z.scale > 1 ? { scale: 1, x: 0, y: 0 } : { scale: 2, x: 0, y: 0 }));

  const iconButton =
    "inline-flex size-[44px] items-center justify-center rounded-full bg-white/10 text-white transition-colors hover:bg-white/20 focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-white";

  const closeControl =
    close.kind === "link" ? (
      <Link href={close.href as Route} aria-label="Close photo" className={iconButton} data-testid="photo-close">
        <X aria-hidden weight="bold" className="size-5" />
      </Link>
    ) : (
      <button type="button" aria-label="Close photo" className={iconButton} onClick={doClose} data-testid="photo-close">
        <X aria-hidden weight="bold" className="size-5" />
      </button>
    );

  return (
    <div className="flex h-full w-full bg-[#0b0a09] text-white" data-testid="photo-viewer">
      <div className="relative flex min-w-0 flex-1 flex-col">
        <div className="absolute inset-x-0 top-0 z-10 flex items-center justify-between gap-2 p-3">
          {closeControl}
          {many ? (
            <p className="rounded-full bg-black/40 px-3 py-1 font-mono text-caption" aria-live="polite" data-testid="photo-counter">
              {index + 1} / {images.length}
            </p>
          ) : (
            <span />
          )}
          {panel ? (
            <button
              type="button"
              className={cn(iconButton, "max-md:hidden")}
              aria-pressed={sideOpen}
              aria-label={sideOpen ? "Hide comments" : "Show comments"}
              onClick={() => setSideOpen((o) => !o)}
              data-testid="photo-panel-toggle"
            >
              <SidebarSimple aria-hidden weight="bold" className="size-5 -scale-x-100" />
            </button>
          ) : (
            <span />
          )}
        </div>

        <div
          className="relative flex min-h-0 flex-1 touch-none items-center justify-center overflow-hidden select-none"
          onPointerDown={onPointerDown}
          onPointerMove={onPointerMove}
          onPointerUp={onPointerUp}
          onPointerCancel={onPointerUp}
          onDoubleClick={toggleZoom}
        >
          {/* eslint-disable-next-line @next/next/no-img-element -- user image from our public bucket, already sized */}
          <img
            key={image.url}
            src={image.url}
            alt={many ? `${title}, photo ${index + 1} of ${images.length}` : title}
            width={image.width || undefined}
            height={image.height || undefined}
            draggable={false}
            className={cn("max-h-full max-w-full object-contain", zoom.scale > 1 ? "cursor-grab" : "cursor-zoom-in")}
            style={{ transform: `translate(${zoom.x}px, ${zoom.y}px) scale(${zoom.scale})` }}
            data-testid="photo-image"
          />
        </div>

        {many ? (
          <>
            <button
              type="button"
              aria-label="Previous photo"
              className={cn(iconButton, "absolute top-1/2 left-3 -translate-y-1/2 max-sm:hidden")}
              onClick={() => go(index - 1)}
              data-testid="photo-prev"
            >
              <CaretLeft aria-hidden weight="bold" className="size-5" />
            </button>
            <button
              type="button"
              aria-label="Next photo"
              className={cn(iconButton, "absolute top-1/2 right-3 -translate-y-1/2 max-sm:hidden")}
              onClick={() => go(index + 1)}
              data-testid="photo-next"
            >
              <CaretRight aria-hidden weight="bold" className="size-5" />
            </button>
          </>
        ) : null}

        {panel ? (
          <div className="flex justify-center p-3 pb-[max(env(safe-area-inset-bottom),0.75rem)] md:hidden">
            <button
              type="button"
              className="inline-flex min-h-[44px] items-center gap-2 rounded-full bg-white/10 px-4 text-body-sm font-semibold text-white hover:bg-white/20"
              aria-expanded={sheetOpen}
              aria-controls="photo-panel"
              onClick={() => setSheetOpen(true)}
              data-testid="photo-comments-open"
            >
              <ChatCircle aria-hidden weight="bold" className="size-4" />
              Comments{commentCount ? ` (${commentCount})` : ""}
            </button>
          </div>
        ) : null}
      </div>

      {panel ? (
        <>
          {sheetOpen ? <button type="button" aria-label="Close comments" className="fixed inset-0 z-10 bg-black/40 md:hidden" onClick={() => setSheetOpen(false)} /> : null}
          <aside
            id="photo-panel"
            aria-label="Post and comments"
            className={cn(
              "bg-bg-surface text-text-primary",
              // Phones: a bottom sheet. Wider screens: the column on the right, which can be hidden.
              "max-md:fixed max-md:inset-x-0 max-md:bottom-0 max-md:z-20 max-md:max-h-[80dvh] max-md:rounded-t-2xl max-md:motion-safe:transition-transform",
              sheetOpen ? "max-md:translate-y-0" : "max-md:invisible max-md:translate-y-full",
              "md:flex md:h-full md:w-[360px] md:shrink-0 md:flex-col md:border-l md:border-white/10",
              !sideOpen && "md:hidden",
            )}
            data-testid="photo-panel"
          >
            <div className="flex justify-end p-2 md:hidden">
              <button type="button" className="inline-flex size-[44px] items-center justify-center rounded-full text-text-secondary hover:text-text-primary" aria-label="Close comments" onClick={() => setSheetOpen(false)}>
                <X aria-hidden weight="bold" className="size-5" />
              </button>
            </div>
            <div className="max-h-[calc(80dvh-3.75rem)] overflow-y-auto overscroll-contain px-4 pb-6 md:max-h-none md:flex-1 md:pt-4">{panel}</div>
          </aside>
        </>
      ) : null}
    </div>
  );
}

/** Opened over the page it came from (the intercepted route): Back, Esc or Close returns there. */
export function PhotoModal({ postId, ...props }: { postId: string; images: ViewerImage[]; start: number; title: string; panel?: ReactNode; commentCount?: number }) {
  const router = useRouter();
  return (
    <DialogPrimitive.Root open onOpenChange={(open) => (open ? undefined : router.back())}>
      <DialogPrimitive.Portal>
        <DialogPrimitive.Overlay className="fixed inset-0 z-50 bg-black/80" />
        <DialogPrimitive.Content className="fixed inset-0 z-50 outline-none" aria-describedby={undefined}>
          <DialogPrimitive.Title className="sr-only">{props.title}</DialogPrimitive.Title>
          <Stage {...props} close={{ kind: "back" }} onIndex={(i) => window.history.replaceState(window.history.state, "", `/post/${postId}/photo/${i + 1}`)} />
        </DialogPrimitive.Content>
      </DialogPrimitive.Portal>
    </DialogPrimitive.Root>
  );
}

/** The photo's own page (a shared link, or a refresh): Close goes to the post. */
export function PhotoPage({ postId, ...props }: { postId: string; images: ViewerImage[]; start: number; title: string; panel?: ReactNode; commentCount?: number }) {
  return (
    <main id="main-content" tabIndex={-1} className="fixed inset-0 z-50 outline-none">
      <h1 className="sr-only">{props.title}</h1>
      <Stage {...props} close={{ kind: "link", href: `/post/${postId}` }} onIndex={(i) => window.history.replaceState(window.history.state, "", `/post/${postId}/photo/${i + 1}`)} />
    </main>
  );
}

/**
 * The same viewer without comments, for images that have no page of their own (chat images, venture updates, event
 * covers): `children` is the thumbnail, which opens it.
 */
export function ImageLightbox({ images, start = 0, title, children, className }: { images: ViewerImage[]; start?: number; title: string; children: ReactNode; className?: string }) {
  const [open, setOpen] = useState(false);
  return (
    <DialogPrimitive.Root open={open} onOpenChange={setOpen}>
      <DialogPrimitive.Trigger className={cn("block cursor-zoom-in rounded-md focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring", className)} aria-label={`Open ${title}`} data-testid="lightbox-open">
        {children}
      </DialogPrimitive.Trigger>
      <DialogPrimitive.Portal>
        <DialogPrimitive.Overlay className="fixed inset-0 z-50 bg-black/80" />
        <DialogPrimitive.Content className="fixed inset-0 z-50 outline-none" aria-describedby={undefined}>
          <DialogPrimitive.Title className="sr-only">{title}</DialogPrimitive.Title>
          <Stage images={images} start={start} title={title} close={{ kind: "callback", onClose: () => setOpen(false) }} />
        </DialogPrimitive.Content>
      </DialogPrimitive.Portal>
    </DialogPrimitive.Root>
  );
}
