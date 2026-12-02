import { ConnectError } from "@connectrpc/connect";
import { MessagingService } from "@skilient/contracts/messaging/v1/messaging_pb";
import { PeopleService } from "@skilient/contracts/people/v1/people_pb";
import { WorkService } from "@skilient/contracts/work/v1/work_pb";
import { appendEvents } from "@skilient/platform";
import { client, serviceSql, type TestStudent } from "./support";

/** Slice B's arrangements, through the services (never Supabase): friends, a DM, a venture team, a deleted account. */
type Account = Pick<TestStudent, "id" | "username"> & { token?: string };

/** Makes two students friends (a request, then the accept), and waits until messaging knows it. */
export async function befriend(a: Account, b: Account): Promise<void> {
  const { requestId } = await client(PeopleService, a.token).sendFriendRequest({ username: b.username });
  await client(PeopleService, b.token).respondFriendRequest({ requestId, accept: true });
  for (let i = 0; i < 80; i++) {
    const rows = await serviceSql("messaging")`select 1 from messaging.friendships where user_id_a = least(${a.id}::uuid, ${b.id}::uuid) and user_id_b = greatest(${a.id}::uuid, ${b.id}::uuid)`;
    if (rows.length) return;
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error("messaging never saw the friendship");
}

export async function openDm(a: Account, b: Account): Promise<string> {
  return (await client(MessagingService, a.token).getOrCreateDm({ username: b.username })).threadId;
}

/** A venture owned by `owner` with `member` accepted onto the team; returns the venture and its team chat once messaging has both. */
export async function ventureTeam(owner: Account, member: Account, title: string): Promise<{ ventureId: string; groupId: string }> {
  const { ventureId } = await client(WorkService, owner.token).createVenture({ type: "project", title, description: "d" });
  const { applicationId } = await client(WorkService, member.token).applyToVenture({ ventureId, roleId: "", message: "In", answers: [] });
  await client(WorkService, owner.token).decideApplication({ applicationId, accept: true });
  for (let i = 0; i < 80; i++) {
    const { threadId } = await client(MessagingService, owner.token).ventureChat({ ventureId });
    if (threadId) return { ventureId, groupId: threadId };
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error("messaging never made the team chat");
}

/** What identity publishes when an account is deleted (its own role writes the event, so consumers accept it). */
export async function deleteAccount(userId: string): Promise<void> {
  await serviceSql("identity").begin(async (tx) => {
    await appendEvents(tx, [{ type: "user.deleted", subjects: [userId], payload: { user_id: userId } }]);
  });
  for (let i = 0; i < 80; i++) {
    const rows = await serviceSql("messaging")`select 1 from messaging.members where user_id = ${userId}::uuid`;
    if (!rows.length) return;
    await new Promise((r) => setTimeout(r, 250));
  }
  throw new Error("messaging never handled the deletion");
}

/** The refusal reason of a failed call, or null when it succeeded. */
export const refusalOf = (p: Promise<unknown>) =>
  p.then(
    () => null,
    (e: unknown) => ConnectError.from(e).metadata.get("x-refusal") ?? `code ${ConnectError.from(e).code}`,
  );
