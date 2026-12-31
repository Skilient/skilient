import { mkdir } from "node:fs/promises";
import path from "node:path";
import { test, type Browser, type Page } from "@playwright/test";
import { PASSWORD } from "@skilient/e2e-stack/fixtures";
import { pickScheme, serviceSql, signInWithPassword } from "../e2e/support";

/**
 * The demo world's screens for a pitch deck, in light and dark, at 1440 by 900 and twice the density
 * (playwright.world.config.ts says how to run it). Everyone in them is invented.
 */
const OUT = process.env.WORLD_OUT ?? "";
const ONLY = (process.env.WORLD_ONLY ?? "").split(",").filter(Boolean);
const HERO = "hania.tariq@nutech.edu.pk";
const HOST = "ibrahim.qureshi@nutech.edu.pk";
/** An ordinary student, for pages where officers see their own tools. */
const STUDENT = "sana.mirza@nutech.edu.pk";

interface Shot {
  name: string;
  path: string;
  /** Scrolls this text into view first. */
  to?: string;
  /** Pixels to scroll after that. */
  by?: number;
}

const one = async (service: string, text: string, value: string): Promise<string> => {
  const [r] = await serviceSql(service).unsafe<{ v: string }[]>(text, [value]);
  if (!r) throw new Error(`the demo world has no ${value}: run demo-world first`);
  return r.v;
};
const eventId = (title: string) => one("community", "select id::text as v from community.events where title = $1", title);
const society = (name: string) => one("community", "select slug as v from community.societies where name = $1 and status = 'verified'", name);
const venture = (title: string) => one("work", "select id::text as v from work.ventures where title = $1", title);
const idea = (title: string) => one("work", "select id::text as v from work.ideas where title = $1", title);
const post = (start: string) => one("content", "select id::text as v from content.posts where body like $1 || '%' order by created_at desc limit 1", start);
const thread = (id: string) => one("messaging", "select id::text as v from messaging.threads where venture_id = $1::uuid", id);

/** The two people's direct chat (messaging holds no addresses, identity no chats). */
async function direct(a: string, b: string): Promise<string> {
  const id = (email: string) => one("identity", "select id::text as v from identity.users where email = $1", email);
  return one("messaging", "select id::text as v from messaging.threads where type = 'dm' and dm_key = $1", [await id(a), await id(b)].sort().join(":"));
}

async function open(browser: Browser, email: string, scheme: "light" | "dark"): Promise<Page> {
  const context = await browser.newContext({ viewport: { width: 1440, height: 900 }, deviceScaleFactor: 2, reducedMotion: "reduce", colorScheme: scheme });
  const page = await context.newPage();
  await pickScheme(page, scheme);
  await signInWithPassword(page, email, PASSWORD);
  return page;
}

async function take(page: Page, scheme: string, shots: Shot[]) {
  for (const s of shots) {
    if (ONLY.length && !ONLY.some((o) => s.name.includes(o))) continue;
    try {
      await page.goto(s.path, { waitUntil: "load" });
      // The chat socket keeps the network busy for good, so this only gives late data a moment.
      await page.waitForLoadState("networkidle", { timeout: 2_500 }).catch(() => undefined);
      if (s.to) await page.getByText(s.to).first().scrollIntoViewIfNeeded({ timeout: 5_000 }).catch(() => undefined);
      if (s.by) await page.mouse.wheel(0, s.by);
      // Every picture on screen has arrived.
      await page.waitForFunction(() => [...document.images].every((i) => i.complete || i.getBoundingClientRect().top > innerHeight), undefined, { timeout: 8_000 }).catch(() => undefined);
      await page.waitForTimeout(500);
      await page.screenshot({ path: path.join(OUT, scheme, `${s.name}.png`), animations: "disabled", caret: "hide" });
      console.log(`[world] ${scheme} ${s.name}`);
    } catch (error) {
      console.log(`[world] MISSED ${scheme} ${s.name}: ${String(error).slice(0, 160)}`);
    }
  }
}

