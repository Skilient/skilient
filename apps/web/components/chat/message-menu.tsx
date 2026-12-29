"use client";

/* Floating UI hands out ref setters and prop getters that the React compiler lint reads as ref access
   during render; they are the documented way to wire it and only run in event handlers and effects. */
/* eslint-disable react-hooks/refs */

import {
  autoUpdate,
  flip,
  FloatingFocusManager,
  FloatingPortal,
  offset,
  shift,
  useClick,
  useDismiss,
  useFloating,
  useInteractions,
  useListNavigation,
  useMergeRefs,
  useRole,
} from "@floating-ui/react";
import { DotsThree, type Icon } from "@phosphor-icons/react";
import { useRef, useState, type RefObject } from "react";
import { cn } from "@/lib/cn";

export interface MessageAction {
  key: string;
  label: string;
  icon: Icon;
  onSelect: () => void;
  danger?: boolean;
}

/**
 * Everything you can do with a message, behind the three dots beside its bubble (decisions 2026-12-29). With a mouse
 * the dots show on hover and on keyboard focus; on a touch screen they are always there. The menu is drawn in a portal
 * because the message list scrolls and would cut it off.
 */
export function MessageMenu({
  actions: offered,
  mine,
  triggerRef,
}: {
  /** In order; `false` for one that doesn't apply to this message. */
  actions: readonly (MessageAction | false)[];
  mine: boolean;
  triggerRef: RefObject<HTMLButtonElement | null>;
}) {
  const actions = offered.filter((a) => a !== false);
  const [open, setOpen] = useState(false);
  const [active, setActive] = useState<number | null>(null);
  const items = useRef<(HTMLButtonElement | null)[]>([]);
  const { refs, floatingStyles, context } = useFloating({
    open,
    onOpenChange: (next, _event, reason) => {
      setOpen(next);
      if (reason === "escape-key") triggerRef.current?.focus();
    },
    placement: mine ? "bottom-end" : "bottom-start",
    whileElementsMounted: autoUpdate,
    middleware: [offset(4), flip({ padding: 8 }), shift({ padding: 8 })],
  });
  const { getReferenceProps, getFloatingProps, getItemProps } = useInteractions([
    useClick(context),
    useDismiss(context),
    useRole(context, { role: "menu" }),
    useListNavigation(context, { listRef: items, activeIndex: active, onNavigate: setActive, loop: true }),
  ]);
  const ref = useMergeRefs([refs.setReference, triggerRef]);

  return (
    <>
      <button
        ref={ref}
        type="button"
        aria-label="Message options"
        className={cn(
          "inline-flex size-8 shrink-0 items-center justify-center rounded-full text-text-secondary transition-opacity duration-[140ms] hover:bg-bg-subtle hover:text-text-primary motion-reduce:transition-none",
          "pointer-fine:opacity-0 pointer-fine:group-hover/message:opacity-100 pointer-fine:focus-visible:opacity-100 pointer-fine:aria-expanded:opacity-100",
        )}
        data-testid="message-more"
        {...getReferenceProps()}
      >
        <DotsThree aria-hidden weight="bold" className="size-5" />
      </button>
      {open ? (
        // No focus guards (hidden but focusable markers, which axe refuses): Tab closes the menu instead of leaving it.
        <FloatingPortal preserveTabOrder={false}>
          <FloatingFocusManager context={context} modal={false} returnFocus={false} guards={false}>
            <div
              ref={refs.setFloating}
              style={floatingStyles}
              className="z-50 flex w-48 flex-col gap-0.5 rounded-lg bg-bg-elevated p-1.5 shadow-[var(--raised-l)] outline-none"
              data-testid="message-menu"
              {...getFloatingProps({
                onKeyDown: (e) => {
                  if (e.key !== "Tab") return;
                  e.preventDefault();
                  setOpen(false);
                  triggerRef.current?.focus();
                },
              })}
            >
              {actions.map((a, i) => (
                <button
                  key={a.key}
                  ref={(el) => {
                    items.current[i] = el;
                  }}
                  type="button"
                  role="menuitem"
                  tabIndex={active === i ? 0 : -1}
                  className={cn(
                    "flex min-h-10 w-full items-center gap-2.5 rounded-md px-3 text-left text-body-sm font-medium hover:bg-bg-subtle focus-visible:bg-bg-subtle",
                    a.danger ? "text-text-error" : "text-text-primary",
                  )}
                  {...getItemProps({
                    onClick: () => {
                      setOpen(false);
                      // Back to the dots first; an action that needs focus elsewhere (Reply, Edit, Report) takes it from there.
                      triggerRef.current?.focus();
                      a.onSelect();
                    },
                  })}
                >
                  <a.icon aria-hidden weight="bold" className="size-4 shrink-0" />
                  {a.label}
                </button>
              ))}
            </div>
          </FloatingFocusManager>
        </FloatingPortal>
      ) : null}
    </>
  );
}
