"use client";

import { Buildings, GithubLogo, ShieldCheck, Sparkle, UsersThree } from "@phosphor-icons/react/dist/ssr";
import { useState, useSyncExternalStore, useTransition } from "react";
import { FormAlert } from "@/components/auth/form-alert";
import { ConnectGithubButton } from "@/components/github/connect-button";
import { SyncStatus } from "@/components/github/sync-status";
import { StepForm } from "@/components/onboarding/step-form";
import { AddFriendButton } from "@/components/friends/add-friend-button";
import { BatchSelect } from "@/components/profile/batch-select";
import { DepartmentSelect } from "@/components/profile/department-select";
import { ImageUpload } from "@/components/profile/image-upload";
import { LookingForFields } from "@/components/profile/looking-for-fields";
import { UsernameField } from "@/components/profile/username-field";
import { SkillPicker, type SkillOption } from "@/components/ventures/skill-picker";
import {
  Avatar,
  Badge,
  Button,
  EmptyState,
  Field,
  FieldError,
  Input,
  Label,
  Select,
  SelectContent,
  SelectItem,
  SelectTrigger,
  SelectValue,
  SkillChip,
  Textarea,
} from "@/components/ui";
import {
  finishOnboarding,
  saveGithubStep,
  saveLookingForStep,
  saveProfileStep,
  saveSkillsStep,
  saveUniversityStep,
} from "@/lib/actions/onboarding";
import type { ActionError } from "@/lib/actions/result";
import type { UniversityRef } from "@/lib/auth/email-domain";
import type { GithubSync } from "@/lib/data/github";
import type { LookingFor } from "@/lib/profile/options";

// Step 1 ------------------------------------------------------------------------------

export function UniversityStep(props: {
  university: UniversityRef | null;
  choices: UniversityRef[];
  department: string | null;
  programme: string | null;
  graduationYear: number | null;
  campus: string | null;
  departments?: string[];
}) {
  return (
    <StepForm action={saveUniversityStep}>
      {(errors) => (
        <>
          {props.university && props.choices.length <= 1 ? (
            <p className="flex items-start gap-2 rounded-md border border-border-default bg-bg-subtle px-3 py-2.5 text-body">
              <Buildings aria-hidden weight="bold" className="mt-1 size-4 shrink-0 text-text-muted" />
              <span>
                <span className="block text-body-sm text-text-secondary">University</span>
                <strong className="font-semibold">{props.university.name}</strong>
              </span>
            </p>
          ) : (
            <div className="flex flex-col gap-2">
              <Label id="university-label">University</Label>
              <Select name="universityId" defaultValue={props.university?.id}>
                <SelectTrigger aria-labelledby="university-label" aria-invalid={errors.universityId ? true : undefined}>
                  <SelectValue placeholder="Choose your university" />
                </SelectTrigger>
                <SelectContent>
                  {props.choices.map((u) => (
                    <SelectItem key={u.id} value={u.id}>
                      {u.name}
                    </SelectItem>
                  ))}
                </SelectContent>
              </Select>
              {errors.universityId ? <FieldError>{errors.universityId}</FieldError> : null}
            </div>
          )}
          <DepartmentSelect defaultValue={props.department} error={errors.department} options={props.departments} />
          <Field id="programme" label="Programme" helper="For example BS Computer Science or BBA." error={errors.programme}>
            <Input id="programme" name="programme" maxLength={80} defaultValue={props.programme ?? ""} aria-describedby="programme-helper" />
          </Field>
          <BatchSelect defaultValue={props.graduationYear} error={errors.graduationYear} />
          <Field id="campus" label="Campus (optional)" helper="If your university has more than one." error={errors.campus}>
            <Input id="campus" name="campus" maxLength={60} defaultValue={props.campus ?? ""} aria-describedby="campus-helper" />
          </Field>
        </>
      )}
    </StepForm>
  );
}

// Step 2 ------------------------------------------------------------------------------

interface ProfileDraft {
  username?: string;
  bio?: string;
}

export function profileDraftKey(userId?: string): string {
  return `skilient:onboarding:profile:${userId ?? "anon"}`;
}

const draftListeners = new Set<() => void>();
const memoryDrafts = new Map<string, string>();

