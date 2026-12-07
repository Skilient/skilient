// @vitest-environment jsdom
import { act, cleanup, fireEvent, render, screen, waitFor } from "@testing-library/react";
import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { Button } from "@/components/ui/button";
import { ConfirmDialog } from "@/components/ui/confirm-dialog";
import { RecordEntry } from "@/components/ui/record-entry";

const refresh = vi.fn();
const refreshCv = vi.fn();
const reissueCv = vi.fn();
const revokeCvVersion = vi.fn();
const setRecordDisplay = vi.fn();

vi.mock("next/navigation", () => ({
  useRouter: () => ({ push: vi.fn(), refresh }),
}));

vi.mock("@/lib/actions/cv", () => ({
  refreshCv: (...args: unknown[]) => refreshCv(...args),
  reissueCv: (...args: unknown[]) => reissueCv(...args),
  revokeCvVersion: (...args: unknown[]) => revokeCvVersion(...args),
}));

vi.mock("@/lib/actions/record", () => ({
  setRecordDisplay: (...args: unknown[]) => setRecordDisplay(...args),
  reportRecordMistake: vi.fn(),
}));

vi.mock("@/lib/actions/github", () => ({
  setRepoExcluded: vi.fn(),
}));

import { CvRefresh } from "@/components/cv/cv-refresh";
import { CvVersions } from "@/components/cv/cv-versions";
import { RepoList } from "@/components/github/repo-list";
import { SyncStatus } from "@/components/github/sync-status";
import { EntryActions } from "@/components/record/entry-actions";

