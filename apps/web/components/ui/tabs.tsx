"use client";

import * as TabsPrimitive from "@radix-ui/react-tabs";
import type { ComponentPropsWithoutRef } from "react";
import { cn } from "@/lib/cn";

export const Tabs = TabsPrimitive.Root;

/** Tabs are an inset track; the active tab is raised out of it (the brief §3). */
export function TabsList({ className, ...props }: ComponentPropsWithoutRef<typeof TabsPrimitive.List>) {
  return <TabsPrimitive.List className={cn("neu-track max-w-full overflow-x-auto", className)} {...props} />;
}

export function TabsTrigger({ className, ...props }: ComponentPropsWithoutRef<typeof TabsPrimitive.Trigger>) {
  return (
    <TabsPrimitive.Trigger
      className={cn(
        "group text-body transition-[background,color,border-color,box-shadow] duration-[150ms] ease-out",
        "data-[state=active]:bg-[image:var(--selected-solid)] data-[state=active]:text-[var(--selected-text)] data-[state=active]:shadow-[var(--accent-glow)]",
        "data-[state=inactive]:text-[var(--unselected-text)] hover:data-[state=inactive]:text-text-primary",
        "disabled:cursor-not-allowed disabled:text-text-disabled",
        className,
      )}
      {...props}
    />
  );
}

export function TabsContent({ className, ...props }: ComponentPropsWithoutRef<typeof TabsPrimitive.Content>) {
  return <TabsPrimitive.Content className={cn("pt-5", className)} {...props} />;
}

/** A tab's count: mono, in signal ink when unselected and inherits selected ink when active. */
export function TabCount({ children }: { children: number }) {
  return <span className="neu-mono text-[var(--signal-ink)] group-data-[state=active]:text-current">{children}</span>;
}
