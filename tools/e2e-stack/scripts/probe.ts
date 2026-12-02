import { createStudent } from "../src/fixtures";
const t0 = Date.now();
const s = await createStudent({ domain: "nutech.edu.pk", fullName: "Probe Student" });
console.log("ok", s.username, Date.now() - t0, "ms");
process.exit(0);
