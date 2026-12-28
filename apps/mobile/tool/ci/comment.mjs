// Writes mobile.yml's comment on the pull request, from the results of its jobs in the environment.
//   node tool/ci/comment.mjs > body.md
export const MARKER = "<!-- skilient-android -->";
const CHECKLIST = "`docs/azure/setup-checklist.md`, \"Mobile app\"";

export function comment(r) {
  const log = `[log](${r.RUN_URL})`;
  const checks = r.CHECKS === "success" ? "" : `\n\nThe checks (analyze, tests, generated code) did not pass: see the ${log}.`;
  if (r.RESULT !== "success") return `${MARKER}\n**Android build failed** for \`${r.SHA}\`: ${log}.${checks}\n`;

  const install = [];
  if (r.TESTERS === "sent") {
    install.push(`Sent to the testers. Open [this build in Firebase App Tester](${r.TESTERS_URL}) on your phone, or the App Tester app, and install build ${r.BUILD}.`);
  }
  if (r.ARTIFACT) {
    install.push(`Download [\`${r.ARTIFACT}\`](${r.ARTIFACT_URL}) (signed in to GitHub), unzip it and open the APK on your phone. Android asks once to allow installs from your browser or files app.`);
  } else {
    install.push("The APK is not attached to the run: this repository is public, and the APK holds the token that opens the previews.");
  }
  if (r.TESTERS === "failed") install.push(`Sending it to the testers failed: see the ${log}.`);
  if (r.TESTERS === "held") install.push("Not sent to the testers, because the checks did not pass.");
  if (r.TESTERS === "off") install.push(`Not sent to testers: Firebase App Distribution is not set up (${CHECKLIST}).`);

  const signed =
    r.SIGNED === "preview"
      ? "Signed with the preview key, so it installs over the last build."
      : `Signed with a debug key made for this run, because the preview key is not set up (${CHECKLIST}). Uninstall the last Skilient Preview before installing this one.`;

  const off = [];
  if (r.ACCESS !== "true") off.push("**Everything online:** there is no Cloudflare Access token, so the preview turns the app away. Only the screens before sign-in work.");
  if (r.GOOGLE !== "true") off.push("**Continue with Google:** there is no web client id.");
  else if (r.SIGNED !== "preview") off.push("**Continue with Google:** Google only knows the preview key.");
  if (r.PUSH !== "true") off.push("**Push notifications:** there is no Firebase file.");

  return `${MARKER}
**Android build ${r.BUILD}** for ${r.PREVIEW_URL} (\`${r.SHA}\`, ${log})${checks}

**Install**
${install.map((line) => `- ${line}`).join("\n")}
- ${signed}
${off.length ? `\n**Off in this build** (${CHECKLIST})\n${off.map((line) => `- ${line}`).join("\n")}\n` : ""}
**While testing**
- It talks to this pull request's preview only, with made-up data. The first call after a quiet spell waits 10 to 20 seconds.
- If nothing loads for longer, the database is asleep: run [Preview sleep](${r.WAKE_URL}) with \`wake\` (about three minutes).
- Email codes go to https://mail-staging.skilient.com, not to your inbox.
- The demo students of the preview can sign in: see the preview's own comment.
`;
}

if (import.meta.main ?? process.argv[1] === import.meta.filename) process.stdout.write(comment(process.env));
