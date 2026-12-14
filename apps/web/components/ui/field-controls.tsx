"use client";

import {
  forwardRef,
  useEffect,
  useLayoutEffect,
  useRef,
  type ChangeEvent,
  type ForwardedRef,
  type InputHTMLAttributes,
  type MutableRefObject,
  type TextareaHTMLAttributes,
} from "react";
import { cn } from "@/lib/cn";
import { controlBase } from "./field-styles";

const useIsomorphicLayoutEffect = typeof window !== "undefined" ? useLayoutEffect : useEffect;

function assignRef<T>(ref: ForwardedRef<T>, value: T | null) {
  if (typeof ref === "function") ref(value);
  else if (ref) (ref as MutableRefObject<T | null>).current = value;
}

/**
 * Syncs text typed (or browser-autofilled) into an SSR input/textarea before React hydrates.
 * React 19 keeps the live DOM `.value` during initial hydration, but the first post-hydration
 * state update would otherwise overwrite it back to the initial `value` prop (`""`).
 */
function usePreHydrationValueSync<T extends HTMLInputElement | HTMLTextAreaElement>(
  innerRef: MutableRefObject<T | null>,
  value: InputHTMLAttributes<HTMLInputElement>["value"],
  onChange: ((e: ChangeEvent<T>) => void) | undefined,
) {
  const initialValueRef = useRef(value);
  const initialOnChangeRef = useRef(onChange);

  useIsomorphicLayoutEffect(() => {
    const el = innerRef.current;
    const handler = initialOnChangeRef.current;
    if (!el || initialValueRef.current === undefined || !handler) return;
    const expected = Array.isArray(initialValueRef.current) ? initialValueRef.current.join(",") : String(initialValueRef.current ?? "");
    if (el.value !== expected) {
      handler({
        target: el,
        currentTarget: el,
        type: "change",
        bubbles: true,
        cancelable: false,
        defaultPrevented: false,
        isTrusted: false,
        preventDefault() {},
        stopPropagation() {},
      } as unknown as ChangeEvent<T>);
    }
  }, [innerRef]);
}

export const Input = forwardRef<HTMLInputElement, InputHTMLAttributes<HTMLInputElement>>(function Input(
  { className, value, onChange, ...props },
  ref,
) {
  const innerRef = useRef<HTMLInputElement | null>(null);
  usePreHydrationValueSync(innerRef, value, onChange);
  return (
    <input
      ref={(node) => {
        innerRef.current = node;
        assignRef(ref, node);
      }}
      value={value}
      onChange={onChange}
      className={cn(controlBase, "min-h-12 py-2", className)}
      {...props}
    />
  );
});

export const Textarea = forwardRef<HTMLTextAreaElement, TextareaHTMLAttributes<HTMLTextAreaElement>>(function Textarea(
  { className, rows = 4, value, onChange, ...props },
  ref,
) {
  const innerRef = useRef<HTMLTextAreaElement | null>(null);
  usePreHydrationValueSync(innerRef, value, onChange);
  return (
    <textarea
      ref={(node) => {
        innerRef.current = node;
        assignRef(ref, node);
      }}
      rows={rows}
      value={value}
      onChange={onChange}
      className={cn(controlBase, "min-h-24 py-3", className)}
      {...props}
    />
  );
});
