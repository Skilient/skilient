"use client";

import { useEffect, useLayoutEffect } from "react";

const useIsomorphicLayoutEffect = typeof window !== "undefined" ? useLayoutEffect : useEffect;
const COMPLETE_BOUNDARY_RE = /\$R[CR]\("([^"]+)","([^"]+)"\)/;

/**
 * Removes orphaned React 19.3 Fizz streaming SSR segments (`<div hidden id="S:...">`).
 *
 * React 19.2+ batches Suspense boundary reveals (`$RC` -> `$RB` -> `$RV`) behind
 * `requestAnimationFrame` and a ~300 ms throttle (Next.js #95588). When client hydration
 * resolves a Suspense boundary before `$RV` flushes, React removes `<template id="B:...">`
 * and mounts the real tree while leaving `<div hidden id="S:...">` as a direct child of
 * `<body>` containing a hidden duplicate of the page DOM.
 *
 * A segment is strictly orphaned once no pending `<template id="B:...">` remains in the
 * document (or once the exact boundary named in its adjacent `$RC`/`$RR` script is gone).
 * React's `completeBoundaryImpl` safely no-ops when `getElementById("S:...")` returns null.
 */
function sweepOrphanedStreamingSegments(): { segments: number; boundaries: number } {
  const segments = document.querySelectorAll<HTMLDivElement>('body > div[hidden][id^="S:"]');
  const boundaries = document.querySelectorAll('template[id^="B:"]');
  if (segments.length === 0) {
    return { segments: 0, boundaries: boundaries.length };
  }

  if (boundaries.length === 0) {
    for (const segment of segments) {
      segment.remove();
    }
    return { segments: 0, boundaries: 0 };
  }

  let remainingSegments = 0;
  for (const segment of segments) {
    const next = segment.nextElementSibling;
    const match = next?.tagName === "SCRIPT" ? COMPLETE_BOUNDARY_RE.exec(next.textContent ?? "") : null;
    if (match && match[2] === segment.id && !document.getElementById(match[1])) {
      segment.remove();
    } else {
      remainingSegments += 1;
    }
  }
  return { segments: remainingSegments, boundaries: boundaries.length };
}

export function StreamingCleanup() {
  useIsomorphicLayoutEffect(() => {
    const initial = sweepOrphanedStreamingSegments();
    if (document.readyState === "complete" && initial.segments === 0 && initial.boundaries === 0) {
      return;
    }

    let observer: MutationObserver | null = null;
    let timer: ReturnType<typeof setTimeout> | null = null;

    function stop() {
      observer?.disconnect();
      observer = null;
      if (timer !== null) {
        clearTimeout(timer);
        timer = null;
      }
      window.removeEventListener("load", check);
    }

    function check() {
      const { segments, boundaries } = sweepOrphanedStreamingSegments();
      if (document.readyState === "complete" && segments === 0 && boundaries === 0) {
        stop();
      }
    }

    observer = new MutationObserver(check);
    observer.observe(document.body, { childList: true, subtree: true });
    if (document.readyState !== "complete") {
      window.addEventListener("load", check, { once: true });
    }
    timer = setTimeout(stop, 10_000);

    return stop;
  }, []);

  return null;
}
