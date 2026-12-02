/**
 * Which container hosts which service (packages/host/src/placement.ts; deploy/modules/apps.bicep). Web reaches
 * a service at `SERVICE_URL_<NAME>` when set, else at its container's URL: `CORE_A_URL`, `CORE_B_URL`.
 * tests/unit/services-placement.test.ts keeps this equal to the host's table.
 */
export const PLACEMENT: Readonly<Record<string, "core-a" | "core-b" | "realtime">> = {
  identity: "core-a",
  people: "core-a",
  content: "core-a",
  notify: "core-a",
  trust: "core-a",
  media: "core-a",
  messaging: "core-b",
  work: "core-b",
  ranking: "core-b",
  community: "core-b",
  credentials: "core-b",
  market: "core-b",
  billing: "core-b",
  realtime: "realtime",
};

const GROUP_ENV = { "core-a": "CORE_A_URL", "core-b": "CORE_B_URL", realtime: "REALTIME_URL" } as const;

export function resolveServiceUrl(name: string, env: Record<string, string | undefined> = process.env): string | undefined {
  const explicit = env[`SERVICE_URL_${name.toUpperCase().replace(/-/g, "_")}`];
  if (explicit) return explicit;
  const group = PLACEMENT[name];
  return group ? env[GROUP_ENV[group]] : undefined;
}

/** By convention the Protobuf package is `skilient.<service>.v1`. */
export function serviceNameOf(typeName: string): string {
  const part = typeName.split(".")[1];
  if (!part) throw new Error(`unexpected service type name ${typeName}`);
  return part.replace(/_/g, "-");
}
