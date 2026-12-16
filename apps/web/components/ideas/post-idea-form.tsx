"use client";

import type { Route } from "next";
import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { Button, FieldError, Input, Textarea, useOptionalToast } from "@/components/ui";
import { SkillPicker, type SkillOption } from "@/components/ventures/skill-picker";
import { createIdeaAction } from "@/lib/actions/ideas";

export function PostIdeaForm({ skills }: { skills: SkillOption[] }) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [open, setOpen] = useState(false);
  const [title, setTitle] = useState("");
  const [problem, setProblem] = useState("");
  const [skillIds, setSkillIds] = useState<string[]>([]);
  const [teamSize, setTeamSize] = useState(4);
  const [link, setLink] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  if (!open) {
    return (
      <Button type="button" onClick={() => setOpen(true)} data-testid="open-post-idea">
        Post an idea
      </Button>
    );
  }

  return (
    <form
      method="post"
      className="neu-card flex flex-col gap-4 p-5"
      data-testid="post-idea-form"
      onSubmit={(e) => {
        e.preventDefault();
        setError(null);
        startTransition(async () => {
          const res = await createIdeaAction({ title, problem, skillIds, teamSize, link });
          if (res.ok) {
            toast({ title: "Project idea posted.", tone: "success" });
            router.push(`/ideas/${res.data.id}` as Route);
            router.refresh();
          } else {
            setError(res.message);
          }
        });
      }}
    >
      <div className="flex items-center justify-between gap-2">
        <h2 className="text-h4">Post a project idea</h2>
        <Button type="button" variant="ghost" size="sm" onClick={() => setOpen(false)}>
          Cancel
        </Button>
      </div>
      <p className="text-body-sm text-text-secondary">
        Visible to students at every university on Skilient. Anyone can vote on it, ask questions, or start a venture from it. Up to 3 ideas a week.
      </p>

      <label className="flex flex-col gap-1 text-body-sm font-medium">
        Title
        <Input value={title} onChange={(e) => setTitle(e.target.value)} placeholder="e.g. Offline Urdu flashcard trainer for medical students" maxLength={120} required />
      </label>

      <label className="flex flex-col gap-1 text-body-sm font-medium">
        Problem &amp; what you&apos;d build (up to 2,000 characters)
        <Textarea value={problem} onChange={(e) => setProblem(e.target.value)} rows={4} maxLength={2000} placeholder="What problem does this solve, and what would the first version look like?" required />
      </label>

      <div className="grid gap-4 sm:grid-cols-2">
        <label className="flex flex-col gap-1 text-body-sm font-medium">
          Suggested team size (2–6)
          <Input
            type="number"
            min={2}
            max={6}
            value={teamSize}
            onChange={(e) => setTeamSize(Math.min(6, Math.max(2, Number(e.target.value) || 4)))}
          />
        </label>
        <label className="flex flex-col gap-1 text-body-sm font-medium">
          Optional reference link (https://)
          <Input type="url" value={link} onChange={(e) => setLink(e.target.value)} placeholder="https://..." maxLength={500} />
        </label>
      </div>

      <div className="flex flex-col gap-1">
        <span className="text-body-sm font-medium">Skills wanted</span>
        <SkillPicker skills={skills} selected={skillIds} onChange={setSkillIds} max={10} />
      </div>

      {error ? <FieldError>{error}</FieldError> : null}

      <div className="flex justify-end gap-2">
        <Button type="button" variant="ghost" onClick={() => setOpen(false)}>
          Cancel
        </Button>
        <Button type="submit" loading={pending}>
          Publish idea
        </Button>
      </div>
    </form>
  );
}
