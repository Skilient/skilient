import type { ServiceImpl } from "@connectrpc/connect";
import type { MarketService } from "@skilient/contracts/market/v1/market_pb";
import { refused } from "../refusals";
import { portals, type Portals } from "../store/db";
import { campusApi } from "./campus";
import { recruitApi } from "./recruit";
import { studentsApi } from "./students";
import { uniApi } from "./uni";
import type { ApiDeps } from "./util";

export type { ApiDeps } from "./util";
type Method = keyof ServiceImpl<typeof MarketService>;

const R: (keyof Portals)[] = ["recruiter"];
const U: (keyof Portals)[] = ["university"];
const BOTH: (keyof Portals)[] = ["university", "recruiter"];

/**
 * Which portal each method belongs to (web's PORTAL_ROUTES: /recruit, /org, /companies, the student side's
 * /openings/{jobs,applications,contact-requests} and Settings' recruiter parts, /uni, /fairs). With the
 * portal off the method refuses as not found, so web returns 404 there too. Staff methods, Openings, sales leads,
 * events, the /u pages and other services' batch reads are not gated.
 */
export const PORTAL: Partial<Record<Method, (keyof Portals)[]>> = {
  createOrganization: R, myOrg: R, inviteOrgMember: R, acceptOrgInvite: R, myOrgInvites: R, orgInvitePreview: R, orgMembersList: R,
  removeOrgMember: R, revokeOrgInvite: R, setOrgMemberRole: R, orgActivity: R, submitOrgDocument: R, myOrgDocument: R,
  talentExplore: R, searchTalent: R, talentFacets: R, recruitCandidate: R, candidateForCode: R, sendContactRequest: R, orgContactRequests: R,
  addNote: R, deleteNote: R, notesFor: R, createShortlist: R, deleteShortlist: R, renameShortlist: R, reorderShortlist: R, addToShortlist: R,
  removeFromShortlist: R, shortlistGet: R, shortlistsList: R, saveSearch: R, deleteSavedSearch: R, savedSearchesList: R,
  myContactRequests: R, respondContactRequest: R, closeContactChat: R, myRecruiterPrefs: R, saveRecruiterPrefs: R, blockCompany: R,
  unblockCompany: R, myBlockedCompanies: R, myProfileViewers: R,
  saveJob: R, publishJob: R, closeJob: R, reopenPausedJob: R, chooseSeats: R, jobsForOrg: R, jobGet: R, jobPublic: R, applyToJob: R, withdrawJobApplication: R, jobApplicants: R,
  moveApplication: R, bulkMoveApplications: R, applicationGet: R, hiresList: R, answerHireOutcome: R, inviteToApply: R, companyPage: R, updateCompanyPage: R,
  saveCompetition: R, submitCompetition: R, competitionManage: R, competitionsForOrg: R, scoreTeam: R, finishCompetition: R,
  apiSettings: R, createApiToken: R, revokeApiToken: R, createWebhook: R, deleteWebhook: R, orgAnalytics: R,
  apiCandidate: R, apiJobApplications: R, apiShortlists: R, apiShortlistCandidates: R,
  myUni: U, submitUniClaim: U, myUniClaim: U, inviteUniAdmin: U, acceptUniInvite: U, uniInvitePreview: U, myUniInvites: U, revokeUniInvite: U,
  removeUniAdmin: U, setUniAdminRole: U, transferUniOwnership: U, uniAdminsList: U, requestUniDomain: U, uniDomains: U, requestFinalYearBatch: U,
  saveDepartment: U, deleteDepartment: U, saveProgramme: U, deleteProgramme: U, uniStructure: U, uniAuditList: U,
  uniEcosphere: U, saveEcosphereModules: U, saveBranding: U, setBrandingImage: U, saveEcosphereStructure: U, saveEcospherePage: U, deleteEcospherePage: U,
  saveBadge: U, archiveBadge: U, awardBadge: U, revokeAward: U, uniBadges: U, uniSaveSemester: U, uniDeleteSemester: U, uniCalendar: U,
  uniAddExamPeriod: U, uniRemoveExamPeriod: U, saveUniQuestion: U, removeUniQuestion: U, uniQuestions: U,
  uniPostAnnouncement: U, uniEndAnnouncement: U, uniAnnouncements: U, uniHide: U, uniModeration: U, saveEvent: U, cancelEvent: U,
  eventCheckinCode: U, uniEvents: U, saveHackathon: U, uniHackathons: U, finishHackathon: U,
  universityStudentRecord: U, uniStudents: U, uniDashboard: U, uniHome: U,
  saveJobFair: U, setJobFairStatus: U, inviteFairCompany: U, uniFair: U, uniFairs: U,
  acceptFairInvite: BOTH, fairInvitePreview: BOTH, saveBooth: BOTH, addBoothSlots: BOTH, leaveFairBooth: BOTH, myFairBooths: BOTH, joinFairQueue: BOTH,
  boothQueue: BOTH, fairCallNext: BOTH, answerFairCall: BOTH, fairMark: BOTH, bookFairSlot: BOTH, fairView: BOTH,
  // Hackathon judges were faculty, whose portal was removed (December 2026 rework, part 1): judging stays with the
  // (closed) university portal until it is decided who judges.
  judgeScoreTeam: U, myJudging: U, judgeHackathon: U,
};

export function createApi(deps: ApiDeps): ServiceImpl<typeof MarketService> {
  const impl = { ...recruitApi(deps), ...uniApi(deps), ...campusApi(deps), ...studentsApi(deps) } as ServiceImpl<typeof MarketService>;
  const gated = {} as Record<string, unknown>;
  for (const [name, fn] of Object.entries(impl) as [Method, (req: unknown, ctx: unknown) => Promise<unknown>][]) {
    const needs = PORTAL[name];
    gated[name] = needs
      ? async (req: unknown, ctx: unknown) => {
          const p = await portals(deps.sql);
          if (needs.some((x) => !p[x])) throw refused("portal_closed");
          return fn(req, ctx);
        }
      : fn;
  }
  return gated as ServiceImpl<typeof MarketService>;
}
