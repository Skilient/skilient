import type { Metadata, Route } from "next";
import Link from "next/link";
import { ActionButton } from "@/components/app/action-button";
import { DataTable, PageTitle, Section } from "@/components/uni/page-parts";
import { RpcForm, type FormAction } from "@/components/uni/rpc-form";
import { Badge } from "@/components/ui";
import { deleteDepartment, deleteProgramme, saveDepartment, saveProgramme } from "@/lib/actions/uni";
import { getMyUni, getStructure } from "@/lib/data/uni";

export const metadata: Metadata = { title: "People" };

/** /uni/people (PRD 5.23 "People and structure"): departments and programmes. Coordinators see their department. */
export default async function PeoplePage() {
  const uni = await getMyUni();
  const isAdmin = uni?.role === "owner" || uni?.role === "admin";
  const structure = await getStructure();
  const deptOptions = structure.departments.map((d) => ({ value: d.id, label: d.name }));
  return (
    <main className="flex flex-col gap-8">
      <PageTitle title="People and structure">
        Departments decide what students pick in their profile and who each coordinator looks after. <Link className="underline underline-offset-4" href={"/uni/people/awards" as Route}>Awards</Link>
      </PageTitle>

      <Section title="Departments" id="dept-h">
        {structure.unassigned > 0 ? <p className="text-body-sm text-text-secondary">{structure.unassigned} students haven&apos;t picked one of your departments yet; they see a prompt on Home.</p> : null}
        <DataTable
          testId="departments"
          head={["Department", "Students", "Programmes", ""]}
          empty="No departments yet. Students pick from Skilient's general list until you add yours."
          rows={structure.departments.map((d) => [
            <span key="n" className="font-semibold">{d.name}</span>,
            d.students,
            <span key="p" className="flex flex-wrap gap-1">
              {d.programmes.map((p) => (
                <span key={p.id} className="inline-flex items-center gap-1">
                  <Badge>{p.name}</Badge>
                  {isAdmin ? <ActionButton size="sm" variant="ghost" action={deleteProgramme.bind(null, p.id)}>Remove {p.name}</ActionButton> : null}
                </span>
              ))}
            </span>,
            isAdmin ? <ActionButton key="d" size="sm" variant="ghost" action={deleteDepartment.bind(null, d.id)}>Delete</ActionButton> : null,
          ])}
        />
        {isAdmin ? (
          <div className="grid gap-6 md:grid-cols-2">
            <RpcForm testId="add-department" action={saveDepartment as FormAction} after="reset" submitLabel="Add department" fields={[{ name: "name", label: "Department name", type: "text", required: true }]} />
            {deptOptions.length > 0 ? (
              <RpcForm action={saveProgramme as FormAction} after="reset" submitLabel="Add programme" fields={[
                { name: "departmentId", label: "Department", type: "select", options: deptOptions },
                { name: "name", label: "Programme name", type: "text", required: true, placeholder: "BS Computer Science" },
              ]} />
            ) : null}
          </div>
        ) : null}
      </Section>

    </main>
  );
}
