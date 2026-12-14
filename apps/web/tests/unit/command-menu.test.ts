import { describe, expect, it } from "vitest";
import { rankCommandItems, STUDENT_COMMANDS } from "@/lib/command-items";

describe("Ctrl+K command menu indexing and ranking (UX-011)", () => {
  const topHrefs = (q: string) => rankCommandItems(STUDENT_COMMANDS, q).slice(0, 3).map((i) => i.href);

  it("ranks the Events place ahead of the Openings events card for 'events'", () => {
    expect(topHrefs("events")[0]).toBe("/events");
  });

  it("finds Privacy centre first for 'privacy'", () => {
    expect(topHrefs("privacy")[0]).toBe("/settings/privacy");
  });

  it("indexes and ranks Settings, Proof, and Community pages accurately in the top 3", () => {
    expect(topHrefs("github")[0]).toBe("/settings/github");
    expect(topHrefs("security")[0]).toBe("/settings/security");
    expect(topHrefs("2fa")[0]).toBe("/settings/security");
    expect(topHrefs("appeals")[0]).toBe("/appeals");
    expect(topHrefs("billing")[0]).toBe("/settings/billing");
    expect(topHrefs("delete account")[0]).toBe("/settings/account/delete");
    expect(topHrefs("tickets")[0]).toBe("/me/tickets");
    expect(topHrefs("record")[0]).toBe("/me/record");
    expect(topHrefs("cv")[0]).toBe("/me/cv");
    expect(topHrefs("score")[0]).toBe("/me/score");
    expect(topHrefs("events")[0]).toBe("/events");
    expect(topHrefs("societies")[0]).toBe("/societies");
    expect(topHrefs("explore")[0]).toBe("/explore");
  });
});