function subscribeDraft(listener: () => void) {
  draftListeners.add(listener);
  return () => {
    draftListeners.delete(listener);
  };
}

function notifyDraftListeners() {
  for (const listener of draftListeners) listener();
}

function readRawProfileDraft(key: string): string | null {
  try {
    return window.sessionStorage.getItem(key);
  } catch {
    return memoryDrafts.get(key) ?? null;
  }
}

function parseProfileDraft(raw: string | null): ProfileDraft | null {
  if (!raw) return null;
  try {
    const parsed = JSON.parse(raw) as unknown;
    if (!parsed || typeof parsed !== "object") return null;
    const obj = parsed as Record<string, unknown>;
    return {
      username: typeof obj.username === "string" ? obj.username : undefined,
      bio: typeof obj.bio === "string" ? obj.bio : undefined,
    };
  } catch {
    return null;
  }
}

function writeProfileDraft(key: string, draft: { username: string; bio: string }) {
  const serialized = JSON.stringify(draft);
  try {
    window.sessionStorage.setItem(key, serialized);
  } catch {
    memoryDrafts.set(key, serialized);
  }
  notifyDraftListeners();
}

function clearProfileDraft(key: string) {
  memoryDrafts.delete(key);
  try {
    window.sessionStorage.removeItem(key);
  } catch {
    // Ignore storage errors.
  }
  notifyDraftListeners();
}

export function ProfileStep(props: { userId?: string; fullName: string; username: string | null; bio: string | null; avatarUrl: string | null }) {
  const initialUsername = props.username ?? "";
  const initialBio = props.bio ?? "";
  const draftKey = profileDraftKey(props.userId);
  // Restore unsaved edits when returning to /onboarding/profile after clicking Back (UX-043).
  const rawDraft = useSyncExternalStore(
    subscribeDraft,
    () => readRawProfileDraft(draftKey),
    () => null,
  );
  const draft = parseProfileDraft(rawDraft);
  const username = draft?.username ?? initialUsername;
  const bio = draft?.bio ?? initialBio;

  const persist = (nextUsername: string, nextBio: string) => {
    if (nextUsername === initialUsername && nextBio === initialBio) {
      clearProfileDraft(draftKey);
    } else {
      writeProfileDraft(draftKey, { username: nextUsername, bio: nextBio });
    }
  };

  return (
    <div className="flex flex-col gap-6">
      <div className="flex flex-col gap-2">
        <span className="text-label text-text-secondary uppercase">Photo (optional)</span>
        <ImageUpload kind="avatar" name={props.fullName} currentUrl={props.avatarUrl} />
      </div>
      <StepForm action={saveProfileStep} onSuccess={() => clearProfileDraft(draftKey)}>
        {(errors) => (
          <>
            <UsernameField
              defaultValue={props.username}
              value={username}
              onValueChange={(next) => persist(next, bio)}
              error={errors.username}
            />
            <Field id="bio" label="One-line intro (optional)" helper="What you build, study or want to work on." error={errors.bio}>
              <Textarea
                id="bio"
                name="bio"
                rows={2}
                maxLength={280}
                value={bio}
                onChange={(e) => persist(username, e.target.value)}
                placeholder="Final-year CS student building a campus ride-share app"
                aria-describedby="bio-helper"
              />
            </Field>
          </>
        )}
      </StepForm>
    </div>
  );
}

// Step 3 ------------------------------------------------------------------------------

