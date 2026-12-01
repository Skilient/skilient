import type { Subject } from "../domain/entitlements";
import { publish, type Tx } from "./db";

/**
 * `billing_notify`: one billing.notice per notice, naming the subject; notify sends it to the subject's readers (the
 * student; an organisation's active admin and billing members; a university's owner), always at once (billing is
 * transactional), reading them back through billing's NoticeFacts. The data carries ids, enums, numbers, dates and
 * plan labels only; a sponsorship notice names its university by id.
 */
export async function notice(tx: Tx, type: Subject, id: string, noticeType: string, entityId: string | null, data: Record<string, unknown> = {}): Promise<void> {
  await publish(tx, [
    {
      type: "billing.notice",
      subjects: [id],
      payload: { subject_type: type, subject_id: id, notice_type: noticeType, entity_id: entityId ?? id, data: { ...data, subject: type } },
    },
  ]);
}
