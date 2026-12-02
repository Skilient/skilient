import "server-only";

import { ageLabel, dayLabel } from "@/lib/format/time";
import type { FeedbackStatus, FeedbackType } from "@/lib/feedback/constants";
import { doc } from "@/lib/services/doc";
import { people } from "@/lib/services/people";
import { trust } from "@/lib/services/trust";

/** Feedback reads (PRD 5.27): the student's own list, and the staff queue and case behind /ops/feedback. */

export interface MyFeedback {
  id: string;
  type: FeedbackType;
  body: string;
  status: FeedbackStatus;
  staffReply: string | null;
  sentLabel: string;
  repliedLabel: string | null;
  hasScreenshot: boolean;
}

export async function getMyFeedback(): Promise<MyFeedback[]> {
  type Row = { id: string; type: FeedbackType; body: string; status: FeedbackStatus; staff_reply: string | null; created_at: string; replied_at: string | null; has_screenshot: boolean };
  const data = doc<Row[]>((await (await trust()).myFeedback({})).json);
  return (data ?? []).map((f) => ({
    id: f.id,
    type: f.type,
    body: f.body,
    status: f.status,
    staffReply: f.staff_reply,
    sentLabel: dayLabel(f.created_at),
    repliedLabel: f.replied_at ? dayLabel(f.replied_at) : null,
    hasScreenshot: f.has_screenshot,
  }));
}

export interface FeedbackQueueRow {
  id: string;
  type: FeedbackType;
  body: string;
  status: FeedbackStatus;
  student: string | null;
  username: string | null;
  claimedBy: string | null;
  claimedByMe: boolean;
  age: string;
}

export async function getFeedbackQueue(open: boolean): Promise<FeedbackQueueRow[]> {
  type Row = { id: string; type: FeedbackType; body: string; status: FeedbackStatus; student_name: string | null; student_username: string | null; claimed_by_name: string | null; claimed_by_me: boolean | null; created_at: string };
  const data = doc<Row[]>((await (await trust()).feedbackQueue({ open })).json);
  return (data ?? []).map((r) => ({
    id: r.id,
    type: r.type,
    body: r.body,
    status: r.status,
    student: r.student_name,
    username: r.student_username,
    claimedBy: r.claimed_by_name,
    claimedByMe: r.claimed_by_me === true,
    age: ageLabel(r.created_at),
  }));
}

export interface FeedbackCase extends FeedbackQueueRow {
  staffReply: string | null;
  page: string | null;
  device: string | null;
  appVersion: string | null;
  screenshotUrl: string | null;
}

export async function getFeedbackCase(id: string): Promise<FeedbackCase | null> {
  type Row = {
    id: string; type: FeedbackType; body: string; status: FeedbackStatus; student_name: string | null; student_username: string | null;
    claimed_by_name: string | null; claimed_by_me: boolean | null; created_at: string; staff_reply: string | null; page: string | null;
    device: string | null; app_version: string | null; screenshot_url?: string | null;
  };
  const data = doc<Row[]>((await (await trust()).feedbackCase({ feedbackId: id })).json);
  const r = data?.[0];
  if (!r) return null;
  // Staff read the screenshot through the short-lived link trust asked media for (the bucket is private).
  const screenshotUrl: string | null = r.screenshot_url ?? null;
  return {
    id: r.id,
    type: r.type,
    body: r.body,
    status: r.status,
    student: r.student_name,
    username: r.student_username,
    claimedBy: r.claimed_by_name,
    claimedByMe: r.claimed_by_me === true,
    age: ageLabel(r.created_at),
    staffReply: r.staff_reply,
    page: r.page,
    device: r.device,
    appVersion: r.app_version,
    screenshotUrl,
  };
}

export interface BatchRow {
  universityId: string;
  name: string;
  finalYearBatch: number | null;
  students: number;
  graduates: number;
}

export async function getBatches(): Promise<BatchRow[]> {
  const r0 = await (await people()).opsBatches({});
  return r0.universities.map((r) => ({
    universityId: r.universityId,
    name: r.name,
    finalYearBatch: r.finalYearBatch || null,
    students: Number(r.students),
    graduates: Number(r.graduates),
  }));
}
