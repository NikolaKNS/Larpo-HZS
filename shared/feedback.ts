export type FeedbackCategory = "bug" | "suggestion";

export const FEEDBACK_MESSAGE_LIMIT = 1000;

export function isFeedbackCategory(value: unknown): value is FeedbackCategory {
  return value === "bug" || value === "suggestion";
}
