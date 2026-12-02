import "server-only";

import { marketDoc } from "@/lib/services/market";
import type { TierKey } from "@/lib/recruit/constants";

export interface Note {
  id: string;
  body: string;
  created_at: string;
  author: string | null;
  mine: boolean;
}
export const getNotes = async (studentId: string): Promise<Note[]> => marketDoc<Note[]>((m) => m.notesFor({ studentId: studentId }));

export interface ShortlistSummary {
  id: string;
  name: string;
  count: number;
  created_at: string;
}
export const getShortlists = async (): Promise<ShortlistSummary[]> => marketDoc<ShortlistSummary[]>((m) => m.shortlistsList({}));

export interface ShortlistItem {
  id: string;
  visible: boolean;
  student_id: string | null;
  name: string | null;
  university: string | null;
  department: string | null;
  tier: TierKey | null;
  notes: number | null;
  added_by: string | null;
  added_at: string;
}
export const getShortlist = async (id: string): Promise<{ id: string; name: string; items: ShortlistItem[] }> =>
  marketDoc((m) => m.shortlistGet({ shortlistId: id }));
