"use client";

import { Check, SealCheck } from "@phosphor-icons/react/dist/ssr";
import { useRouter } from "next/navigation";
import { useState, useTransition, type FormEvent } from "react";
import { FormAlert } from "@/components/auth/form-alert";
import { Button, Dialog, DialogClose, DialogContent, DialogFooter, DialogTrigger, Field, SheetContent, Textarea, useOptionalToast } from "@/components/ui";
import { applyToVenture, followVenture, leaveVenture, respondInvite, withdrawApplication } from "@/lib/actions/ventures";
import type { ActionError, ActionResult } from "@/lib/actions/result";
import type { DeclinedApplication, VentureDetail, VentureStatus, VentureVisibility } from "@/lib/data/ventures";

const shortDate = (iso: string) => new Date(iso).toLocaleDateString("en-PK", { day: "numeric", month: "short" });

/**
 * What the viewer can do on a venture page (screen spec: visitor, applied, member, owner,
 * completed). Every action is re-checked in SQL; this only shows the right buttons.
 */
export function VentureActions({
  ventureId,
  title,
  ownerName,
  status,
  visibility,
  viewer,
  roles,
  questions,
  teamFull,
  openSlots,
}: {
  ventureId: string;
  title: string;
  ownerName?: string | null;
  status: VentureStatus;
  visibility: VentureVisibility;
  viewer: VentureDetail["viewer"];
  roles: { id: string; title: string }[];
  questions: { position: number; body: string }[];
  teamFull: boolean;
  openSlots: number;
}) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [error, setError] = useState<ActionError | null>(null);
  const [pendingAction, setPendingAction] = useState<"follow" | "leave" | "accept" | "decline" | "withdraw" | null>(null);
  const [pending, startTransition] = useTransition();
  const open = status === "recruiting" || status === "in_progress";
  const declined = viewer.declinedApplications ?? [];
  const leadName = ownerName || "The owner";

  const roleCooldown = (roleId: string): DeclinedApplication | null =>
    declined.find((d) => d.inCooldown && (d.roleId === roleId || d.roleId === null)) ?? null;
  const generalCooldown = declined.find((d) => d.inCooldown) ?? null;
  const availableRoles = roles.filter((r) => !roleCooldown(r.id));
  const blockedByCooldown = roles.length > 0 ? availableRoles.length === 0 && Boolean(generalCooldown) : Boolean(generalCooldown);
  const latestDecline = declined[0] ?? null;

  const run = (which: "follow" | "leave" | "accept" | "decline" | "withdraw", action: () => Promise<ActionResult>) => {
    setPendingAction(which);
    startTransition(async () => {
      setError(null);
      const result = await action();
      if (result.ok) router.refresh();
      else setError(result);
      setPendingAction(null);
    });
  };

  const follow =
    visibility === "public" && !viewer.isMember ? (
      <Button
        variant={teamFull && !viewer.following ? "primary" : "secondary"}
        loading={pending && pendingAction === "follow"}
        loadingText={viewer.following ? "Unfollowing…" : "Following…"}
        disabled={pending}
        onClick={() => run("follow", () => followVenture(ventureId, !viewer.following))}
        aria-pressed={viewer.following}
      >
        {viewer.following ? (
          <>
            <Check aria-hidden weight="bold" className="size-4" />
            Following
          </>
        ) : (
          "Follow"
        )}
      </Button>
    ) : null;

  let primary: React.ReactNode = null;
  if (viewer.isOwner) {
    primary = (
      <p className="inline-flex items-center gap-2 text-body font-semibold">
        <SealCheck aria-hidden weight="fill" className="size-5 text-verified" />
        You started this venture
      </p>
    );
  } else if (viewer.isMember) {
    primary = (
      <div className="flex flex-wrap items-center gap-3">
        <p className="inline-flex items-center gap-2 text-body font-semibold">
          <Check aria-hidden weight="bold" className="size-5 text-success" />
          You&apos;re on the team
        </p>
        {status !== "completed" ? (
          <Dialog>
            <DialogTrigger asChild>
              <Button variant="ghost" size="sm">
                Leave venture
              </Button>
            </DialogTrigger>
            <DialogContent title={`Leave ${title}?`} description="You'll need to apply or be invited again to rejoin.">
              <DialogFooter>
                <DialogClose asChild>
                  <Button variant="ghost">Stay</Button>
                </DialogClose>
                <Button
                  variant="danger"
                  loading={pending && pendingAction === "leave"}
                  loadingText="Leaving…"
                  disabled={pending}
                  onClick={() => run("leave", () => leaveVenture(ventureId))}
                >
                  Leave
                </Button>
              </DialogFooter>
            </DialogContent>
          </Dialog>
        ) : null}
      </div>
    );
  } else if (viewer.inviteId) {
    primary = (
      <div className="flex flex-wrap items-center gap-3">
        <p className="text-body font-semibold">You&apos;re invited to join.</p>
        <Button
          loading={pending && pendingAction === "accept"}
          loadingText="Accepting…"
          disabled={pending}
          onClick={() => run("accept", () => respondInvite(viewer.inviteId!, true))}
        >
          Accept invite
        </Button>
        <Button
          variant="ghost"
          loading={pending && pendingAction === "decline"}
          loadingText="Declining…"
          disabled={pending}
          onClick={() => run("decline", () => respondInvite(viewer.inviteId!, false))}
        >
          Decline
        </Button>
      </div>
    );
  } else if (viewer.pendingApplicationId) {
    primary = (
      <div className="flex flex-wrap items-center gap-3">
        <p className="inline-flex items-center gap-2 text-body font-semibold">
          <Check aria-hidden weight="bold" className="size-5 text-success" />
          Application pending
        </p>
        <Button
          variant="ghost"
          size="sm"
          loading={pending && pendingAction === "withdraw"}
          loadingText="Withdrawing…"
          disabled={pending}
          onClick={() => run("withdraw", () => withdrawApplication(viewer.pendingApplicationId!))}
        >
          Withdraw
        </Button>
      </div>
    );
  } else if (!open) {
    primary = <p className="text-body text-text-secondary">This venture isn&apos;t taking new members.</p>;
  } else if (visibility === "unlisted") {
    primary = null;
  } else if (visibility === "university" && !viewer.sameUniversity) {
    primary = <p className="text-body text-text-secondary">Only students at its university can join.</p>;
  } else if (teamFull) {
    primary = (
      <p className="text-body text-text-secondary">
        {visibility === "public" ? "Team full · Follow for updates" : "Team full"}
      </p>
    );
  } else if (blockedByCooldown && generalCooldown) {
    primary = (
      <p className="text-body text-text-secondary" data-testid="reapply-cooldown">
        {leadName} declined this on {shortDate(generalCooldown.decidedAt)}. You can reapply on {shortDate(generalCooldown.cooldownUntil)}.
      </p>
    );
  } else {
    primary = (
      <div className="flex flex-wrap items-center gap-3">
        <ApplySheet
          ventureId={ventureId}
          title={title}
          roles={roles}
          questions={questions}
          openSlots={openSlots}
          roleCooldown={roleCooldown}
          generalCooldown={generalCooldown}
          onDone={() => {
            toast({ title: "Application sent. You'll get a notification when they decide.", tone: "success" });
            router.refresh();
          }}
        />
        {latestDecline ? (
          <p className="text-body-sm text-text-secondary" data-testid="decline-history">
            {leadName} declined {latestDecline.roleTitle ? `your ${latestDecline.roleTitle} application` : "this"} on {shortDate(latestDecline.decidedAt)}.
          </p>
        ) : null}
      </div>
    );
  }

  if (!primary && !follow) return null;
  return (
    <div className="flex flex-col gap-3">
      {error ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
      <div className="flex flex-wrap items-center gap-3">
        {primary}
        {follow}
      </div>
    </div>
  );
}