describe("Pending states and truthful background job ETAs (UX-102)", () => {
  afterEach(() => {
    cleanup();
  });

  beforeEach(() => {
    refresh.mockReset();
    refreshCv.mockReset();
    reissueCv.mockReset();
    revokeCvVersion.mockReset();
    setRecordDisplay.mockReset();
  });

  it("Button swaps to loadingText and disables while loading, and ConfirmDialog shows loadingLabel", () => {
    const { rerender } = render(
      <Button loading={false} loadingText="Saving…">
        Save changes
      </Button>,
    );
    expect(screen.getByRole("button", { name: "Save changes" })).toBeEnabled();

    rerender(
      <Button loading loadingText="Saving…">
        Save changes
      </Button>,
    );
    const btn = screen.getByRole("button", { name: "Saving…" });
    expect(btn).toBeDisabled();
    expect(btn).toHaveAttribute("aria-busy", "true");

    render(
      <ConfirmDialog
        open
        onOpenChange={() => {}}
        title="Revoke link?"
        confirmLabel="Revoke"
        loadingLabel="Revoking…"
        loading
        onConfirm={() => {}}
      />,
    );
    expect(screen.getByRole("button", { name: "Revoking…" })).toBeDisabled();
    expect(screen.getByRole("button", { name: "Cancel" })).toBeDisabled();
  });

  it("RecordEntry shows truthful signing ETA when status is signing", () => {
    render(
      <ul>
        <RecordEntry issuer="ACM Society" title="Attended: Hackathon" date="6 Dec 2026" status="signing" />
      </ul>,
    );
    expect(screen.getByRole("status")).toHaveTextContent("Signing — usually within a minute");
  });

  it("GitHub SyncStatus and RepoList show truthful 1–2 minute ETAs while syncing/checking", () => {
    render(
      <>
        <SyncStatus
          sync={{
            status: "running",
            stage: null,
            reposTotal: 4,
            reposDone: 1,
            commitsAnalysed: 20,
            skillsFound: 3,
            createdAt: "2026-12-06T10:00:00.000Z",
            finishedAt: null,
          }}
        />
        <RepoList
          repos={[
            {
              repoId: 1,
              fullName: "student/campus-app",
              private: false,
              kind: null,
              excluded: false,
            },
          ]}
        />
      </>,
    );
    expect(screen.getByText(/Usually takes 1–2 minutes/)).toBeInTheDocument();
    expect(screen.getByText(/Repository checks usually take 1–2 minutes/)).toBeInTheDocument();
  });

  it("CvRefresh and CvVersions show immediate pending state and truthful ETA", async () => {
    let resolveRefresh!: (value: unknown) => void;
    refreshCv.mockReturnValue(
      new Promise((resolve) => {
        resolveRefresh = resolve;
      }),
    );

    render(<CvRefresh canRefresh nextRefreshLabel="1 January" />);
    expect(screen.getByRole("status")).toHaveTextContent("Usually ready within a minute.");

    fireEvent.click(screen.getByRole("button", { name: "Refresh now" }));
    await waitFor(() => {
      const btn = screen.getByRole("button", { name: "Refreshing…" });
      expect(btn).toBeDisabled();
      expect(btn).toHaveAttribute("aria-busy", "true");
    });
    expect(screen.getByRole("status")).toHaveTextContent("Signing your CV — usually ready within a minute.");

    await act(async () => {
      resolveRefresh({ ok: true, data: { code: null } });
    });
    await waitFor(() => {
      expect(screen.getByRole("status")).toHaveTextContent("Your CV is already up to date.");
    });

    cleanup();

    let resolveReissue!: (value: unknown) => void;
    reissueCv.mockReturnValue(
      new Promise((resolve) => {
        resolveReissue = resolve;
      }),
    );

    render(
      <CvVersions
        versions={[
          {
            id: "v-1",
            code: "ABCD1234EFGH",
            version: 1,
            issuedAt: "2026-12-01T10:00:00.000Z",
            issuedLabel: "1 Dec",
            revokedLabel: "2 Dec",
            revokedReason: "owner",
            superseded: false,
            source: "manual",
          },
        ]}
      />,
    );
    fireEvent.click(screen.getByRole("button", { name: "Issue under a new code" }));
    await waitFor(() => {
      expect(screen.getByRole("button", { name: "Issuing…" })).toBeDisabled();
    });
    expect(screen.getByText("Signing your CV — usually ready within a minute.")).toBeInTheDocument();

    await act(async () => {
      resolveReissue({ ok: true, data: {} });
    });

    // Revoking an older version does not flip the reissue button/status to Issuing/Signing
    cleanup();
    let resolveRevoke!: (value: unknown) => void;
    revokeCvVersion.mockReturnValue(
      new Promise((resolve) => {
        resolveRevoke = resolve;
      }),
    );
    render(
      <CvVersions
        versions={[
          {
            id: "v-2",
            code: "ABCD1234EFGH",
            version: 2,
            issuedAt: "2026-12-02T10:00:00.000Z",
            issuedLabel: "2 Dec",
            revokedLabel: "3 Dec",
            revokedReason: "owner",
            superseded: false,
            source: "manual",
          },
          {
            id: "v-1",
            code: "WXYZ5678IJKL",
            version: 1,
            issuedAt: "2026-12-01T10:00:00.000Z",
            issuedLabel: "1 Dec",
            revokedLabel: null,
            revokedReason: null,
            superseded: true,
            source: "manual",
          },
        ]}
      />,
    );
    fireEvent.click(screen.getByRole("button", { name: "Revoke" }));
    fireEvent.click(screen.getByRole("button", { name: "Revoke this version" }));
    await waitFor(() => {
      expect(screen.getByRole("button", { name: "Issue under a new code" })).toBeDisabled();
    });
    expect(screen.queryByRole("button", { name: "Issuing…" })).toBeNull();
    expect(screen.getByRole("status")).toHaveTextContent("Usually ready within a minute.");
    await act(async () => {
      resolveRevoke({ ok: true, data: {} });
    });
  });

  it("Record EntryActions disables Pin and shows pending text immediately on click", async () => {
    let resolvePin!: (value: unknown) => void;
    setRecordDisplay.mockReturnValue(
      new Promise((resolve) => {
        resolvePin = resolve;
      }),
    );

    render(
      <EntryActions
        siteUrl="https://skilient.com"
        entry={{
          id: "e-1",
          title: "Hackathon",
          status: "sealed",
          code: "ABCD1234",
          pinned: false,
          hidden: false,
          issuerType: "society",
          mistakeOpen: false,
          appealable: false,
        }}
      />,
    );

    const pinBtn = screen.getByTestId("entry-pin");
    fireEvent.click(pinBtn);
    await waitFor(() => {
      expect(pinBtn).toBeDisabled();
      expect(pinBtn).toHaveTextContent("Pinning…");
    });

    await act(async () => {
      resolvePin({ ok: true, data: undefined });
    });
  });
});
