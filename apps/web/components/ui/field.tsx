import { WarningCircle } from "@phosphor-icons/react/dist/ssr";
import type { LabelHTMLAttributes, ReactNode } from "react";
import { cn } from "@/lib/cn";
import { controlBase } from "./field-styles";
import { Input, Textarea } from "./field-controls";
import { Seal } from "./seal";

export { controlBase, Input, Textarea };

/**
 * Inputs are inset wells on the surface (the brief §3): label above, four distinct states.
 * Default; Focus is the 2 px synergy ring; Error is the red ring plus an icon, a plain message and
 * the time; Verified is the seal plus mono metadata. /ops (.classic) draws a PRD 9 hairline instead.
 */

export function Label({ className, ...props }: LabelHTMLAttributes<HTMLLabelElement>) {
  return <label className={cn("block text-body-sm font-semibold text-text-primary", className)} {...props} />;
}

export function HelperText({ id, children, className }: { id?: string; children: ReactNode; className?: string }) {
  return (
    <p id={id} className={cn("text-body-sm text-text-muted", className)}>
      {children}
    </p>
  );
}

/** Error is always icon + text, never colour alone (PRD 9.5); `at` adds when it happened. */
export function FieldError({ id, children, className, at }: { id?: string; children: ReactNode; className?: string; at?: string }) {
  return (
    <p id={id} role="alert" className={cn("flex items-start gap-1.5 text-body-sm text-text-error", className)}>
      <WarningCircle aria-hidden weight="bold" className="mt-0.5 size-4 shrink-0" />
      <span>
        {children}
        {at ? <span className="neu-mono ml-1.5 text-text-secondary">{at}</span> : null}
      </span>
    </p>
  );
}

/** The Verified state: the seal plus mono metadata (source, date). */
export function FieldVerified({ id, children, className }: { id?: string; children: ReactNode; className?: string }) {
  return (
    <p id={id} className={cn("flex items-center gap-2 text-body-sm text-text-primary", className)}>
      <Seal size={18} />
      <span className="neu-mono text-text-secondary">{children}</span>
    </p>
  );
}

/** Label + control + helper/error/verified, wired with ids for assistive tech. */
export function Field({
  id,
  label,
  helper,
  error,
  verified,
  children,
}: {
  id: string;
  label: string;
  helper?: ReactNode;
  error?: ReactNode;
  /** Mono metadata for the Verified state (for example "GitHub · 12 Oct 2026"). */
  verified?: ReactNode;
  children: ReactNode;
}) {
  return (
    <div className="flex flex-col gap-2">
      <Label htmlFor={id}>{label}</Label>
      {children}
      {error ? (
        <FieldError id={`${id}-error`}>{error}</FieldError>
      ) : verified ? (
        <FieldVerified id={`${id}-verified`}>{verified}</FieldVerified>
      ) : helper ? (
        <HelperText id={`${id}-helper`}>{helper}</HelperText>
      ) : null}
    </div>
  );
}
