import { Router, type RequestHandler } from "express";
import type { Pool } from "pg";
import { FEEDBACK_MESSAGE_LIMIT, isFeedbackCategory } from "../../shared/feedback.ts";
import { requestsPerMinute } from "./rateLimit.ts";

const SUBMISSION_ID = /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i;

export function feedbackRouter(pool: Pool, requireUser: RequestHandler) {
  const router = Router();

  router.post("/", requireUser, requestsPerMinute(20), async (req, res, next) => {
    res.set("Cache-Control", "no-store");
    const { category, message, submissionId } = req.body ?? {};
    const details = typeof message === "string" ? message.trim() : "";

    if (!isFeedbackCategory(category)) {
      res.status(400).json({ error: "Choose a bug report or an improvement suggestion." });
      return;
    }
    if (!details || details.length > FEEDBACK_MESSAGE_LIMIT || details.includes("\0")) {
      res.status(400).json({ error: `Enter a message of 1 to ${FEEDBACK_MESSAGE_LIMIT} characters.` });
      return;
    }
    if (typeof submissionId !== "string" || !SUBMISSION_ID.test(submissionId)) {
      res.status(400).json({ error: "Invalid feedback submission ID." });
      return;
    }

    const runnerId = req.user!.id;
    try {
      const saved = await pool.query(
        `INSERT INTO feedback_submissions (runner_id, submission_id, category, message)
         VALUES ($1, $2, $3, $4)
         ON CONFLICT (runner_id, submission_id) DO NOTHING`,
        [runnerId, submissionId, category, details],
      );
      if (saved.rowCount) {
        res.status(201).json({ id: submissionId });
        return;
      }

      const duplicate = await pool.query<{ category: string; message: string }>(
        `SELECT category, message FROM feedback_submissions WHERE runner_id = $1 AND submission_id = $2`,
        [runnerId, submissionId],
      );
      const previous = duplicate.rows[0];
      if (previous?.category === category && previous.message === details) {
        res.status(200).json({ id: submissionId });
      } else {
        res.status(409).json({ error: "This submission ID has already been used." });
      }
    } catch (error) {
      next(error);
    }
  });

  return router;
}
