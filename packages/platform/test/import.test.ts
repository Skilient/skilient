import { describe, expect, it } from "vitest";
import { assertKnownRowColumns, topoSortSelfRef } from "../src/import";

describe("strict cutover import helpers", () => {
  it("refuses unrecognized columns by default and names table and columns", () => {
    const targetCols = new Set(["id", "application_id", "body"]);
    expect(() =>
      assertKnownRowColumns("work", "application_messages", [{ id: 1, thread_id: "abc", body: "hi" }], targetCols),
    ).toThrow(/strict import refused work\.application_messages: unrecognized column\(s\): thread_id/);
  });

  it("allows explicitly declared droppedColumns and ignores undefined keys", () => {
    const targetCols = new Set(["id", "title"]);
    expect(() =>
      assertKnownRowColumns(
        "work",
        "ventures",
        [{ id: "1", title: "v", idea_id: "legacy", extra: undefined }],
        targetCols,
        ["idea_id"],
      ),
    ).not.toThrow();
  });

  it("orders self-referential rows so parents precede children", () => {
    const sorted = topoSortSelfRef(
      [
        { id: "c3", parent_id: "c2" },
        { id: "c2", parent_id: "c1" },
        { id: "c1", parent_id: null },
      ],
      "id",
      "parent_id",
    );
    expect(sorted.map((r) => r.id)).toEqual(["c1", "c2", "c3"]);
  });
});
