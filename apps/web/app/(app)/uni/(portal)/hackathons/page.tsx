import type { Metadata, Route } from "next";
import Link from "next/link";
import { buttonClass } from "@/components/ui/button";
import { Card, PageTitle } from "@/components/uni/page-parts";

export const metadata: Metadata = { title: "Hackathons" };

/**
 * /uni/hackathons (retired in December 2026 rework, part 3.5): hackathons are now Events
 * (`type = hackathon`, with teams enabled in advanced mode) with judging handled outside Skilient.
 */
export default function HackathonsPage() {
  return (
    <main className="flex flex-col gap-8">
      <PageTitle title="Hackathons">
        Hackathons have moved to Events.
      </PageTitle>
      <Card testId="hackathons-moved" className="flex flex-col items-start gap-4">
        <div className="flex flex-col gap-2">
          <p className="text-body font-semibold">Run hackathons as Events</p>
          <p className="max-w-prose text-body-sm text-text-secondary">
            Create an event with type <strong className="font-semibold text-text-primary">Hackathon</strong> and turn on teams in advanced mode.
            Skilient no longer runs in-app judging: organisers judge outside Skilient and enter team placements at close-out.
          </p>
        </div>
        <Link href={"/events" as Route} className={buttonClass("primary", "sm")}>
          Go to Events
        </Link>
      </Card>
    </main>
  );
}
