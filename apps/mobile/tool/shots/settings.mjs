// The settings of the screenshot build: the local stack, the demo world's main student and the screens to open.
//   node tool/shots/settings.mjs <out file>      reads .e2e-stack.json at the repository's root
import { createRequire } from "node:module";
import { readFileSync, writeFileSync } from "node:fs";

const root = new URL("../../../../", import.meta.url);
const postgres = createRequire(new URL("tools/e2e-stack/package.json", root))("postgres");
const stack = JSON.parse(readFileSync(new URL(".e2e-stack.json", root), "utf8"));
const password = /export const PASSWORD = "([^"]+)"/.exec(readFileSync(new URL("tools/e2e-stack/src/fixtures.ts", root), "utf8"))[1];
const one = async (service, text, value) => {
  const sql = postgres(stack.serviceDbUrls[service], { max: 1 });
  const [row] = await sql.unsafe(text, [value]);
  await sql.end();
  if (!row) throw new Error(`the demo world has no ${value}`);
  return row.v;
};
const event = (title) => one("community", "select id::text as v from community.events where title = $1", title);
const build = await event("Build Week 2027: 48 hours, one working product");
const venture = await one("work", "select id::text as v from work.ventures where title = $1", "Fasal Dost");
const screens = {
  "01-feed": "/feed",
  "02-post": `/post/${await one("content", "select id::text as v from content.posts where body like $1 || '%'", "Fasal Dost has its first 50 farmers")}`,
  "03-poll": `/post/${await one("content", "select id::text as v from content.posts where body like $1 || '%'", "What stops you most often from finishing")}`,
  "04-chats": "/chat",
  "05-chat-team": `/chat/${await one("messaging", "select id::text as v from messaging.threads where venture_id = $1::uuid", venture)}`,
  "06-events": "/events",
  "07-event": `/events/${build}`,
  "08-ticket": `/events/${build}/ticket`,
  "09-tickets": "/me/tickets",
  "10-explore": "/explore",
  "11-leaderboard": "/leaderboard",
  "12-friends": "/friends",
  "13-profile": "/profile/hania_tariq",
  "14-profile-friend": "/profile/laiba_noor",
  "15-post-robotics": `/post/${await one("content", "select id::text as v from content.posts where body like $1 || '%'", "First full pick-and-place cycle")}`,
  "16-me": "/me",
  "17-score": "/me/score",
  "18-notifications": "/notifications",
};
writeFileSync(process.argv[2], JSON.stringify({ SK_WEB_URL: "http://localhost:3000", SHOTS_EMAIL: "hania.tariq@nutech.edu.pk", SHOTS_PASSWORD: password, SHOTS_SCREENS: Buffer.from(JSON.stringify(screens)).toString("base64") }));
