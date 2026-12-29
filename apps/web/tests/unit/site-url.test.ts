import { afterEach, describe, expect, it, vi } from "vitest";
import { verifyUrl } from "@/lib/cv/document";
import { siteUrl } from "@/lib/cv/site";

/** The address in the CV's QR code. The Azure images set only NEXT_PUBLIC_APP_URL, and printed localhost until 2026-12-29. */
describe("siteUrl", () => {
  afterEach(() => vi.unstubAllEnvs());
  const set = (site: string, app: string) => {
    vi.stubEnv("NEXT_PUBLIC_SITE_URL", site);
    vi.stubEnv("NEXT_PUBLIC_APP_URL", app);
  };

  it("uses the site address, then the image's app address, then localhost", () => {
    set("https://site.test/", "https://app.test");
    expect(siteUrl()).toBe("https://site.test");
    set("", "https://app.test/");
    expect(verifyUrl(siteUrl(), "43YX4NQQAJ")).toBe("https://app.test/verify/43YX4NQQAJ");
    set("", "");
    expect(siteUrl()).toBe("http://localhost:3000");
  });
});
