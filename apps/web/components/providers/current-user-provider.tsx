"use client";

import { createContext, useContext, useEffect, type ReactNode } from "react";
import type { CurrentUser } from "@/lib/auth/current-user-types";
import { clearClientState, hardNavigate, onAuthMessage } from "@/lib/auth/channel";

const CurrentUserContext = createContext<CurrentUser | null>(null);

/**
 * Identity for client components (PRD 5.2). Seeded by the server from the verified session; remounted
 * (by key) when the user changes. Any sign-out, here or in another tab, clears client state
 * and hard-navigates to "/" so nothing of the previous user survives.
 */
export function CurrentUserProvider({ initialUser, children }: { initialUser: CurrentUser | null; children: ReactNode }) {
  useEffect(() => {
    const leave = () => {
      clearClientState();
      hardNavigate("/");
    };
    const stopChannel = onAuthMessage((message) => {
      if (message === "signed-out") leave();
    });
    // A sign-in in another tab is announced on the same channel: reload so the server re-seeds.
    const stopSignedIn = onAuthMessage((message) => {
      if (message === "signed-in") window.location.reload();
    });
    return () => {
      stopChannel();
      stopSignedIn();
    };
  }, [initialUser]);

  return <CurrentUserContext.Provider value={initialUser}>{children}</CurrentUserContext.Provider>;
}

export function useCurrentUser(): CurrentUser | null {
  return useContext(CurrentUserContext);
}
