import type { DescService } from "@bufbuild/protobuf";
import { CommunityService } from "@skilient/contracts/community/v1/community_pb";
import { ContentService } from "@skilient/contracts/content/v1/content_pb";
import { CredentialsService } from "@skilient/contracts/credentials/v1/credentials_pb";
import { IdentityService } from "@skilient/contracts/identity/v1/identity_pb";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { NotifyService } from "@skilient/contracts/notify/v1/notify_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { RankingService } from "@skilient/contracts/ranking/v1/ranking_pb";
import { TrustService } from "@skilient/contracts/trust/v1/trust_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";

/**
 * Every service method the Android app may call (docs/mobile/gateway.md), and who may call it:
 * - `public`: no token needed (what the sign-up screens read);
 * - `preGate`: any signed-in student, whatever is left to do first;
 * - `app`: a student whose stage is `ready` (gate.ts).
 *
 * A method that isn't here answers `not_available`. Left out on purpose:
 * - staff, organiser, recruiter, university, billing and hosting methods: those open skilient.com;
 * - the sign-in methods and `CreateUpload`: they go through /api/app/auth and /api/app/upload, which fill in what the
 *   app may not choose and re-encode images;
 * - methods that take the reader's id or key from their caller (`VisiblePosts`, `VentureCards`, `OpenSharedCv`), and
 *   `ResolveEmails`, which says whether an address has an account.
 */
export type Tag = "public" | "preGate" | "app";

export interface AllowedService<S extends DescService = DescService> {
  service: S;
  methods: Partial<Record<keyof S["method"] & string, Tag>>;
}

const allow = <S extends DescService>(service: S, methods: AllowedService<S>["methods"]): AllowedService => ({ service, methods }) as AllowedService;

