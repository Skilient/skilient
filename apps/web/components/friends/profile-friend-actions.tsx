import { FriendOverflowMenu } from "@/components/friends/friend-overflow-menu";
import { ConfirmAction } from "@/components/ventures/confirm-action";
import { Badge, Button } from "@/components/ui";
import { openDm } from "@/lib/actions/chat";
import {
  cancelFriendRequest,
  respondFriendRequest,
  sendFriendRequest,
  unblockUser,
} from "@/lib/actions/friends";
import type { FriendshipState } from "@/lib/data/friends";

/**
 * Add friend / Request sent / Accept / Friends, Message, and overflow menu (Unfriend, Block)
 * on someone else's profile (PRD 5.4, 5.8, UX-034, UX-035).
 */
export function ProfileFriendActions({
  username,
  fullName,
  state,
  requestId,
}: {
  username: string;
  fullName: string;
  state: Exclude<FriendshipState, "self">;
  requestId: string | null;
}) {
  const first = fullName.split(" ")[0] || fullName;
  const messageHintId = `message-hint-${username}`;

  if (state === "blocked") {
    return (
      <div className="flex flex-wrap items-center gap-2" data-testid="friend-actions">
        <span className="text-body-sm text-text-secondary">You blocked {first}.</span>
        <ConfirmAction action={unblockUser.bind(null, username)} label="Unblock" variant="secondary" />
      </div>
    );
  }

  return (
    <div className="flex flex-col gap-2" data-testid="friend-actions">
      <div className="flex flex-wrap items-center gap-2">
        {state === "none" ? (
          <ConfirmAction action={sendFriendRequest.bind(null, username)} label="Add friend" variant="primary" />
        ) : null}
        {state === "sent" && requestId ? (
          <>
            <Badge>Request sent</Badge>
            <ConfirmAction action={cancelFriendRequest.bind(null, requestId)} label="Cancel request" variant="ghost" />
          </>
        ) : null}
        {state === "received" && requestId ? (
          <>
            <ConfirmAction action={respondFriendRequest.bind(null, requestId, true)} label="Accept request" variant="primary" />
            <ConfirmAction action={respondFriendRequest.bind(null, requestId, false)} label="Decline" variant="ghost" />
          </>
        ) : null}
        {state === "friends" ? (
          <>
            <Badge tone="success">Friends</Badge>
            <ConfirmAction action={openDm.bind(null, username)} label="Message" variant="primary" />
          </>
        ) : (
          <Button
            type="button"
            variant="secondary"
            disabled
            aria-describedby={messageHintId}
            title="Only friends can message. Add friend first."
            data-testid="disabled-message-btn"
          >
            Message
          </Button>
        )}
        <FriendOverflowMenu username={username} fullName={fullName} showUnfriend={state === "friends"} />
      </div>
      {state !== "friends" ? (
        <p id={messageHintId} className="text-body-sm text-text-secondary" data-testid="message-friends-only-hint">
          Only friends can message. Add friend first.
        </p>
      ) : null}
    </div>
  );
}
