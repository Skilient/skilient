import "server-only";

import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { unstable_cache } from "next/cache";
import { bind } from "@/lib/services/transport";

export interface Agreement {
  version: number;
  title: string;
  body: string;
  summary: string;
}

/**
 * The current published agreement (identity's newest published version), or null if none is published. Public
 * text: read without the visitor's session and cached for five minutes; a failed read throws and is not cached.
 */
export const getCurrentAgreement = unstable_cache(
  async (): Promise<Agreement | null> => {
    const a = await bind(IdentityService, {}).currentAgreementVersion({ withText: true });
    return a.version ? { version: a.version, title: a.title, body: a.bodyMd, summary: a.summaryMd } : null;
  },
  ["agreement-v2"],
  { revalidate: 300 },
);