export function GithubStep({
  configured,
  account,
  sync,
  outcome,
}: {
  configured: boolean;
  account: { login: string; revoked: boolean } | null;
  sync: GithubSync | null;
  outcome: { tone: "success" | "error"; message: string } | null;
}) {
  const connected = account !== null && !account.revoked;
  return (
    <div className="flex flex-col gap-6">
      {outcome ? <FormAlert tone={outcome.tone}>{outcome.message}</FormAlert> : null}
      {connected ? (
        <div className="flex flex-col gap-3 rounded-md border border-border-default bg-bg-subtle px-4 py-3">
          <p className="flex items-center gap-2 text-body font-semibold">
            <GithubLogo aria-hidden weight="bold" className="size-5 text-text-muted" />
            Connected as <span className="font-mono">@{account.login}</span>
          </p>
          <SyncStatus sync={sync} />
        </div>
      ) : (
        <div className="flex flex-col gap-5 text-body">
          <div className="flex items-start gap-3">
            <GithubLogo aria-hidden weight="bold" className="mt-1 size-5 shrink-0 text-text-muted" />
            <p>
              You choose which repositories the Skilient GitHub App can read, private ones included. We read the
              languages, frameworks and tools your own commits use, and your merged pull requests. That&apos;s how your
              skills get verified levels.
            </p>
          </div>
          <div className="flex items-start gap-3">
            <ShieldCheck aria-hidden weight="bold" className="mt-1 size-5 shrink-0 text-text-muted" />
            <p>
              We never write to your repositories, never store your code, and never show a private repository&apos;s
              name to anyone but you. You can disconnect at any time.
            </p>
          </div>
          {configured ? <ConnectGithubButton returnTo="onboarding" /> : null}
          <p className="rounded-md border border-border-default bg-bg-subtle px-3 py-2.5 text-body-sm text-text-secondary">
            {configured
              ? "Connecting takes a minute. If you skip it now, \u201cConnect GitHub\u201d stays on your getting-started checklist."
              : "Connecting GitHub isn't switched on yet. Skip for now: \u201cConnect GitHub\u201d stays on your getting-started checklist."}
          </p>
        </div>
      )}
      <StepForm
        action={saveGithubStep}
        submitLabel={connected ? "Continue" : "Skip for now"}
        pendingLabel={connected ? "Saving…" : "Skipping…"}
        submitVariant={connected ? "primary" : "secondary"}
      >
        {() => <input type="hidden" name="choice" value={connected ? "connected" : "skipped"} />}
      </StepForm>
    </div>
  );
}

// Step 4 ------------------------------------------------------------------------------

export function SkillsStep({
  skills,
  githubConnected,
  options,
  initialClaimed,
}: {
  skills: { name: string; level: 1 | 2 | 3 | 4 }[];
  githubConnected: boolean;
  options: SkillOption[];
  initialClaimed: string[];
}) {
  const [claimed, setClaimed] = useState<string[]>(initialClaimed);
  return (
    <StepForm action={saveSkillsStep}>
      {() => (
        <div className="flex flex-col gap-5">
          <p className="text-body text-text-secondary">
            Every skill on Skilient comes with proof. Skills found in your code get a level; teammates and teachers can
            raise it by confirming your work. Skills you add yourself show as &ldquo;claimed&rdquo; and earn no points until
            they&apos;re verified. Anything below the first level stays private to you.
          </p>
          {skills.length ? (
            // The first proof: what the code they just connected already shows.
            <div className="neu-well flex flex-col gap-3 p-4" data-testid="detected-skills">
              <p className="text-body font-semibold text-text-primary">
                Found in your code so far: {skills.length} {skills.length === 1 ? "skill" : "skills"}
              </p>
              <ul className="flex flex-wrap gap-2">
                {skills.map((k) => (
                  <li key={k.name}>
                    <SkillChip name={k.name} level={k.level} verified />
                  </li>
                ))}
              </ul>
              <p className="text-body-sm text-text-secondary">More appear as the rest of your repositories are read. Each one shows how to raise its level.</p>
            </div>
          ) : (
            <EmptyState
              icon={<Sparkle aria-hidden className="size-8" />}
              title={githubConnected ? "Reading your repositories" : "No skills detected yet"}
              description={
                githubConnected
                  ? "Your code is being read now. Verified skills appear on your profile with their level, usually within a few minutes."
                  : "Connect GitHub and your verified skills appear here with their level and how to improve them."
              }
            />
          )}
          <div className="neu-tile flex flex-col gap-2 p-4" data-testid="onboarding-claimed-skills">
            <input type="hidden" name="claimedSkillsSubmitted" value="1" />
            {claimed.map((id) => (
              <input key={id} type="hidden" name="claimedSkills" value={id} />
            ))}
            <SkillPicker
              id="onboarding-claimed"
              label="Add a skill you have (optional, shown as claimed)"
              options={options}
              value={claimed}
              onChange={setClaimed}
              max={10}
            />
            <p className="text-caption text-text-secondary">Private to you until verified by GitHub, a teammate, or a proof task.</p>
          </div>
        </div>
      )}
    </StepForm>
  );
}

