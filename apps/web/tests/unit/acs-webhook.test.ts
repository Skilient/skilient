import { describe, expect, it, vi } from "vitest";
import { handleAcsEmailWebhook, verifyEmailWebhookKey } from "@/lib/monitoring/acs-webhook";

const SECRET = "a".repeat(48);

describe("ACS Event Grid email delivery webhook", () => {
  it("rejects missing secret with 404 and bad key with 401", async () => {
    const record = vi.fn();
    expect(await handleAcsEmailWebhook({ rawBody: "[]", queryKey: SECRET, secret: undefined, record })).toMatchObject({ status: 404 });
    expect(await handleAcsEmailWebhook({ rawBody: "[]", queryKey: "wrong", secret: SECRET, record })).toMatchObject({ status: 401 });
    expect(verifyEmailWebhookKey(SECRET, "short")).toBe(false);
    expect(record).not.toHaveBeenCalled();
  });

  it("answers the Event Grid subscription validation handshake", async () => {
    const record = vi.fn();
    const rawBody = JSON.stringify([
      {
        id: "val-1",
        eventType: "Microsoft.EventGrid.SubscriptionValidationEvent",
        data: { validationCode: "512d38b6-c7b8-40c8-89fe-f46f9e9622b6" },
      },
    ]);
    const res = await handleAcsEmailWebhook({ rawBody, queryKey: SECRET, secret: SECRET, record });
    expect(res).toEqual({
      status: 200,
      outcome: "ok",
      validationResponse: "512d38b6-c7b8-40c8-89fe-f46f9e9622b6",
      recorded: 0,
    });
    expect(record).not.toHaveBeenCalled();
  });

  it("records Delivered and Bounced/Failed reports with deterministic 64-hex keys", async () => {
    const calls: [string, string][] = [];
    const rawBody = JSON.stringify([
      {
        id: "ev-delivered-1",
        eventType: "Microsoft.Communication.EmailDeliveryReportReceived",
        data: { messageId: "msg-1", status: "Delivered", recipient: "hidden@nust.edu.pk" },
      },
      {
        id: "ev-bounced-1",
        eventType: "Microsoft.Communication.EmailDeliveryReportReceived",
        data: { messageId: "msg-2", status: "Bounced" },
      },
      {
        id: "ev-ignored-1",
        eventType: "Microsoft.Communication.EmailDeliveryReportReceived",
        data: { messageId: "msg-3", status: "Expanded" },
      },
    ]);
    const res = await handleAcsEmailWebhook({
      rawBody,
      queryKey: SECRET,
      secret: SECRET,
      record: async (signal, key) => {
        calls.push([signal, key]);
      },
    });
    expect(res).toEqual({ status: 200, outcome: "ok", recorded: 2 });
    expect(calls.map((c) => c[0])).toEqual(["email_delivered", "email_bounced"]);
    for (const [, key] of calls) {
      expect(key).toMatch(/^[0-9a-f]{64}$/);
      expect(key).not.toContain("nust.edu.pk");
    }
  });

  it("refuses malformed JSON or non-array payloads", async () => {
    const record = vi.fn();
    expect(await handleAcsEmailWebhook({ rawBody: "{bad", queryKey: SECRET, secret: SECRET, record })).toMatchObject({ status: 400 });
    expect(await handleAcsEmailWebhook({ rawBody: "{}", queryKey: SECRET, secret: SECRET, record })).toMatchObject({ status: 400 });
    expect(await handleAcsEmailWebhook({ rawBody: "[]", queryKey: SECRET, secret: SECRET, record })).toMatchObject({ status: 400 });
  });
});
