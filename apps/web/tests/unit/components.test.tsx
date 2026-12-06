// @vitest-environment jsdom
import { act, fireEvent, render, screen } from "@testing-library/react";
import { useState } from "react";
import { hydrateRoot } from "react-dom/client";
import { renderToString } from "react-dom/server";
import { describe, expect, it, vi } from "vitest";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { ConfirmDialog } from "@/components/ui/confirm-dialog";
import { EmptyState, ErrorState } from "@/components/ui/empty-state";
import { FieldError, Input, Textarea } from "@/components/ui/field";
import { Ladder } from "@/components/ui/ladder";
import { SkillChip } from "@/components/ui/skill-chip";
import { TierBadge } from "@/components/ui/tier-badge";
import { initials } from "@/components/ui/avatar";

describe("ui primitives", () => {
  it("Button defaults to type=button and disables while loading", () => {
    render(<Button loading>Save</Button>);
    const btn = screen.getByRole("button", { name: "Save" });
    expect(btn).toHaveAttribute("type", "button");
    expect(btn).toBeDisabled();
    expect(btn).toHaveAttribute("aria-busy", "true");
  });

  it("errors are icon plus text, announced", () => {
    const { container } = render(<FieldError>Use your university email.</FieldError>);
    expect(screen.getByRole("alert")).toHaveTextContent("Use your university email.");
    expect(container.querySelector("svg")).not.toBeNull();
  });

  it("status badges carry an icon, neutral ones don't", () => {
    const { container: a } = render(<Badge tone="error">Failed</Badge>);
    expect(a.querySelector("svg")).not.toBeNull();
    const { container: b } = render(<Badge>Draft</Badge>);
    expect(b.querySelector("svg")).toBeNull();
  });

  it("TierBadge shows the tier name", () => {
    render(<TierBadge tier="radiant" />);
    expect(screen.getByText("Radiant")).toBeInTheDocument();
  });

  it("SkillChip labels level and verification", () => {
    const { container } = render(<SkillChip name="TypeScript" level={3} />);
    expect(screen.getByLabelText("Level 3")).toHaveTextContent("L3");
    expect(container.firstChild).toHaveClass("border-verified"); // L3+ is confirmed by others
    render(<SkillChip name="Figma" verified />);
    expect(screen.getByLabelText("Verified")).toBeInTheDocument();
  });

  it("EmptyState and ErrorState render their content", () => {
    render(<EmptyState title="No ventures yet" />);
    expect(screen.getByRole("heading", { name: "No ventures yet" })).toBeInTheDocument();
    render(<ErrorState requestId="7f3a9c1e-1234" />);
    expect(screen.getByText("Ref: 7f3a9c1e")).toBeInTheDocument();
  });

  it("initials() handles one, two and many names", () => {
    expect(initials("Sara")).toBe("S");
    expect(initials("Ayesha Khan")).toBe("AK");
    expect(initials("Muhammad Ali Jinnah")).toBe("MJ");
    expect(initials("  ")).toBe("?");
    // A DM whose other member deleted their account has no name (the /chat crash, 2026-11-15).
    expect(initials(null)).toBe("?");
    expect(initials(undefined)).toBe("?");
  });

  it("Input and Textarea keep values typed before hydration across later re-renders (UX-014)", async () => {
    function Form() {
      const [name, setName] = useState("");
      const [bio, setBio] = useState("");
      const [tick, setTick] = useState(0);
      return (
        <div>
          <Input aria-label="Full name" value={name} onChange={(e) => setName(e.target.value)} />
          <Textarea aria-label="Bio" value={bio} onChange={(e) => setBio(e.target.value)} />
          <button type="button" onClick={() => setTick((t) => t + 1)}>
            Re-render {tick}
          </button>
          <output data-testid="mirror">
            {name}|{bio}
          </output>
        </div>
      );
    }

    const container = document.createElement("div");
    const parsed = new DOMParser().parseFromString(renderToString(<Form />), "text/html");
    container.replaceChildren(...parsed.body.childNodes);
    document.body.appendChild(container);
    // Simulate typing into SSR HTML before React hydrates.
    const input = container.querySelector("input")!;
    const area = container.querySelector("textarea")!;
    input.value = "Ali Raza";
    area.value = "Building tools";

    let root: ReturnType<typeof hydrateRoot> | null = null;
    await act(async () => {
      root = hydrateRoot(container, <Form />);
    });

    // Trigger an unrelated re-render (like /api/domains or agreement checkbox).
    fireEvent.click(container.querySelector("button")!);
    expect(input.value).toBe("Ali Raza");
    expect(area.value).toBe("Building tools");
    expect(container.querySelector('[data-testid="mirror"]')?.textContent).toBe("Ali Raza|Building tools");

    await act(async () => {
      root?.unmount();
    });
    container.remove();
  });

  it("Ladder counts the current tier when includeCurrent is set, without affecting in-progress paths (UX-003)", () => {
    const steps = [
      { key: "raw", label: "Raw", state: "done" as const },
      { key: "spark", label: "Spark", state: "current" as const },
      { key: "flare", label: "Flare", state: "next" as const },
      { key: "shine", label: "Shine", state: "later" as const },
    ];
    const { rerender } = render(<Ladder steps={steps} label="tiers reached" includeCurrent />);
    expect(screen.getByText("2 of 4 tiers reached")).toBeInTheDocument();
    rerender(<Ladder steps={steps} label="proved" />);
    expect(screen.getByText("1 of 4 proved")).toBeInTheDocument();
  });

  it("ConfirmDialog renders an accessible confirmation dialog without native confirm() (UX-001)", () => {
    const onConfirm = vi.fn();
    const onOpenChange = vi.fn();
    render(
      <ConfirmDialog
        open
        onOpenChange={onOpenChange}
        title="Delete this comment?"
        description="It cannot be restored."
        confirmLabel="Delete comment"
        danger
        onConfirm={onConfirm}
      />,
    );
    expect(screen.getByRole("dialog")).toHaveTextContent("Delete this comment?");
    fireEvent.click(screen.getByRole("button", { name: "Delete comment" }));
    expect(onConfirm).toHaveBeenCalledTimes(1);
    fireEvent.click(screen.getByRole("button", { name: "Cancel" }));
    expect(onOpenChange).toHaveBeenCalledWith(false);
  });
});
