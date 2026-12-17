import { CaretDown } from "@phosphor-icons/react/dist/ssr";
import { faq } from "@/content/marketing";
import { landingCopy, type PortalFlags } from "@/lib/portals/copy";
import { Section, SectionHeading } from "./section";

/**
 * Landing section 13 (PRD 5.1): native details/summary, so it works and is keyboard-operable
 * without JavaScript. The first item opens by default so visitors immediately see the interactive
 * accordion pattern.
 */
export function Faq({ portals }: { portals?: PortalFlags }) {
  const items = landingCopy(portals).faqItems;
  return (
    <Section labelledBy="faq-title" step="Epilogue · Questions" className="epilogue">
      <div className="grid gap-8 md:grid-cols-12 md:gap-6">
        <SectionHeading id="faq-title" className="md:col-span-3">
          {faq.heading}
        </SectionHeading>
        <div className="flex flex-col gap-4 md:col-span-8 md:col-start-5">
          {items.map((item, i) => (
            <details key={item.q} open={i === 0} className="faq-item group px-5 sm:px-6">
              <summary className="flex min-h-14 cursor-pointer list-none items-center justify-between gap-4 py-4 text-h4 font-semibold text-text-primary transition-colors duration-150 hover:text-[var(--signal-ink)] [&::-webkit-details-marker]:hidden">
                <span className="flex items-center gap-3.5">
                  <span
                    aria-hidden
                    className="faq-badge neu-mono inline-flex shrink-0 items-center justify-center rounded-full px-2.5 py-1 font-semibold"
                  >
                    Q{String(i + 1).padStart(2, "0")}
                  </span>
                  <span>{item.q}</span>
                </span>
                <span
                  aria-hidden
                  className="faq-caret-btn inline-grid size-9 shrink-0 place-items-center rounded-full border border-[var(--glass-border)] bg-[var(--unselected-bg)] group-open:bg-[var(--selected-solid)] group-open:text-white group-open:shadow-[var(--accent-glow)]"
                >
                  <CaretDown aria-hidden weight="bold" className="faq-caret size-4" />
                </span>
              </summary>
              <div className="pb-6 pl-0 sm:pl-[3.75rem]">
                <p className="max-w-[64ch] text-body-lg text-text-secondary">{item.a}</p>
              </div>
            </details>
          ))}
        </div>
      </div>
    </Section>
  );
}
