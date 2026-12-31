// Draws the demo world's society logos (src/demo/logos.json) from the app's own icon set: a badge in two colours each.
//   node tools/e2e-stack/scripts/demo-logos.mjs
import { createRequire } from "node:module";
import { writeFileSync } from "node:fs";
import { fileURLToPath } from "node:url";

const web = createRequire(new URL("../../../apps/web/package.json", import.meta.url));
const sharp = web("sharp");
const { renderToStaticMarkup } = web("react-dom/server");
const DEFS = new URL("../../../apps/web/node_modules/@phosphor-icons/react/dist/defs/", import.meta.url);

const MARKS = {
  computing: ["TerminalWindow", "#1F3A5F", "#F4EBDD"], robotics: ["Robot", "#C2410C", "#FFF7ED"], ieee: ["Lightning", "#0F766E", "#FDE68A"], entrepreneurs: ["RocketLaunch", "#7C2D12", "#FED7AA"],
  debate: ["MicrophoneStage", "#581C87", "#F3E8FF"], green: ["Tree", "#166534", "#DCFCE7"], women: ["Gear", "#9D174D", "#FCE7F3"], civil: ["Bridge", "#44403C", "#FAFAF9"], data: ["ChartScatter", "#1D4ED8", "#DBEAFE"],
  media: ["PenNib", "#111827", "#FBBF24"], cyber: ["ShieldCheck", "#064E3B", "#6EE7B7"], volunteers: ["HandHeart", "#B91C1C", "#FEF2F2"], "nust-ai": ["Brain", "#312E81", "#C7D2FE"], "nust-bio": ["Heartbeat", "#9F1239", "#FFE4E6"],
  "fast-dev": ["GitBranch", "#0C4A6E", "#BAE6FD"], "fast-nlp": ["Translate", "#713F12", "#FEF08A"], "lums-social": ["Handshake", "#134E4A", "#CCFBF1"], "lums-econ": ["ChartLineUp", "#1E293B", "#93C5FD"], "giki-auto": ["Drone", "#0E7490", "#ECFEFF"],
  "giki-motor": ["SteeringWheel", "#991B1B", "#FECACA"], "comsats-access": ["PersonArmsSpread", "#5B21B6", "#EDE9FE"], "comsats-iot": ["WifiHigh", "#065F46", "#D1FAE5"], "uet-energy": ["SolarPanel", "#A16207", "#FEFCE8"], "uet-build": ["Crane", "#9A3412", "#FFEDD5"],
  "ned-hw": ["Cpu", "#3F3F46", "#A7F3D0"], "air-aero": ["AirplaneTilt", "#1E40AF", "#EFF6FF"], "air-astro": ["Planet", "#1E1B4B", "#FDE047"], "bahria-mind": ["Leaf", "#4D7C0F", "#F7FEE7"], "bahria-ocean": ["Waves", "#075985", "#E0F2FE"], "nust-math": ["MathOperations", "#7F1D1D", "#FEF3C7"],
};
const out = {};
for (const [key, [name, back, front]] of Object.entries(MARKS)) {
  const paths = (await import(new URL(`${name}.es.js`, DEFS))).default.get("duotone");
  const icon = `<svg x="131" y="131" width="250" height="250" viewBox="0 0 256 256" fill="${front}">${renderToStaticMarkup(paths)}</svg>`;
  const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512"><rect width="512" height="512" fill="${back}"/><circle cx="256" cy="256" r="196" fill="none" stroke="${front}" stroke-width="7" opacity=".85"/><circle cx="256" cy="256" r="178" fill="none" stroke="${front}" stroke-width="2" opacity=".5"/>${icon}</svg>`;
  out[key] = (await sharp(Buffer.from(svg)).webp({ quality: 82 }).toBuffer()).toString("base64");
}
writeFileSync(fileURLToPath(new URL("../src/demo/logos.json", import.meta.url)), JSON.stringify(out, null, 1) + "\n");
console.log(Object.keys(out).length, "logos");