// Step 5 ------------------------------------------------------------------------------

export function LookingForStep(props: { lookingFor: LookingFor[]; recruiterVisible: boolean; recruiterPortal: boolean }) {
  return (
    <StepForm action={saveLookingForStep}>
      {() => <LookingForFields defaultValues={props.lookingFor} defaultRecruiterVisible={props.recruiterVisible} showRecruiter={props.recruiterPortal} />}
    </StepForm>
  );
}

// Step 6 ------------------------------------------------------------------------------

export interface ClassmateCard {
  username: string;
  fullName: string;
  department: string | null;
  graduationYear: number | null;
  avatarUrl: string | null;
}

export interface OpenVentureCard {
  id: string;
  title: string;
  type: "project" | "startup";
  summary: string;
  openSlots: number;
  universityName: string;
  skills: string[];
}

export function PeopleStep({
  classmates,
  universityName,
  ventures,
}: {
  classmates: ClassmateCard[];
  universityName: string | null;
  ventures: OpenVentureCard[];
}) {
  const [error, setError] = useState<ActionError | null>(null);
  const [pending, startTransition] = useTransition();
  return (
    <div className="flex flex-col gap-6">
      <section aria-labelledby="classmates">
        <h2 id="classmates" className="text-h4">
          Classmates on Skilient
        </h2>
        {classmates.length ? (
          <ul className="mt-3 divide-y divide-border-muted rounded-lg border border-border-default">
            {classmates.map((c) => (
              <li key={c.username} className="flex items-center gap-3 px-4 py-3">
                <Avatar name={c.fullName} src={c.avatarUrl} size="md" />
                <span className="min-w-0 flex-1">
                  <span className="block truncate text-body font-semibold">{c.fullName}</span>
                  <span className="block text-body-sm text-text-secondary">
                    {[c.department, c.graduationYear ? `Class of ${c.graduationYear}` : null].filter(Boolean).join(" · ")}
                  </span>
                </span>
                <AddFriendButton username={c.username} fullName={c.fullName} />
              </li>
            ))}
          </ul>
        ) : (
          <EmptyState
            className="mt-3"
            icon={<UsersThree aria-hidden className="size-8" />}
            title="You're early"
            description="Nobody from your department and batch has joined yet. Invite them: the more of you here, the better your feed."
          />
        )}
      </section>
      <section aria-labelledby="ventures" data-testid="onboarding-open-ventures">
        <h2 id="ventures" className="text-h4">
          Open ventures{universityName ? ` at ${universityName}` : ""}
        </h2>
        {ventures.length ? (
          <ul className="mt-3 flex flex-col gap-2">
            {ventures.map((v) => (
              <li key={v.id} className="neu-tile flex flex-col gap-1.5 p-4" data-testid="onboarding-venture-card">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <span className="text-body font-semibold text-text-primary">{v.title}</span>
                  <div className="flex items-center gap-1.5">
                    <Badge tone="neutral">{v.type === "startup" ? "Startup" : "Project"}</Badge>
                    <Badge tone="info">
                      {v.openSlots} open {v.openSlots === 1 ? "place" : "places"}
                    </Badge>
                  </div>
                </div>
                {v.summary ? <p className="line-clamp-2 text-body-sm text-text-secondary">{v.summary}</p> : null}
                {v.skills.length ? (
                  <p className="text-caption text-text-secondary">{v.skills.join(" · ")}</p>
                ) : null}
              </li>
            ))}
          </ul>
        ) : (
          <p className="mt-2 text-body-sm text-text-secondary">
            No open ventures yet. Ventures are projects you build with others, and finished ones count most toward your rank.
          </p>
        )}
      </section>
      {error ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
      <p className="text-body-sm text-text-secondary sm:text-right">Nothing here is required: you can add people any time from Friends.</p>
      <Button
        size="lg"
        className="sm:self-end"
        loading={pending}
        loadingText="Finishing…"
        onClick={() =>
          startTransition(async () => {
            setError(null);
            const result = await finishOnboarding();
            if (result && !result.ok) setError(result);
          })
        }
      >
        Finish
      </Button>
    </div>
  );
}
