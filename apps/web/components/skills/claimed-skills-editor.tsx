"use client";

import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { FormAlert } from "@/components/auth/form-alert";
import { Button, useOptionalToast } from "@/components/ui";
import { SkillPicker, type SkillOption } from "@/components/ventures/skill-picker";
import type { ActionError } from "@/lib/actions/result";
import { safeAction } from "@/lib/actions/safe-call";
import { saveClaimedSkills } from "@/lib/actions/skills";

const same = (a: readonly string[], b: readonly string[]) => a.length === b.length && a.every((v, i) => v === b[i]);

/** Add or remove self-named L0 claimed skills on /me/skills (UX-008). */
export function ClaimedSkillsEditor({ options, initial }: { options: SkillOption[]; initial: string[] }) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [baseline, setBaseline] = useState(initial);
  const [value, setValue] = useState(initial);
  const [error, setError] = useState<ActionError | null>(null);
  const [pending, startTransition] = useTransition();
  const dirty = !same(value, baseline);

  return (
    <div className="flex flex-col gap-3" data-testid="claimed-skills-editor">
      {error ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
      <SkillPicker id="claimed-skills-picker" label="Add a skill you have" options={options} value={value} onChange={setValue} max={10} />
      <div className="flex items-center gap-3">
        <Button
          type="button"
          variant="secondary"
          size="sm"
          loading={pending}
          loadingText="Saving…"
          disabled={!dirty}
          data-testid="save-claimed-skills"
          onClick={() =>
            startTransition(async () => {
              setError(null);
              const r = await safeAction(() => saveClaimedSkills(value));
              if (!r.ok) {
                setError(r);
                return;
              }
              setBaseline(r.data);
              setValue(r.data);
              toast({ title: "Claimed skills saved", tone: "success" });
              router.refresh();
            })
          }
        >
          Save claimed skills
        </Button>
        {dirty ? <span className="text-caption font-semibold text-[var(--signal-ink)]">Unsaved changes</span> : null}
      </div>
    </div>
  );
}
