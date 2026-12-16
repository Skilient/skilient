"use client";

import { useRouter } from "next/navigation";
import { useState, useTransition } from "react";
import { Badge, Button, FieldError, Input, useOptionalToast } from "@/components/ui";
import { confirmHostPayoutAccount, saveHostPayoutAccount } from "@/lib/actions/ticket-payments";
import type { HostPayoutAccountView } from "@/lib/data/ticket-payments";

const METHODS = [
  { value: "jazzcash", label: "JazzCash" },
  { value: "easypaisa", label: "Easypaisa" },
  { value: "bank", label: "Bank account (IBAN)" },
  { value: "raast", label: "Raast" },
] as const;

export function PayoutAccountForm({
  hostType,
  hostId,
  account,
  viewerId,
}: {
  hostType: "user" | "society" | "org";
  hostId: string;
  account: HostPayoutAccountView | null;
  viewerId: string;
}) {
  const router = useRouter();
  const toast = useOptionalToast();
  const [method, setMethod] = useState<"bank" | "jazzcash" | "easypaisa" | "raast">(account?.method ?? "jazzcash");
  const [bankName, setBankName] = useState(account?.bank_name ?? "");
  const [accountTitle, setAccountTitle] = useState(account?.account_title ?? "");
  const [accountLast4, setAccountLast4] = useState(account?.account_last4 ?? "");
  const [providerRef, setProviderRef] = useState(account?.provider_ref ?? "");
  const [error, setError] = useState<string | null>(null);
  const [pending, startTransition] = useTransition();

  const canSecondOfficerConfirm =
    hostType === "society" && account?.status === "proposed" && account.proposed_by && account.proposed_by !== viewerId;

  return (
    <section className="neu-card flex flex-col gap-4 p-5" aria-labelledby="payout-account-h" data-testid="payout-account-form">
      <div className="flex flex-wrap items-center justify-between gap-2">
        <div>
          <h3 id="payout-account-h" className="text-h4">
            Payout account
          </h3>
          <p className="text-body-sm text-text-secondary">
            Skilient stores only the last 4 digits and your payment provider reference — never your raw CNIC or full account number.
          </p>
        </div>
        {account ? (
          <Badge tone={account.status === "verified" ? "success" : account.status === "paused" ? "error" : "info"}>
            {account.status === "verified"
              ? "Verified"
              : account.status === "proposed"
                ? "Waiting for second officer"
                : account.status === "paused"
                  ? "Paused"
                  : account.status}
          </Badge>
        ) : null}
      </div>

      {canSecondOfficerConfirm && account ? (
        <div className="neu-well flex flex-wrap items-center justify-between gap-3 p-3">
          <p className="text-body-sm">
            Proposed: <strong>{account.account_title}</strong> ({account.method.toUpperCase()} •••• {account.account_last4}). A second officer must confirm before payouts activate.
          </p>
          <div className="flex gap-2">
            <Button
              type="button"
              size="sm"
              loading={pending}
              onClick={() =>
                startTransition(async () => {
                  const res = await confirmHostPayoutAccount({ accountId: account.id, accept: true });
                  if (res.ok) {
                    toast({ title: "Payout account confirmed.", tone: "success" });
                    router.refresh();
                  } else {
                    setError(res.message);
                  }
                })
              }
            >
              Confirm
            </Button>
            <Button
              type="button"
              variant="secondary"
              size="sm"
              loading={pending}
              onClick={() =>
                startTransition(async () => {
                  const res = await confirmHostPayoutAccount({ accountId: account.id, accept: false });
                  if (res.ok) {
                    toast({ title: "Proposal rejected.", tone: "info" });
                    router.refresh();
                  } else {
                    setError(res.message);
                  }
                })
              }
            >
              Reject
            </Button>
          </div>
        </div>
      ) : null}

      <form
        method="post"
        className="grid gap-3 sm:grid-cols-2"
        onSubmit={(e) => {
          e.preventDefault();
          setError(null);
          startTransition(async () => {
            const res = await saveHostPayoutAccount({
              hostType,
              hostId,
              method,
              bankName: method === "bank" ? bankName : "",
              accountTitle,
              accountLast4,
              providerRef,
            });
            if (res.ok) {
              toast({
                title: res.data.status === "proposed" ? "Proposed payout account. Ask a second officer to confirm." : "Payout account saved.",
                tone: "success",
              });
              router.refresh();
            } else {
              setError(res.message);
            }
          });
        }}
      >
        <label className="flex flex-col gap-1 text-body-sm font-medium">
          Payout method
          <select
            value={method}
            onChange={(e) => setMethod(e.target.value as "bank" | "jazzcash" | "easypaisa" | "raast")}
            className="h-[44px] rounded-md border border-border-default bg-bg-surface px-3 text-body"
          >
            {METHODS.map((m) => (
              <option key={m.value} value={m.value}>
                {m.label}
              </option>
            ))}
          </select>
        </label>

        {method === "bank" ? (
          <label className="flex flex-col gap-1 text-body-sm font-medium">
            Bank name
            <Input value={bankName} onChange={(e) => setBankName(e.target.value)} placeholder="e.g. Meezan Bank" required />
          </label>
        ) : (
          <div />
        )}

        <label className="flex flex-col gap-1 text-body-sm font-medium">
          Account holder name (as on CNIC / business account)
          <Input value={accountTitle} onChange={(e) => setAccountTitle(e.target.value)} placeholder="Full legal name" required />
        </label>

        <label className="flex flex-col gap-1 text-body-sm font-medium">
          Last 4 digits of IBAN or wallet
          <Input value={accountLast4} onChange={(e) => setAccountLast4(e.target.value.replace(/\D/g, "").slice(0, 4))} placeholder="1234" maxLength={4} required />
        </label>

        <label className="flex flex-col gap-1 text-body-sm font-medium sm:col-span-2">
          Provider verification reference
          <Input value={providerRef} onChange={(e) => setProviderRef(e.target.value)} placeholder="e.g. sim_acct_001" required />
        </label>

        {error ? (
          <div className="sm:col-span-2">
            <FieldError>{error}</FieldError>
          </div>
        ) : null}

        <div className="sm:col-span-2">
          <Button type="submit" loading={pending}>
            {hostType === "society" ? "Propose payout account" : "Save payout account"}
          </Button>
        </div>
      </form>
    </section>
  );
}
