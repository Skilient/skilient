import { ArrowRight, Buildings, ChalkboardTeacher, MagnifyingGlass } from "@phosphor-icons/react/dist/ssr";
import { forOrgs, isBuilt } from "@/content/marketing";
import { landingCopy, type PortalFlags } from "@/lib/portals/copy";
import Link from "next/link";
import { Section, SectionHeading } from "./section";

/** One module, many domains: only the colour band and the pictogram change (app/(marketing)/CLAUDE.md). */
const DOMAIN: Record<string, { band: string; tint: string; Icon: typeof Buildings }> = {
  Recruiters: {
    band: "var(--signal)",
    tint: "color-mix(in srgb, var(--signal) 14%, transparent)",
    Icon: MagnifyingGlass,
  },
  Universities: {
    band: "var(--synergy)",
    tint: "color-mix(in srgb, var(--synergy) 14%, transparent)",
    Icon: Buildings,
  },
  Faculty: {
    band: "var(--verified)",
    tint: "color-mix(in srgb, var(--verified) 14%, transparent)",
    Icon: ChalkboardTeacher,
  },
};

/**
 * Landing section 11 (PRD 5.1): recruiters, universities and faculty as full-width domain rows
 * (not three equal cards; decisions 2026-10-02). A row links to its page once that page ships.
 */
export function ForOrgs({ portals }: { portals?: PortalFlags }) {
  const rows = landingCopy(portals).forOrgsRows;
  return (
    <Section labelledBy="orgs-title" step="Epilogue · For organisations" className="epilogue">
      <SectionHeading id="orgs-title">{forOrgs.heading}</SectionHeading>
      <ul className="mt-8 flex flex-col gap-5">
        {rows.map((row) => {
          const d = DOMAIN[row.label] ?? DOMAIN.Recruiters;
          return (
            <li key={row.label}>
              <Link
                href={isBuilt(row.page) ? row.page : row.fallback}
                className="org-row glass-panel glass-interactive group relative grid items-center gap-4 overflow-hidden py-5 pr-6 pl-8 sm:grid-cols-12 sm:gap-6"
              >
                <span aria-hidden className="absolute inset-y-0 left-0 w-2" style={{ background: d.band }} />
                <span className="flex items-center gap-4 sm:col-span-4">
                  <span
                    aria-hidden
                    className="inline-grid size-12 shrink-0 place-items-center rounded-full border border-[var(--glass-border)] transition-colors duration-150 group-hover:border-[var(--glass-border-hover)]"
                    style={{ background: d.tint }}
                  >
                    <d.Icon weight="bold" className="size-6 text-text-primary" />
                  </span>
                  <span className="org-row-label text-h3 font-semibold text-text-primary">{row.label}</span>
                </span>
                <span className="text-body-lg text-text-secondary sm:col-span-7">{row.text}</span>
                <span
                  aria-hidden
                  className="inline-grid size-10 shrink-0 place-items-center justify-self-end rounded-full border border-[var(--glass-border)] [background:var(--unselected-bg)] text-[var(--signal-ink)] transition-all duration-150 group-hover:border-[var(--selected-border)] group-hover:[background:var(--selected-bg)] sm:col-span-1"
                >
                  <ArrowRight aria-hidden weight="bold" className="cta-arrow size-5" />
                </span>
              </Link>
            </li>
          );
        })}
      </ul>
    </Section>
  );
}