export const ALLOWLIST: readonly AllowedService[] = [
  allow(IdentityService, {
    // Sign-up: the agreement's text, and the webmail domains refused at once.
    currentAgreementVersion: "public",
    personalEmailDomains: "public",
    getGateState: "preGate",
    myAccount: "preGate",
    acceptAgreement: "preGate",
    verifyTotp: "preGate",
    useBackupCode: "preGate",
    enrollTotp: "preGate",
    removeTotp: "preGate",
    createBackupCodes: "preGate",
    backupCodesRemaining: "preGate",
    listAuthenticators: "preGate",
    // Records "two-factor turned on" or "off" after the calls above, as web's actions do.
    logSecurityEvent: "preGate",
    requestAccountDeletion: "preGate",
    cancelAccountDeletion: "preGate",
    changePassword: "app",
    listSecurityEvents: "app",
    listSessions: "app",
    // Other devices, or every device; this device signs out through /api/app/auth/signout.
    signOut: "app",
  }),

  allow(PeopleService, {
    listUniversities: "public",
    domainDirectory: "public",
    // The person's own name, photo and badge counts, and the profile the deletion screen asks them to confirm.
    getShell: "preGate",
    getMyProfile: "preGate",
    getOnboarding: "preGate",
    departmentOptions: "preGate",
    usernameAvailable: "preGate",
    classmates: "preGate",
    setProfileImage: "preGate",
    saveUniversityStep: "preGate",
    saveProfileStep: "preGate",
    saveGithubStep: "preGate",
    saveSkillsStep: "preGate",
    saveLookingForStep: "preGate",
    completeOnboarding: "preGate",
    // Home's progress card
    nextBestAction: "app",
    todoCounts: "app",
    gettingStarted: "app",
    learnState: "app",
    setUiState: "app",
    seeTip: "app",
    // Profiles, friends and blocks
    getProfile: "app",
    profileCards: "app",
    updateProfile: "app",
    listFriends: "app",
    listFriendRequests: "app",
    pendingFriendRequestCount: "app",
    friendshipState: "app",
    // The last onboarding step offers classmates to add, as web's does.
    sendFriendRequest: "preGate",
    respondFriendRequest: "app",
    cancelFriendRequest: "app",
    unfriend: "app",
    listBlocks: "app",
    blockUser: "app",
    unblockUser: "app",
    listMutes: "app",
    muteUser: "app",
    searchPeople: "app",
    peopleYouMayKnow: "app",
    dismissSuggestion: "app",
    // Settings
    setChatPrefs: "app",
    setReadReceipts: "app",
    setLeaderboardOptOut: "app",
  }),

  allow(ContentService, {
    feedPage: "app",
    listPosts: "app",
    postCards: "app",
    pinnedAnnouncement: "app",
    pinnedUniversityAnnouncement: "app",
    createPost: "app",
    editPost: "app",
    deletePost: "app",
    votePoll: "app",
    rsvpEvent: "app",
    hidePost: "app",
    postComments: "app",
    addComment: "app",
    deleteComment: "app",
    pinComment: "app",
    surveyForPosts: "app",
    answerSurvey: "app",
    recordViews: "app",
    postInsights: "app",
  }),

  allow(MessagingService, {
    myThreads: "app",
    unreadChatCount: "app",
    getThread: "app",
    getOrCreateDm: "app",
    // The chat of an event the student registered for, a society or a venture they are in.
    eventChat: "app",
    societyChat: "app",
    ventureChat: "app",
    threadPeople: "app",
    threadMessages: "app",
    imageLinks: "app",
    sendMessage: "app",
    editMessage: "app",
    deleteMessage: "app",
    toggleReaction: "app",
    reactionSummary: "app",
    pinMessage: "app",
    threadPins: "app",
    markThreadRead: "app",
    markThreadDelivered: "app",
    dmReceipt: "app",
    respondDmRequest: "app",
    muteThread: "app",
    pinThread: "app",
    archiveThread: "app",
    leaveThread: "app",
    searchChats: "app",
    shareTargets: "app",
    sharePost: "app",
    undoShare: "app",
  }),

  allow(NotifyService, {
    myNotifications: "app",
    unreadCount: "app",
    markRead: "app",
    markAllRead: "app",
    touchActivity: "app",
    mySettings: "app",
    setPref: "app",
    myPushSettings: "app",
    setPushPref: "app",
    saveAppDevice: "app",
    // Signing out must stop this phone's pushes even while a new agreement or a deletion holds the account back.
    deleteAppDevice: "preGate",
  }),

  allow(WorkService, {
    // Onboarding's GitHub, skills and people steps
    githubOverview: "preGate",
    githubLoginOf: "preGate",
    mySkills: "preGate",
    skillCatalogue: "preGate",
    claimedSkills: "preGate",
    setClaimedSkills: "preGate",
    browseVentures: "preGate",
    // Skills, evidence, endorsements and credentials on Me and on profiles
    skillsOf: "app",
    skillEvidence: "app",
    myContributions: "app",
    contributionSummary: "app",
    endorsementsFor: "app",
    endorsementsGiven: "app",
    endorseOptions: "app",
    endorse: "app",
    hideEndorsement: "app",
    credentialsFor: "app",
    myCredentials: "app",
    // Ventures only where another screen names them: the feed, Explore, a profile, the score
    profileVentures: "app",
    ventureTitles: "app",
    followedVentureUpdates: "app",
    searchVentures: "app",
  }),

  allow(RankingService, {
    myScore: "app",
    tiersFor: "app",
    leaderboard: "app",
    leaderboardMe: "app",
    leaderboardFilters: "app",
  }),

  allow(CommunityService, {
    societyEvents: "app",
    eventPage: "app",
    registerEvent: "app",
    cancelRegistration: "app",
    myTickets: "app",
    eventTicket: "app",
    selfCheckIn: "app",
    submitEventFeedback: "app",
  }),

  allow(CredentialsService, {
    // The Record, with its claim card on the welcome screen
    myRecord: "app",
    recordWaiting: "app",
    claimRecordEntries: "app",
    startClaimEmail: "app",
    confirmClaimEmail: "app",
    setRecordDisplay: "app",
    reportRecordMistake: "app",
    createRecordShareLink: "app",
    revokeRecordShareLink: "app",
    recordHighlights: "app",
    profileCertificates: "app",
    // The CV: view and share (IssueCv makes the first one, as web's CV page does)
    myCv: "app",
    issueCv: "app",
    createCvShareLink: "app",
    revokeCvShareLink: "app",
  }),

  allow(TrustService, {
    submitReport: "app",
    myModerationNotice: "app",
    myRestriction: "app",
  }),
];

/**
 * All that an account with two-factor may do before its code: finish that step. Web's gate holds it on the code page
 * the same way (lib/auth/gate.ts), so a password alone can't delete the account or read anything in it.
 */
export const TWO_FACTOR_STEP: readonly string[] = [
  "skilient.identity.v1.IdentityService/GetGateState",
  "skilient.identity.v1.IdentityService/MyAccount",
  "skilient.identity.v1.IdentityService/VerifyTotp",
  "skilient.identity.v1.IdentityService/UseBackupCode",
];
