import type { Metadata, Route } from "next";
import { redirect } from "next/navigation";
import { VerifyPdfUpload } from "@/components/cv/verify-pdf-upload";
import { VerifyColumn } from "@/components/marketing/verify-column";
import { Button, Field, Input } from "@/components/ui";
import { normaliseCode } from "@/lib/cv/signing/sign.ts";

export const metadata: Metadata = {
  title: "Check a verified CV",
  description: "Enter the code printed on a Skilient CV to see whether it is genuine and current.",
  alternates: { canonical: "/verify" },
};

/** /verify: type the code printed on a CV (works without JavaScript). */
export default async function VerifyIndexPage({ searchParams }: PageProps<"/verify">) {
  const raw = (await searchParams).code;
  const typed = typeof raw === "string" ? raw : "";
  const code = typed ? normaliseCode(typed) : null;
  if (code) redirect(`/verify/${code}` as Route);
  return (
    <VerifyColumn>
      <div className="neu-card p-6 sm:p-8">
        <h1 className="neu-h2">Check a verified CV</h1>
        <p className="mt-2 text-body text-text-secondary">
          Every Skilient CV or Record entry carries a 10-character code. Enter it to see whether it is genuine and current, or drop a Skilient PDF below.
        </p>
        <form method="get" action="/verify" className="mt-6 flex flex-col gap-4">
          <Field id="code" label="CV or Record code" error={typed && !code ? "Codes have 10 letters and numbers, like ABCDE-12345." : undefined}>
            <Input id="code" name="code" defaultValue={typed} autoComplete="off" placeholder="ABCDE-12345" className="font-mono" required />
          </Field>
          <Button type="submit">Check</Button>
        </form>
      </div>
      <VerifyPdfUpload />
    </VerifyColumn>
  );
}