function ApplySheet({
  ventureId,
  title,
  roles,
  questions,
  openSlots,
  roleCooldown,
  generalCooldown,
  onDone,
}: {
  ventureId: string;
  title: string;
  roles: { id: string; title: string }[];
  questions: { position: number; body: string }[];
  openSlots: number;
  roleCooldown: (roleId: string) => DeclinedApplication | null;
  generalCooldown: DeclinedApplication | null;
  onDone: () => void;
}) {
  const firstAvailableRoleId = roles.find((r) => !roleCooldown(r.id))?.id ?? "";
  const [open, setOpen] = useState(false);
  const [roleId, setRoleId] = useState<string>(firstAvailableRoleId);
  const [error, setError] = useState<ActionError | null>(null);
  const [pending, startTransition] = useTransition();
  const fields = error?.fields ?? {};

  function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    const form = new FormData(event.currentTarget);
    setError(null);
    startTransition(async () => {
      const result = await applyToVenture({
        ventureId,
        roleId: roleId || null,
        message: String(form.get("message") ?? ""),
        answers: questions.map((q) => String(form.get(`answer-${q.position}`) ?? "")),
      });
      if (result.ok) {
        setOpen(false);
        onDone();
      } else {
        setError(result);
      }
    });
  }

  return (
    <Dialog open={open} onOpenChange={setOpen}>
      <DialogTrigger asChild>
        <Button>{openSlots ? "Apply to a role" : "Apply to join"}</Button>
      </DialogTrigger>
      <SheetContent title={`Apply to ${title}`} description="The owner sees your message, your answers and your profile card.">
        <form method="post" onSubmit={onSubmit} noValidate className="flex flex-col gap-5">
          {error && !Object.keys(fields).length ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
          {roles.length ? (
            <fieldset className="flex flex-col gap-2">
              <legend className="mb-1 text-label text-text-secondary uppercase">Role</legend>
              {roles.map((r) => {
                const cool = roleCooldown(r.id);
                return (
                  <label key={r.id} className={`flex items-center gap-3 text-body ${cool ? "text-text-secondary" : ""}`}>
                    <input
                      type="radio"
                      name="role"
                      value={r.id}
                      checked={roleId === r.id}
                      disabled={Boolean(cool)}
                      onChange={() => setRoleId(r.id)}
                      className="size-4"
                    />
                    <span>
                      {r.title}
                      {cool ? <span className="ml-2 text-caption text-text-secondary">(declined · reapply {shortDate(cool.cooldownUntil)})</span> : null}
                    </span>
                  </label>
                );
              })}
              <label className={`flex items-center gap-3 text-body ${generalCooldown ? "text-text-secondary" : ""}`}>
                <input
                  type="radio"
                  name="role"
                  value=""
                  checked={roleId === ""}
                  disabled={Boolean(generalCooldown)}
                  onChange={() => setRoleId("")}
                  className="size-4"
                />
                <span>
                  Any role
                  {generalCooldown ? (
                    <span className="ml-2 text-caption text-text-secondary">(reapply {shortDate(generalCooldown.cooldownUntil)})</span>
                  ) : null}
                </span>
              </label>
            </fieldset>
          ) : null}
          {questions.map((q) => (
            <Field key={q.position} id={`answer-${q.position}`} label={q.body} error={fields.answers}>
              <Textarea id={`answer-${q.position}`} name={`answer-${q.position}`} rows={3} maxLength={500} required />
            </Field>
          ))}
          <Field id="message" label="Why you'd like to join" error={fields.message}>
            <Textarea
              id="message"
              name="message"
              rows={4}
              maxLength={1000}
              required
              aria-invalid={fields.message ? true : undefined}
              aria-describedby={fields.message ? "message-error" : undefined}
            />
          </Field>
          <Button type="submit" loading={pending} loadingText="Sending…" className="self-start">
            Send application
          </Button>
        </form>
      </SheetContent>
    </Dialog>
  );
}
