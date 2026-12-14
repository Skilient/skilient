/**
 * Shared Tailwind class string for form controls (Input, Textarea, native selects).
 * Kept in a plain module so both Server Components and client field controls can import it.
 */
export const controlBase =
  "w-full rounded-md border border-[var(--control-border)] bg-bg-surface px-4 text-body text-text-primary shadow-[var(--control-shadow)] " +
  "placeholder:text-text-secondary transition-[box-shadow,outline-color] duration-[140ms] ease-out " +
  "focus-visible:outline-2 focus-visible:outline-offset-2 focus-visible:outline-focus-ring " +
  "disabled:cursor-not-allowed disabled:bg-bg-muted disabled:text-text-disabled disabled:shadow-none " +
  "aria-[invalid=true]:outline-2 aria-[invalid=true]:outline-offset-2 aria-[invalid=true]:outline-error aria-[invalid=true]:focus-visible:outline-focus-ring";
