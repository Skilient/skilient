"use client";

import { Lock } from "@phosphor-icons/react/dist/ssr";
import { useState, useTransition } from "react";
import { FormAlert } from "@/components/auth/form-alert";
import { Badge, ConfirmDialog, EmptyState, Switch } from "@/components/ui";
import { setRepoExcluded } from "@/lib/actions/github";
import type { ActionError } from "@/lib/actions/result";
import type { GithubRepoRow } from "@/lib/data/github";

const KIND_LABEL = { owned: "Yours", collaborator: "Collaborator", fork: "Fork", template: "From a template" } as const;

/**
 * The repositories the student shared, each with a switch to keep it out of their skills.
 * Turning a repository off opens a ConfirmDialog first so verified skills are never dropped
 * silently (UX-092).
 */
export function RepoList({ repos }: { repos: GithubRepoRow[] }) {
  const [error, setError] = useState<ActionError | null>(null);
  const [dialogError, setDialogError] = useState<string | null>(null);
  const [confirmRepo, setConfirmRepo] = useState<GithubRepoRow | null>(null);
  const [pendingId, setPendingId] = useState<number | null>(null);
  const [excluded, setExcluded] = useState(() => new Map(repos.map((r) => [r.repoId, r.excluded])));
  const [, startTransition] = useTransition();

  if (!repos.length) {
    return (
      <EmptyState
        title="No repositories yet"
        description="Repositories you share with the Skilient App appear here. To add more, change the App's repository access on GitHub, then resync."
      />
    );
  }

  function toggle(repoId: number, count: boolean, fromDialog = false) {
    setError(null);
    setDialogError(null);
    setPendingId(repoId);
    setExcluded((m) => new Map(m).set(repoId, !count));
    startTransition(async () => {
      const form = new FormData();
      form.set("repoId", String(repoId));
      form.set("excluded", String(!count));
      const result = await setRepoExcluded(form);
      if (!result.ok) {
        if (fromDialog) setDialogError(result.message);
        else setError(result);
        setExcluded((m) => new Map(m).set(repoId, count));
      } else if (fromDialog) {
        setConfirmRepo(null);
      }
      setPendingId(null);
    });
  }

  return (
    <div className="flex flex-col gap-3">
      {error ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
      <ul className="divide-y divide-border-muted rounded-lg border border-border-default">
        {repos.map((repo) => {
          const counted = !excluded.get(repo.repoId);
          const labelId = `repo-${repo.repoId}`;
          return (
            <li key={repo.repoId} className="flex items-center gap-3 px-4 py-3">
              <span className="min-w-0 flex-1">
                <span id={labelId} className="block truncate font-mono text-code">
                  {repo.fullName}
                </span>
                <span className="mt-1 flex flex-wrap gap-1.5">
                  {repo.private ? (
                    <Badge>
                      <Lock aria-hidden weight="bold" className="size-3" />
                      Private
                    </Badge>
                  ) : null}
                  {repo.kind ? <Badge>{KIND_LABEL[repo.kind]}</Badge> : <Badge>Checking…</Badge>}
                  {!counted ? <Badge tone="warning">Excluded</Badge> : null}
                </span>
              </span>
              <Switch
                checked={counted}
                disabled={pendingId === repo.repoId}
                onCheckedChange={(value) => {
                  if (!value) {
                    setDialogError(null);
                    setConfirmRepo(repo);
                    return;
                  }
                  toggle(repo.repoId, true);
                }}
                aria-labelledby={labelId}
                aria-describedby="repo-switch-help"
              />
            </li>
          );
        })}
      </ul>
      <p id="repo-switch-help" className="text-body-sm text-text-muted">
        Switch a repository off to keep it out of your skills. Private repository names are only ever shown to you.
        {repos.some((r) => !r.kind) ? " Repository checks usually take 1–2 minutes." : ""}
      </p>
      <ConfirmDialog
        open={confirmRepo !== null}
        onOpenChange={(open) => {
          if (!open) {
            setConfirmRepo(null);
            setDialogError(null);
          }
        }}
        title={confirmRepo ? `Exclude ${confirmRepo.fullName}?` : ""}
        description={
          confirmRepo
            ? `Excluding ${confirmRepo.fullName} removes its commits from your verified skills and may lower or remove skills proved only by this repo.`
            : undefined
        }
        confirmLabel="Exclude repository"
        loadingLabel="Excluding…"
        danger
        loading={confirmRepo !== null && pendingId === confirmRepo.repoId}
        error={dialogError}
        onConfirm={() => {
          if (confirmRepo) toggle(confirmRepo.repoId, false, true);
        }}
        testId="exclude-repo-dialog"
      />
    </div>
  );
}
