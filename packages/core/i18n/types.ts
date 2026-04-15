// Supported locales for the Multica app UI.
// Korean is listed first because it is the default for this build.
export type Locale = "ko" | "en";

export const LOCALES: { value: Locale; label: string; nativeLabel: string }[] = [
  { value: "ko", label: "Korean", nativeLabel: "한국어" },
  { value: "en", label: "English", nativeLabel: "English" },
];

export const DEFAULT_LOCALE: Locale = "ko";

/**
 * Strongly-typed translation dictionary shape.
 * Both `ko.ts` and `en.ts` must satisfy this contract — TypeScript ensures
 * every string has a translation in every locale.
 */
export interface Dict {
  common: {
    save: string;
    cancel: string;
    delete: string;
    edit: string;
    create: string;
    close: string;
    back: string;
    next: string;
    continue: string;
    confirm: string;
    loading: string;
    saving: string;
    creating: string;
    deleting: string;
    search: string;
    optional: string;
    required: string;
    or: string;
    yes: string;
    no: string;
  };
  nav: {
    inbox: string;
    myIssues: string;
    issues: string;
    projects: string;
    autopilot: string;
    agents: string;
    runtimes: string;
    skills: string;
    chat: string;
    settings: string;
    workspace: string;
    configure: string;
    pinned: string;
    workspaces: string;
    pendingInvitations: string;
    createWorkspace: string;
    join: string;
    decline: string;
    logOut: string;
    newIssue: string;
  };
  auth: {
    signInTitle: string;
    signInDescription: string;
    email: string;
    emailPlaceholder: string;
    emailRequired: string;
    sendCode: string;
    sendingCode: string;
    checkEmailTitle: string;
    checkEmailDescription: string;
    invalidCode: string;
    failedSendCode: string;
    failedResendCode: string;
    resendCode: string;
    resendIn: string;
    continueWithGoogle: string;
    authorizeCli: string;
    authorizeCliDescription: string;
    authorize: string;
    authorizing: string;
    useDifferentAccount: string;
    failedAuthorizeCli: string;
  };
  settings: {
    title: string;
    myAccount: string;
    profile: string;
    appearance: string;
    apiTokens: string;
    language: string;
    general: string;
    repositories: string;
    members: string;
    workspaceFallback: string;
    theme: string;
    themeLight: string;
    themeDark: string;
    themeSystem: string;
    selectThemeAria: (label: string) => string;
    languageSectionTitle: string;
    languageSectionDescription: string;
    aiLanguageTitle: string;
    aiLanguageDescription: string;
    aiLanguageMatchUi: string;
    aiLanguageEnglish: string;
    aiLanguageKorean: string;
    languageSaved: string;
  };
  onboarding: {
    stepLanguage: string;
    stepWorkspace: string;
    stepRuntime: string;
    stepAgent: string;
    stepComplete: string;
    languageTitle: string;
    languageSubtitle: string;
    workspaceTitle: string;
    workspaceSubtitle: string;
    workspaceNameLabel: string;
    workspaceNamePlaceholder: string;
    workspaceUrlLabel: string;
    workspaceUrlPlaceholder: string;
    createWorkspace: string;
    creatingWorkspace: string;
    workspaceCreateFailed: string;
    workspaceSlugConflict: string;
    runtimeTitle: string;
    runtimeSubtitle: string;
    runtimeInstallCli: string;
    runtimeSetupStart: string;
    runtimeSetupNote: string;
    runtimeWaiting: string;
    runtimeConnectedOne: string;
    runtimeConnectedMany: (count: number) => string;
    runtimeContinue: string;
    runtimeSkip: string;
    agentTitle: string;
    agentSubtitle: string;
    agentNoRuntimeWarning: string;
    agentMasterName: string;
    agentMasterDescription: string;
    agentMasterInstructions: string;
    agentCodingName: string;
    agentCodingDescription: string;
    agentCodingInstructions: string;
    agentNameLabel: string;
    agentNamePlaceholder: string;
    agentDescriptionLabel: string;
    agentDescriptionPlaceholder: string;
    agentRuntimeLabel: string;
    agentRuntimeNone: string;
    agentRuntimeConnectFirst: string;
    agentVisibilityLabel: string;
    agentVisibilityWorkspace: string;
    agentVisibilityWorkspaceHint: string;
    agentVisibilityPrivate: string;
    agentVisibilityPrivateHint: string;
    createAgent: string;
    creatingAgent: string;
    backToTemplates: string;
    skipForNow: string;
    agentCreateFailed: string;
    completeTitle: string;
    completeWithAgent: (name: string) => string;
    completeWithoutAgent: string;
    completeLoading: string;
    completeAssignedTo: (name: string) => string;
    completeStatusTodo: string;
    completeStatusBacklog: string;
    goToWorkspace: string;
    issueHelloTitle: string;
    issueHelloDescription: string;
    issueRepoTitle: string;
    issueRepoDescription: string;
    issueSkillTitle: string;
    issueSkillDescription: string;
    issueInviteTitle: string;
    issueInviteDescription: string;
  };
}
