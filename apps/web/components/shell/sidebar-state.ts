"use client";

import { useSyncExternalStore } from "react";

const RAIL_STORAGE_KEY = "sk:sidebar:expanded";
const railListeners = new Set<() => void>();

/** Hover-intent delays (ms) for temporary pointer expansion of the unpinned rail. */
export const SIDEBAR_HOVER_ENTER_MS = 80;
export const SIDEBAR_HOVER_LEAVE_MS = 150;

function readRailExpanded(): boolean {
  try {
    return window.localStorage.getItem(RAIL_STORAGE_KEY) === "1";
  } catch {
    return false;
  }
}

function subscribeRailExpanded(listener: () => void) {
  railListeners.add(listener);
  const onStorage = (e: StorageEvent) => {
    if (e.key === RAIL_STORAGE_KEY) listener();
  };
  window.addEventListener("storage", onStorage);
  return () => {
    railListeners.delete(listener);
    window.removeEventListener("storage", onStorage);
  };
}

/** Shared expanded/compact rail preference (UX-088), persisted in localStorage. */
export function useSidebarExpanded(): boolean {
  return useSyncExternalStore(subscribeRailExpanded, readRailExpanded, () => false);
}

export function toggleSidebarExpanded() {
  try {
    const next = !readRailExpanded();
    window.localStorage.setItem(RAIL_STORAGE_KEY, next ? "1" : "0");
  } catch {
    /* storage unavailable */
  }
  for (const listener of railListeners) listener();
}
