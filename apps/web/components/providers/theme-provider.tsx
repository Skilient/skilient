"use client";

import { ThemeProvider as NextThemesProvider } from "next-themes";
import type { ReactNode } from "react";
import { StreamingCleanup } from "@/components/providers/streaming-cleanup";
import { Toaster } from "@/components/ui/toast";

/** Dark-first obsidian theme with system preference support. The nonce lets its inline script pass the CSP. */
export function ThemeProvider({ children, nonce }: { children: ReactNode; nonce?: string }) {
  return (
    <NextThemesProvider attribute="class" defaultTheme="dark" enableSystem disableTransitionOnChange nonce={nonce}>
      <StreamingCleanup />
      <Toaster>{children}</Toaster>
    </NextThemesProvider>
  );
}
