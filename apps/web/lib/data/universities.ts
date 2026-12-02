import "server-only";

import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import type { DirectoryUniversity, DomainDirectory } from "@/lib/auth/email-domain";
import { svc } from "@/lib/services/server";

/**
 * The public domain directory: every domain that admits students with its universities (people's
 * DomainDirectory) and the personal email domains (identity's PersonalEmailDomains), in parallel.
 */
export async function loadDomainDirectory(): Promise<DomainDirectory> {
  const [people, identity] = await Promise.all([svc(PeopleService), svc(IdentityService)]);
  const [dir, personal] = await Promise.all([people.domainDirectory({}), identity.personalEmailDomains({})]);
  const byDomain: Record<string, DirectoryUniversity[]> = {};
  for (const e of dir.entries) {
    if (!e.university) continue;
    (byDomain[e.domain] ??= []).push({ id: e.university.id, name: e.university.name, live: e.university.live });
  }
  for (const list of Object.values(byDomain)) list.sort((a, b) => a.name.localeCompare(b.name));
  return { domains: byDomain, personal: personal.domains };
}