for (const scheme of ["light", "dark"] as const) {
  test(`the demo world, ${scheme}`, async ({ browser }) => {
    test.skip(!OUT, "set WORLD_OUT to a folder");
    await mkdir(path.join(OUT, scheme), { recursive: true });
    const live = await eventId("Reading other people's code");
    const build = await eventId("Build Week 2027: 48 hours, one working product");
    const fasal = await venture("Fasal Dost");
    const computing = await society("NUTECH Computing Society");
    const robotics = await society("NUTECH Robotics Society");

    const hero = await open(browser, HERO, scheme);
    await take(hero, scheme, [
      { name: "01-feed", path: "/feed" },
      { name: "02-feed-more", path: "/feed", by: 900 },
      { name: "05-explore-people", path: "/explore" },
      { name: "06-explore-startups", path: "/explore?tab=startups" },
      { name: "06-explore-projects", path: "/explore?tab=projects" },
      { name: "07-friends", path: "/friends" },
      { name: "08-chat-team", path: `/chat/${await thread(fasal)}` },
      { name: "09-chat-direct", path: `/chat/${await direct(HERO, "daniyal.ahmed@nutech.edu.pk")}` },
      { name: "10-notifications", path: "/notifications" },
      { name: "11-societies", path: "/societies" },
      { name: "13-society-robotics", path: `/societies/${robotics}` },
      { name: "15-events", path: "/events" },
      { name: "16-events-more", path: "/events", by: 800 },
      { name: "17-event-build-week", path: `/events/${build}` },
      { name: "18-tickets", path: "/me/tickets" },
      { name: "19-ticket-qr", path: `/events/${build}/ticket` },
      { name: "20-ventures", path: "/ventures" },
      { name: "25-ideas", path: "/ideas" },
      { name: "25b-idea", path: `/ideas/${await idea("A shared map of working lab equipment across universities")}` },
      { name: "26-leaderboard", path: "/leaderboard" },
      { name: "27-score", path: "/me/score" },
      { name: "29-openings-venture-roles", path: "/openings/venture-roles" },
      { name: "40-openings", path: "/openings" },
      { name: "41-openings-events", path: "/openings/events" },
      { name: "42-openings-inductions", path: "/openings/inductions" },
      { name: "30-profile", path: "/profile/hania_tariq" },
      { name: "31-profile-skills", path: "/profile/hania_tariq/skills" },
      { name: "32-profile-other", path: "/profile/laiba_noor" },
      { name: "33-me", path: "/me" },
    ]);
    await hero.context().close();

    const student = await open(browser, STUDENT, scheme);
    await take(student, scheme, [
      { name: "12-society-computing", path: `/societies/${computing}` },
      { name: "14-society-events", path: `/societies/${computing}?tab=events` },
      { name: "03-post-discussion", path: `/post/${await post("Fasal Dost has its first 50 farmers")}` },
      { name: "04-poll", path: `/post/${await post("What stops you most often from finishing")}` },
      { name: "21-venture-fasal-dost", path: `/ventures/${fasal}` },
      { name: "22-venture-team", path: `/ventures/${fasal}/team` },
      { name: "23-venture-updates", path: `/ventures/${fasal}/updates` },
      { name: "24-venture-contributions", path: `/ventures/${fasal}/contributions` },
      { name: "28-post-robotics", path: `/post/${await post("First full pick-and-place cycle")}` },
      { name: "38-post-prosthetics", path: `/post/${await post("Haath's third prototype hand")}` },
      { name: "39-feed-global", path: "/feed?tab=global" },
    ]);
    await student.context().close();

    const host = await open(browser, HOST, scheme);
    await take(host, scheme, [
      { name: "34-event-manage", path: `/events/${live}/manage` },
      { name: "35-event-check-in", path: `/events/${live}/check-in` },
      { name: "36-society-manage", path: `/societies/${computing}/manage` },
      { name: "37-event-build-week-manage", path: `/events/${build}/manage` },
    ]);
    await host.context().close();
  });
}
