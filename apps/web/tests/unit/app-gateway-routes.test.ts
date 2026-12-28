import { readdirSync, readFileSync, statSync } from "node:fs";
import { join } from "node:path";
import { afterEach, beforeEach, describe, expect, it } from "vitest";

const HTTP_METHODS = ["GET", "HEAD", "POST", "PUT", "PATCH", "DELETE", "OPTIONS"];

function routeFiles(dir: string): string[] {
  return readdirSync(dir).flatMap((name) => {
    const full = join(dir, name);
    if (statSync(full).isDirectory()) return routeFiles(full);
    return /^route\.tsx?$/.test(name) ? [full] : [];
  });
}

const FILES = [...routeFiles("app/api/app"), "app/.well-known/assetlinks.json/route.ts"];

async function load(file: string): Promise<Record<string, unknown>> {
  return (await import(join(process.cwd(), file))) as Record<string, unknown>;
}

describe("the app gateway's flag (docs/mobile/plan.md §1)", () => {
  const before = process.env.APP_GATEWAY;
  beforeEach(() => {
    delete process.env.APP_GATEWAY;
  });
  afterEach(() => {
    if (before === undefined) delete process.env.APP_GATEWAY;
    else process.env.APP_GATEWAY = before;
  });

  it("finds the contract's routes", () => {
    expect(FILES.map((f) => f.replace(/^app\/(?:api\/app\/)?/, "").replace(/\/route\.ts$/, "")).sort()).toEqual(
      [
        ".well-known/assetlinks.json",
        "auth/code/confirm",
        "auth/code/request",
        "auth/google",
        "auth/password",
        "auth/refresh",
        "auth/reset/confirm",
        "auth/reset/request",
        "auth/signout",
        "auth/signup",
        "auth/verify-email",
        "config",
        "rpc/[...method]",
        "upload",
      ].sort(),
    );
  });

  it.each(FILES)("%s answers an empty 404 to every method while APP_GATEWAY is not on", async (file) => {
    const route = await load(file);
    const exported = HTTP_METHODS.filter((m) => m in route);
    // All of them: a method the route doesn't export would answer 405 and give the route away.
    expect(exported).toEqual(HTTP_METHODS);
    for (const flag of [undefined, "", "off", "1", "true", "ON"]) {
      if (flag === undefined) delete process.env.APP_GATEWAY;
      else process.env.APP_GATEWAY = flag;
      for (const method of exported) {
        const handler = route[method] as (r: Request) => Promise<Response>;
        const response = await handler(new Request("https://skilient.com/api/app/x", { method, headers: { authorization: "Bearer x" } }));
        expect([method, response.status, await response.text()]).toEqual([method, 404, ""]);
      }
    }
  });

  it.each(FILES)("%s is decided at request time, never built into a page", async (file) => {
    expect((await load(file)).dynamic).toBe("force-dynamic");
    expect(readFileSync(file, "utf8")).toContain("appRoute(");
  });

  it("with the flag on, a method the route has no handler for is a 405", async () => {
    process.env.APP_GATEWAY = "on";
    const { GET } = (await load("app/api/app/auth/password/route.ts")) as { GET: (r: Request) => Promise<Response> };
    const response = await GET(new Request("https://pr-1.skilient.com/api/app/auth/password"));
    expect([response.status, response.headers.get("allow")]).toEqual([405, "POST"]);
  });
});
