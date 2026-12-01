import type { NewEvent } from "@skilient/platform";

/**
 * The stack's `private.notify(user, actor, type, entity_type, entity_id, data)` calls in market's functions, now one
 * event for notify (market.notice). The payload carries ids, enums and numbers only; what a notice quotes (an
 * organisation's or a job's name, a reason staff wrote) notify reads back through market's NoticeFacts, one batch
 * call per consumer batch.
 */
export interface NoticeInput {
  user: string;
  actor: string | null;
  type: string;
  entityType: string;
  entityId: string;
  data?: Record<string, string | number | boolean | null>;
}

export const notice = (n: NoticeInput): NewEvent => ({
  type: "market.notice",
  subjects: [n.user],
  payload: { user_id: n.user, actor_id: n.actor, notice_type: n.type, entity_type: n.entityType, entity_id: n.entityId, data: n.data ?? {} },
});
