"use client";

import { CaretDown, Check } from "@phosphor-icons/react/dist/ssr";
import { useEffect, useId, useMemo, useRef, useState } from "react";
import { FieldError, Input, Label } from "@/components/ui";
import { cn } from "@/lib/cn";
import { DEPARTMENTS } from "@/lib/profile/options";

/**
 * Searchable type-ahead department combobox (UX-118). Uses the university's own departments when
 * it has a list (PRD 5.23), else the platform-wide list. Submits the canonical chosen value via
 * a hidden input named `department`.
 */
export function DepartmentSelect({
  defaultValue,
  error,
  options,
  onChange,
}: {
  defaultValue?: string | null;
  error?: string;
  options?: string[];
  onChange?: (value: string) => void;
}) {
  const list = useMemo(() => (options && options.length > 0 ? options : [...DEPARTMENTS]), [options]);
  const [selected, setSelected] = useState(defaultValue ?? "");
  const [query, setQuery] = useState(defaultValue ?? "");
  const [open, setOpen] = useState(false);
  const [activeIndex, setActiveIndex] = useState(0);
  const rootRef = useRef<HTMLDivElement>(null);
  const listId = useId();
  const inputId = useId();

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    if (!q || (selected && q === selected.toLowerCase())) return list;
    const starts: string[] = [];
    const includes: string[] = [];
    for (const dept of list) {
      const lower = dept.toLowerCase();
      if (lower.startsWith(q)) starts.push(dept);
      else if (lower.includes(q)) includes.push(dept);
    }
    return [...starts, ...includes];
  }, [list, query, selected]);

  useEffect(() => {
    if (!open) return;
    const onPointerDown = (e: PointerEvent) => {
      if (rootRef.current && !rootRef.current.contains(e.target as Node)) {
        setOpen(false);
        setQuery((prev) => {
          const exact = list.find((d) => d.toLowerCase() === prev.trim().toLowerCase());
          if (exact) {
            if (exact !== selected) {
              setSelected(exact);
              onChange?.(exact);
            }
            return exact;
          }
          return selected;
        });
      }
    };
    document.addEventListener("pointerdown", onPointerDown);
    return () => document.removeEventListener("pointerdown", onPointerDown);
  }, [open, list, selected, onChange]);

  function commit(dept: string) {
    setSelected(dept);
    setQuery(dept);
    setOpen(false);
    setActiveIndex(0);
    onChange?.(dept);
  }

  return (
    <div ref={rootRef} className="flex flex-col gap-2">
      <Label id="department-label" htmlFor={inputId}>
        Department
      </Label>
      <input type="hidden" name="department" value={selected} />
      <div className="relative">
        <Input
          id={inputId}
          type="text"
          role="combobox"
          autoComplete="off"
          placeholder="Search or choose your department"
          value={query}
          aria-labelledby="department-label"
          aria-autocomplete="list"
          aria-expanded={open}
          aria-controls={listId}
          aria-activedescendant={open && filtered[activeIndex] ? `${listId}-opt-${activeIndex}` : undefined}
          aria-invalid={error ? true : undefined}
          data-testid="department"
          className="pr-9"
          onFocus={() => {
            setOpen(true);
            setActiveIndex(0);
          }}
          onChange={(e) => {
            const next = e.target.value;
            setQuery(next);
            setOpen(true);
            setActiveIndex(0);
            if (!next.trim()) {
              setSelected("");
              onChange?.("");
            } else {
              const exact = list.find((d) => d.toLowerCase() === next.trim().toLowerCase());
              if (exact) {
                setSelected(exact);
                onChange?.(exact);
              }
            }
          }}
          onKeyDown={(e) => {
            if (e.key === "ArrowDown") {
              e.preventDefault();
              setOpen(true);
              setActiveIndex((i) => Math.min(i + 1, Math.max(0, filtered.length - 1)));
            } else if (e.key === "ArrowUp") {
              e.preventDefault();
              setOpen(true);
              setActiveIndex((i) => Math.max(i - 1, 0));
            } else if (e.key === "Enter" && open && filtered[activeIndex]) {
              e.preventDefault();
              commit(filtered[activeIndex]);
            } else if (e.key === "Escape") {
              setOpen(false);
              setQuery(selected);
            }
          }}
        />
        <button
          type="button"
          tabIndex={-1}
          aria-label="Toggle department list"
          onClick={() => setOpen((o) => !o)}
          className="absolute top-1/2 right-2 inline-flex size-7 -translate-y-1/2 items-center justify-center rounded text-text-muted hover:text-text-primary"
        >
          <CaretDown aria-hidden weight="bold" className="size-4" />
        </button>
        {open ? (
          <ul
            id={listId}
            role="listbox"
            aria-labelledby="department-label"
            className="absolute z-40 mt-1 max-h-60 w-full overflow-y-auto rounded-lg border border-border-default bg-bg-elevated p-1 shadow-[var(--raised-l)]"
          >
            {filtered.length === 0 ? (
              <li className="px-3 py-2 text-body-sm text-text-secondary">No matching departments.</li>
            ) : (
              filtered.map((dept, idx) => {
                const isSelected = dept === selected;
                const isActive = idx === activeIndex;
                return (
                  <li
                    key={dept}
                    id={`${listId}-opt-${idx}`}
                    role="option"
                    aria-selected={isSelected}
                    onMouseDown={(e) => {
                      e.preventDefault();
                      commit(dept);
                    }}
                    onMouseEnter={() => setActiveIndex(idx)}
                    className={cn(
                      "flex min-h-10 cursor-pointer items-center justify-between gap-2 rounded-md px-3 py-2 text-body-sm",
                      isActive ? "bg-bg-subtle text-text-primary" : "text-text-primary",
                    )}
                  >
                    <span>{dept}</span>
                    {isSelected ? <Check aria-hidden weight="bold" className="size-4 shrink-0 text-primary" /> : null}
                  </li>
                );
              })
            )}
          </ul>
        ) : null}
      </div>
      {error ? <FieldError>{error}</FieldError> : null}
    </div>
  );
}
