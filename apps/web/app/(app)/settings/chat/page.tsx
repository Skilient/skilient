import type { Metadata } from "next";
import { ChatSettingsForm } from "@/components/chat/chat-settings-form";
import { ReadReceiptsToggle } from "@/components/chat/read-receipts-toggle";
import { getChatSettings } from "@/lib/data/chat";

export const metadata: Metadata = { title: "Chat settings" };

/** /settings/chat (PRD 5.28 + December 2026 rework part 5): who can message me, activity status, read receipts. */
export default async function ChatSettingsPage() {
  const settings = await getChatSettings();
  return (
    <main className="mx-auto flex max-w-2xl flex-col gap-6 px-[var(--page-gutter)] py-8">
      <h1 className="font-display text-h1">Chat</h1>
      <ChatSettingsForm initialDmPolicy={settings.dmPolicy} initialShowActive={settings.showActive} />
      <div className="rounded-lg border border-border-default bg-bg-surface">
        <ReadReceiptsToggle initial={settings.readReceipts} />
      </div>
    </main>
  );
}
