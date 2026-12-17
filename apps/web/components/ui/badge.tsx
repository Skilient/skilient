import { CheckCircle, Info, SealCheck, Warning, WarningCircle } from "@phosphor-icons/react/dist/ssr";
import type { HTMLAttributes, ReactNode } from "react";
import { cn } from "@/lib/cn";

export type BadgeTone = "neutral" | "primary" | "accent" | "verified" | "success" | "warning" | "error" | "info";

/** Status tags are square-cornered with a tint (the brief §3); never the tier or the chip shape. */
const tones: Record<BadgeTone, string> = {
  neutral: "border-[var(--glass-border)] bg-[var(--unselected-bg)] text-text-secondary",
  primary: "border-primary/40 bg-primary/15 text-text-primary",
  accent: "border-accent/50 bg-accent text-text-on-accent",
  verified: "border-verified/50 bg-verified/15 text-verified",
  success: "border-success/40 bg-success/15 text-text-primary",
  warning: "border-warning/40 bg-warning/15 text-text-primary",
  error: "border-error/50 bg-error/15 text-text-error",
  info: "border-info/40 bg-info/15 text-text-primary",
};

// Status badges always carry an icon: never colour alone (PRD 9.5). Text stays on
// text tokens; the tone lives in the border, tint and icon so every pair passes 4.5:1.
const icons: Partial<Record<BadgeTone, ReactNode>> = {
  verified: <SealCheck aria-hidden weight="fill" className="size-3.5" />,
  success: <CheckCircle aria-hidden weight="bold" className="size-3.5 text-success" />,
  warning: <Warning aria-hidden weight="bold" className="size-3.5 text-warning" />,
  error: <WarningCircle aria-hidden weight="bold" className="size-3.5" />,
  info: <Info aria-hidden weight="bold" className="size-3.5 text-info" />,
};

export function Badge({
  tone = "neutral",
  className,
  children,
  ...props
}: HTMLAttributes<HTMLSpanElement> & { tone?: BadgeTone }) {
  return (
    <span
      className={cn(
        "inline-flex min-h-[24px] max-w-full items-center gap-1 rounded-sm border px-2 py-0.5 text-caption font-semibold whitespace-nowrap backdrop-blur-sm",
        tones[tone],
        className,
      )}
      {...props}
    >
      {icons[tone]}
      {children}
    </span>
  );
}
