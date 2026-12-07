export const RUN_TITLE_LIMIT = 80;

export function normalizeRunTitle(value: unknown): string | null | undefined {
  if (value === null) return null;
  if (typeof value !== "string") return undefined;
  const title = value.trim();
  if (title.length > RUN_TITLE_LIMIT || title.includes("\0")) return undefined;
  return title || null;
}
