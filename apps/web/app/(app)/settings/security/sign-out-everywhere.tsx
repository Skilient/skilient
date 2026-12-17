"use client";

import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { FormAlert } from "@/components/auth/form-alert";
import { Button, Dialog, DialogClose, DialogContent, DialogFooter, DialogTrigger } from "@/components/ui";
import { signOutEverywhere, signOutOtherDevices } from "@/lib/actions/auth";
import type { ActionError } from "@/lib/actions/result";
import { clearClientState, hardNavigate, postAuthMessage } from "@/lib/auth/channel";

export function SignOutOtherDevices({ otherCount }: { otherCount: number }) {
  const router = useRouter();
  const [open, setOpen] = useState(false);
  const [error, setError] = useState<ActionError | null>(null);
  const [notice, setNotice] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  return (
    <div className="flex flex-col gap-3">
      {notice ? <FormAlert tone="success">{notice}</FormAlert> : null}
      <Dialog open={open} onOpenChange={setOpen}>
        <DialogTrigger asChild>
          <Button variant="secondary" disabled={otherCount === 0}>
            Sign out other devices
          </Button>
        </DialogTrigger>
        <DialogContent
          title="Sign out other devices?"
          description="Every other signed-in browser or phone will be signed out. This device stays signed in."
        >
          {error ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
          <DialogFooter>
            <DialogClose asChild>
              <Button variant="ghost">Cancel</Button>
            </DialogClose>
            <Button
              variant="danger"
              loading={pending}
              onClick={() =>
                startTransition(async () => {
                  setError(null);
                  setNotice(null);
                  const result = await signOutOtherDevices();
                  if (!result.ok) {
                    setError(result);
                    return;
                  }
                  setOpen(false);
                  setNotice("Signed out of all other devices. This device stayed signed in.");
                  router.refresh();
                })
              }
            >
              Sign out other devices
            </Button>
          </DialogFooter>
        </DialogContent>
      </Dialog>
    </div>
  );
}

export function SignOutEverywhere() {
  const [error, setError] = useState<ActionError | null>(null);
  const [pending, startTransition] = useTransition();
  return (
    <Dialog>
      <DialogTrigger asChild>
        <Button variant="danger">Sign out of all devices</Button>
      </DialogTrigger>
      <DialogContent title="Sign out everywhere?" description="Every device, including this one, will need to sign in again.">
        {error ? <FormAlert requestId={error.requestId}>{error.message}</FormAlert> : null}
        <DialogFooter>
          <DialogClose asChild>
            <Button variant="ghost">Cancel</Button>
          </DialogClose>
          <Button
            variant="danger"
            loading={pending}
            onClick={() =>
              startTransition(async () => {
                const result = await signOutEverywhere();
                if (!result.ok) {
                  setError(result);
                  return;
                }
                postAuthMessage("signed-out");
                clearClientState();
                hardNavigate("/");
              })
            }
          >
            Sign out everywhere
          </Button>
        </DialogFooter>
      </DialogContent>
    </Dialog>
  );
}
