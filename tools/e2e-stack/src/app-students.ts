import { writeFileSync } from "node:fs";
import { createStudent, serviceSql, sql, stack } from "./fixtures";

/**
 * Two students at one university for the Android app's live tests (apps/mobile/test/live, mobile.yml), written as the
 * file `flutter test --dart-define-from-file` takes. The stack must be running.
 *   tsx src/app-students.ts <web url> <file>
 */
const [webUrl, file] = process.argv.slice(2);
if (!webUrl || !file) throw new Error("Usage: app-students.ts <web url> <file>");

const from = await createStudent({ domain: "nutech.edu.pk", fullName: "Ayesha Live" });
const to = await createStudent({ domain: "nutech.edu.pk", fullName: "Bilal Live" });
const defines = { SK_WEB_URL: webUrl, SK_LIVE_MAIL: stack().mailpitUrl, SK_LATENCY_FROM: from.email, SK_LATENCY_TO: to.email, SK_LATENCY_PASSWORD: from.password };
writeFileSync(file, `${JSON.stringify(defines)}\n`, { mode: 0o600 });
await Promise.all([sql(), ...["work", "content", "community", "ranking", "messaging"].map(serviceSql)].map((c) => c.end()));
console.log("two students ready");
