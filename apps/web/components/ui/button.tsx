import { Slot } from "@radix-ui/react-slot";
import { Check } from "@phosphor-icons/react/dist/ssr";
import { forwardRef, type ButtonHTMLAttributes, type ReactNode } from "react";
import { cn } from "@/lib/cn";

export type ButtonVariant = "primary" | "secondary" | "accent" | "ghost" | "tertiary" | "danger";
export type ButtonSize = "sm" | "md" | "lg";

/**
 * The brief's button (app/(marketing)/CLAUDE.md §3): a pill, raised at rest, inset when pressed in
 * 140 ms. One primary per view, in signal orange with ink text; secondary is a raised surface pill;
 * tertiary a 1 px hairline; accent the one ink object; danger a hairline in the error colour, kept
 * away from orange. Disabled is flat with concrete text and `aria-disabled`.
 */
const variants: Record<ButtonVariant, string> = {
  primary:
    "border border-[var(--selected-border)] bg-[var(--accent-fill)] text-text-on-primary shadow-[var(--button-shadow-primary)] hover:bg-[var(--accent-hover)] hover:shadow-[var(--button-shadow-primary-hover)] hover:-translate-y-px active:scale-[0.98] active:shadow-[var(--button-shadow-primary-pressed)]",
  secondary:
    "border border-[var(--glass-border)] bg-[var(--glass-bg)] backdrop-blur-md text-text-primary shadow-[var(--button-shadow)] hover:border-[var(--glass-border-hover)] hover:-translate-y-px active:scale-[0.98] active:shadow-[var(--button-shadow-pressed)]",
  accent:
    "border border-[var(--selected-border)] bg-accent text-text-on-accent shadow-[var(--button-shadow-primary)] hover:bg-accent-hover hover:shadow-[var(--button-shadow-primary-hover)] hover:-translate-y-px active:scale-[0.98] active:shadow-[var(--button-shadow-primary-pressed)]",
  ghost:
    "text-text-primary hover:bg-[var(--unselected-bg)] active:scale-[0.98] active:shadow-[var(--button-shadow-pressed)]",
  tertiary:
    "border border-[var(--glass-border)] text-text-primary hover:border-[var(--glass-border-hover)] hover:bg-[var(--unselected-bg)] active:scale-[0.98]",
  // Error styling stays away from the primary button look (PRD 9.5): outlined, not filled.
  danger: "border border-error/70 bg-transparent text-text-error hover:bg-error/10 active:scale-[0.98]",
};

const sizes: Record<ButtonSize, string> = {
  sm: "min-h-10 gap-1.5 px-4 py-1.5 text-body-sm leading-snug",
  md: "min-h-[44px] gap-2 px-5 py-2 text-body leading-snug",
  lg: "min-h-12 gap-2 px-6 py-2.5 text-body-lg leading-snug",
};

export interface ButtonProps extends ButtonHTMLAttributes<HTMLButtonElement> {
  variant?: ButtonVariant;
  size?: ButtonSize;
  loading?: boolean;
  /** Optional label shown in place of children while `loading` is true (UX-102). */
  loadingText?: ReactNode;
  /** Render the child element (e.g. a Link) with button styling. */
  asChild?: boolean;
}

export const buttonClass = (variant: ButtonVariant = "primary", size: ButtonSize = "md", className?: string) =>
  cn(
    // shrink-0: a nowrap label in a flex row beside a full-width input was squeezed and clipped (design gates 2026-11-04).
    // min-h + py (UX-074): grows cleanly under WCAG 1.4.12 text-spacing overrides without vertical clipping.
    "relative inline-flex max-w-full shrink-0 select-none items-center justify-center rounded-full font-sans font-semibold whitespace-nowrap",
    "transition-[box-shadow,background-color,border-color,transform,filter] duration-[140ms] ease-out",
    "disabled:cursor-not-allowed disabled:border-transparent disabled:bg-bg-surface disabled:bg-none disabled:text-text-disabled disabled:shadow-none disabled:hover:translate-y-0 disabled:hover:brightness-100 disabled:active:scale-100",
    "aria-disabled:cursor-not-allowed aria-disabled:border-transparent aria-disabled:bg-bg-surface aria-disabled:bg-none aria-disabled:text-text-disabled aria-disabled:shadow-none aria-disabled:hover:translate-y-0 aria-disabled:hover:brightness-100 aria-disabled:active:scale-100",
    variants[variant],
    sizes[size],
    className,
  );

export const Button = forwardRef<HTMLButtonElement, ButtonProps>(function Button(
  { variant = "primary", size = "md", loading = false, loadingText, asChild = false, disabled, className, children, type, ...props },
  ref,
) {
  const Comp = asChild ? Slot : "button";
  return (
    <Comp
      ref={ref}
      type={asChild ? undefined : (type ?? "button")}
      disabled={asChild ? undefined : disabled || loading}
      aria-busy={loading || undefined}
      className={cn(
        buttonClass(variant, size, className),
        loading && "overflow-hidden disabled:shadow-[var(--button-shadow-pressed)] shadow-[var(--button-shadow-pressed)]",
      )}
      {...props}
    >
      {asChild ? (
        children
      ) : (
        <>
          {loading && loadingText !== undefined ? loadingText : children}
          {/* Progress fills, never spins (the brief). */}
          {loading ? <span aria-hidden className="neu-fill absolute inset-x-3 bottom-1.5 h-[3px] rounded-full" /> : null}
        </>
      )}
    </Comp>
  );
});

/**
 * The timed variant for verify and submit: an inset track fills orange while it runs, then shows
 * "✓ Verified · 14:32" with the time it finished (Proof + Momentum).
 */
export function TimedButton({
  state,
  children,
  doneLabel,
  doneAt,
  className,
  ...props
}: Omit<ButtonHTMLAttributes<HTMLButtonElement>, "children"> & {
  state: "idle" | "running" | "done";
  children: ReactNode;
  doneLabel: string;
  /** When it finished; shown as HH:MM. */
  doneAt?: Date | string | null;
}) {
  const at = doneAt ? new Date(doneAt) : null;
  const time = at ? at.toLocaleTimeString("en-GB", { hour: "2-digit", minute: "2-digit", timeZone: "Asia/Karachi" }) : null;
  if (state === "done") {
    return (
      <span
        role="status"
        className={cn("neu-well inline-flex min-h-12 max-w-full items-center gap-2 rounded-full px-6 py-2 text-body font-semibold text-text-primary", className)}
      >
        <Check aria-hidden weight="bold" className="size-4 text-success" />
        {doneLabel}
        {time ? <span className="neu-mono text-text-secondary">· {time}</span> : null}
      </span>
    );
  }
  const running = state === "running";
  return (
    <button
      type="submit"
      aria-busy={running || undefined}
      disabled={running || props.disabled}
      className={cn(
        "relative inline-flex min-h-12 max-w-full items-center justify-center overflow-hidden rounded-full px-6 py-2 font-semibold",
        running ? "neu-well text-text-primary" : buttonClass("primary", "lg"),
        className,
      )}
      {...props}
    >
      {running ? <span aria-hidden className="neu-timed-fill absolute inset-y-0 left-0 bg-[var(--accent-fill)]" /> : null}
      <span className="relative">{children}</span>
    </button>
  );
}
