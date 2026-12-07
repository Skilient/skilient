// @vitest-environment jsdom
import { cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";

const {
  applyToVentureMock,
  decideApplicationMock,
  withdrawApplicationMock,
  sendApplicationMessageMock,
  followVentureMock,
  postVentureUpdateMock,
  addVentureDeliverableMock,
  linkVentureRepoMock,
  confirmContributionMock,
  routerRefreshMock,
  pathnameRef,
} = vi.hoisted(() => ({
  applyToVentureMock: vi.fn(),
  decideApplicationMock: vi.fn(),
  withdrawApplicationMock: vi.fn(),
  sendApplicationMessageMock: vi.fn(),
  followVentureMock: vi.fn(),
  postVentureUpdateMock: vi.fn(),
  addVentureDeliverableMock: vi.fn(),
  linkVentureRepoMock: vi.fn(),
  confirmContributionMock: vi.fn(),
  routerRefreshMock: vi.fn(),
  pathnameRef: { value: "/ventures/v-1" },
}));

vi.mock("next/navigation", () => ({
  useRouter: () => ({ refresh: routerRefreshMock, push: vi.fn() }),
  usePathname: () => pathnameRef.value,
}));

vi.mock("next/link", () => ({
  default: ({ href, children, ...props }: { href: string; children: React.ReactNode }) => (
    <a href={href} {...props}>
      {children}
    </a>
  ),
}));

vi.mock("@/lib/actions/ventures", () => ({
  applyToVenture: applyToVentureMock,
  decideApplication: decideApplicationMock,
  withdrawApplication: withdrawApplicationMock,
  sendApplicationMessage: sendApplicationMessageMock,
  followVenture: followVentureMock,
  leaveVenture: vi.fn(async () => ({ ok: true, data: null })),
  respondInvite: vi.fn(async () => ({ ok: true, data: null })),
  postVentureUpdate: postVentureUpdateMock,
  addVentureDeliverable: addVentureDeliverableMock,
  linkVentureRepo: linkVentureRepoMock,
  updateVenture: vi.fn(async () => ({ ok: true, data: null })),
  saveVentureRole: vi.fn(async () => ({ ok: true, data: null })),
  deleteVentureRole: vi.fn(async () => ({ ok: true, data: null })),
  setVentureQuestions: vi.fn(async () => ({ ok: true, data: null })),
  inviteToVenture: vi.fn(async () => ({ ok: true, data: null })),
  createVenture: vi.fn(async () => ({ ok: true, data: { id: "v-new" } })),
  confirmContribution: confirmContributionMock,
}));

vi.mock("@/lib/actions/teach", () => ({
  startVentureFromIdea: vi.fn(async () => ({ ok: false, code: "not_now", message: "The faculty portal isn't open yet." })),
}));

vi.mock("@/lib/images/downscale", () => ({
  prepareImages: vi.fn(async () => []),
}));

import { ApplicationCard } from "@/components/ventures/application-card";
import { ConfirmAction } from "@/components/ventures/confirm-action";
import { DeliverableForm } from "@/components/ventures/deliverable-form";
import { RepoForm } from "@/components/ventures/manage-forms";
import { formatRoleAvailability } from "@/components/ventures/role-availability";
import { UpdateComposer } from "@/components/ventures/update-composer";
import { VentureActions } from "@/components/ventures/venture-actions";
import { VentureCard } from "@/components/ventures/venture-card";
import { VentureForm } from "@/components/ventures/venture-form";
import { VentureTabs } from "@/components/ventures/venture-tabs";
import { Toaster, UnsavedChangesProvider } from "@/components/ui";
import type { ApplicationItem, VentureDetail, VentureRow } from "@/lib/data/ventures";

const baseViewer: VentureDetail["viewer"] = {
  userId: "u-viewer",
  isOwner: false,
  isMember: false,
  byLinkOnly: false,
  following: false,
  pendingApplicationId: null,
  inviteId: null,
  sameUniversity: true,
  declinedApplications: [],
};

beforeEach(() => {
  vi.clearAllMocks();
  pathnameRef.value = "/ventures/v-1";
});

afterEach(() => {
  cleanup();
});

describe("UX-069: role availability phrasing", () => {
  it("avoids ambiguous '1 of 1 place open' and states open vs filled clearly", () => {
    expect(formatRoleAvailability(1, 0, true)).toBe("1 place open");
    expect(formatRoleAvailability(2, 0, true)).toBe("2 places open");
    expect(formatRoleAvailability(2, 1, true)).toBe("1 place open · 1 of 2 filled");
    expect(formatRoleAvailability(3, 1, true)).toBe("2 places open · 1 of 3 filled");
    expect(formatRoleAvailability(1, 1, true)).toBe("Filled");
    expect(formatRoleAvailability(1, 0, false)).toBe("Closed");
  });
});

describe("UX-070: full venture hides Apply and offers Follow", () => {
  it("replaces Apply to join with 'Team full · Follow for updates' and Follow CTA", () => {
    render(
      <Toaster>
        <VentureActions
          ventureId="v-1"
          title="Campus Bot"
          ownerName="Ali"
          status="recruiting"
          visibility="public"
          viewer={baseViewer}
          roles={[]}
          questions={[]}
          teamFull={true}
          openSlots={0}
        />
      </Toaster>,
    );

    expect(screen.queryByRole("button", { name: /Apply/i })).toBeNull();
    expect(screen.getByText("Team full · Follow for updates")).toBeInTheDocument();
    expect(screen.getByRole("button", { name: "Follow" })).toBeInTheDocument();
  });
});

describe("UX-071: ApplicationCard confirms Accept and Decline with optional decline note", () => {
  const sampleItem: ApplicationItem = {
    id: "app-1",
    status: "pending",
    message: "I can build the API",
    answers: [],
    createdAt: "2026-11-24T08:00:00Z",
    venture: { id: "v-1", title: "Campus Bot" },
    role: "Backend developer",
    person: { username: "amna", name: "Amna" },
    messages: [],
  };

  it("opens Decline confirmation dialog with optional note and passes it to decideApplication with toast", async () => {
    decideApplicationMock.mockResolvedValueOnce({ ok: true, data: null });
    render(
      <Toaster>
        <ApplicationCard item={sampleItem} side="received" />
      </Toaster>,
    );

    fireEvent.click(screen.getByRole("button", { name: "Decline" }));
    expect(decideApplicationMock).not.toHaveBeenCalled();

    const noteField = screen.getByLabelText("Note (optional)");
    fireEvent.change(noteField, { target: { value: "We filled backend for now, thanks!" } });
    fireEvent.click(screen.getByTestId("confirm-dialog-confirm"));

    await waitFor(() => {
      expect(decideApplicationMock).toHaveBeenCalledWith("app-1", false, "We filled backend for now, thanks!");
    });
    expect(await screen.findByText("Declined Amna")).toBeInTheDocument();
  });
});

describe("UX-098: VentureTabs puts secondary tabs in a More menu on phone", () => {
  it("renders primary tabs inline and opens secondary tabs inside the compact More menu", () => {
    pathnameRef.value = "/ventures/v-1/updates";
    render(<VentureTabs id="v-1" isOwner={true} isMember={true} />);

    const moreButton = screen.getByRole("button", { name: /More sections \(Updates selected\)/i });
    expect(moreButton).toHaveAttribute("aria-expanded", "false");
    expect(moreButton).toHaveTextContent("Updates");

    fireEvent.click(moreButton);
    expect(moreButton).toHaveAttribute("aria-expanded", "true");
    const menu = screen.getByRole("menu", { name: "More venture sections" });
    expect(menu).toBeInTheDocument();
    expect(screen.getByRole("menuitem", { name: "Reviews" })).toBeInTheDocument();
    expect(screen.getByRole("menuitem", { name: "Chat" })).toBeInTheDocument();
    expect(screen.getByRole("menuitem", { name: "Manage" })).toBeInTheDocument();

    fireEvent.keyDown(document, { key: "Escape" });
    expect(screen.queryByRole("menu")).toBeNull();
  });
});

describe("UX-099 & UX-144: reapply cooldown notice and confirmation toast after applying", () => {
  it("blocks immediate reapplication during cooldown and names the lead and decline date", () => {
    render(
      <Toaster>
        <VentureActions
          ventureId="v-1"
          title="Campus Bot"
          ownerName="Ali"
          status="recruiting"
          visibility="public"
          viewer={{
            ...baseViewer,
            declinedApplications: [
              {
                roleId: "role-1",
                roleTitle: "Backend",
                decidedAt: "2026-11-24T10:00:00Z",
                cooldownUntil: "2026-12-01T10:00:00Z",
                inCooldown: true,
              },
            ],
          }}
          roles={[{ id: "role-1", title: "Backend" }]}
          questions={[]}
          teamFull={false}
          openSlots={1}
        />
      </Toaster>,
    );

    expect(screen.queryByRole("button", { name: /Apply/i })).toBeNull();
    const notice = screen.getByTestId("reapply-cooldown");
    expect(notice.textContent).toMatch(/Ali declined this on 24 Nov/i);
    expect(notice.textContent).toMatch(/reapply on 1 Dec/i);
  });

  it("shows confirmation toast after sending an application (UX-144)", async () => {
    applyToVentureMock.mockResolvedValueOnce({ ok: true, data: null });
    render(
      <Toaster>
        <VentureActions
          ventureId="v-1"
          title="Campus Bot"
          ownerName="Ali"
          status="recruiting"
          visibility="public"
          viewer={baseViewer}
          roles={[{ id: "role-1", title: "Backend" }]}
          questions={[]}
          teamFull={false}
          openSlots={1}
        />
      </Toaster>,
    );

    fireEvent.click(screen.getByRole("button", { name: "Apply to a role" }));
    fireEvent.change(screen.getByLabelText("Why you'd like to join"), { target: { value: "Love building systems." } });
    fireEvent.click(screen.getByRole("button", { name: "Send application" }));

    expect(await screen.findByText("Application sent. You'll get a notification when they decide.")).toBeInTheDocument();
  });
});

describe("UX-146: Posted / Saved toasts on updates, deliverables, and linking a repository", () => {
  it("shows 'Posted.' toast when posting a venture update", async () => {
    postVentureUpdateMock.mockResolvedValueOnce({ ok: true, data: null });
    render(
      <Toaster>
        <UpdateComposer ventureId="v-1" />
      </Toaster>,
    );

    fireEvent.change(screen.getByLabelText("Post an update"), { target: { value: "Shipped v1!" } });
    fireEvent.click(screen.getByRole("button", { name: "Post update" }));

    expect(await screen.findByText("Posted.")).toBeInTheDocument();
  });

  it("shows 'Saved.' toast when adding a deliverable", async () => {
    addVentureDeliverableMock.mockResolvedValueOnce({ ok: true, data: null });
    render(
      <Toaster>
        <DeliverableForm ventureId="v-1" />
      </Toaster>,
    );

    fireEvent.change(screen.getByLabelText("Name"), { target: { value: "Live demo" } });
    fireEvent.change(screen.getByLabelText("Link"), { target: { value: "https://example.com/demo" } });
    fireEvent.click(screen.getByRole("button", { name: "Add deliverable" }));

    expect(await screen.findByText("Saved.")).toBeInTheDocument();
  });

  it("shows 'Saved.' toast when linking a repository", async () => {
    linkVentureRepoMock.mockResolvedValueOnce({ ok: true, data: null });
    render(
      <Toaster>
        <UnsavedChangesProvider>
          <RepoForm ventureId="v-1" repos={[{ id: 42, fullName: "ali/campus-bot" }]} current={null} />
        </UnsavedChangesProvider>
      </Toaster>,
    );

    fireEvent.change(screen.getByLabelText("Repository"), { target: { value: "42" } });
    fireEvent.click(screen.getByRole("button", { name: "Save" }));

    await waitFor(() => {
      expect(linkVentureRepoMock).toHaveBeenCalledWith("v-1", 42);
    });
    expect(await screen.findByTestId("toast-card")).toHaveTextContent("Saved.");
  });
});

describe("UX-147: irreversible contribution confirmation dialog", () => {
  it("prompts with irreversible warning before running confirmation action", async () => {
    const action = vi.fn(async () => ({ ok: true as const, data: null }));
    render(
      <Toaster>
        <ConfirmAction
          action={action}
          label="Confirm"
          variant="secondary"
          ariaLabel="Confirm Ali's entry"
          confirm={{
            title: "Confirm Ali's contribution?",
            description: "You confirm Ali did this. This can't be undone.",
          }}
          confirmLabel="Confirm entry"
          toastMessage="Confirmed."
        />
      </Toaster>,
    );

    fireEvent.click(screen.getByRole("button", { name: "Confirm Ali's entry" }));
    expect(action).not.toHaveBeenCalled();
    expect(screen.getByText("You confirm Ali did this. This can't be undone.")).toBeInTheDocument();

    fireEvent.click(screen.getByRole("button", { name: "Confirm entry" }));
    await waitFor(() => {
      expect(action).toHaveBeenCalledTimes(1);
    });
    expect(await screen.findByText("Confirmed.")).toBeInTheDocument();
  });
});

describe("UX-148: VentureForm title live character counter near the 80-char limit", () => {
  it("stays hidden below 60 characters and appears at 60/80 through 80/80", () => {
    render(<VentureForm skills={[]} defaultType="project" />);
    const input = screen.getByLabelText("Title");

    fireEvent.change(input, { target: { value: "Short title" } });
    expect(screen.queryByTestId("title-counter")).toBeNull();

    fireEvent.change(input, { target: { value: "A".repeat(60) } });
    expect(screen.getByTestId("title-counter")).toHaveTextContent("60/80 characters");

    fireEvent.change(input, { target: { value: "A".repeat(80) } });
    expect(screen.getByTestId("title-counter")).toHaveTextContent("80/80 characters (limit reached)");
  });
});

describe("UX-149: VentureCard renders skills as non-interactive tags", () => {
  it("renders skill names as static tags rather than button controls", () => {
    const venture: VentureRow = {
      id: "v-1",
      type: "project",
      title: "AI Campus Navigator",
      summary: "Indoor navigation for students.",
      status: "recruiting",
      visibility: "public",
      stage: null,
      skills: [
        { id: "react", name: "React" },
        { id: "typescript", name: "TypeScript" },
      ],
      universityName: "NUST",
      owner: { username: "ali", name: "Ali" },
      members: 1,
      teamSize: 4,
      openSlots: 2,
      createdAt: "2026-11-24T00:00:00Z",
    };

    render(<VentureCard venture={venture} />);
    const reactTag = screen.getByText("React");
    expect(reactTag.tagName).toBe("SPAN");
    expect(reactTag).toHaveAttribute("data-skill-tag");
    expect(reactTag.closest("button")).toBeNull();
    expect(reactTag.closest("a")).toBeNull();
  });
});
