import { createHash, randomBytes, scrypt, timingSafeEqual } from "node:crypto";
import { promisify } from "node:util";
import { Router, type Request, type RequestHandler } from "express";
import type { Pool } from "pg";
import { requestsPerMinute } from "./rateLimit.ts";
import { userJson, type UserRow } from "./types.ts";

const deriveKey = promisify(scrypt);
const TOKEN_PATTERN = /^Bearer ([0-9a-f]{64})$/i;

type CredentialRow = UserRow & { password_hash: string | null };

function validPassword(password: unknown): password is string {
  return typeof password === "string" && password.length >= 8 && password.length <= 128;
}

async function hashPassword(password: string) {
  const salt = randomBytes(16).toString("hex");
  const key = await deriveKey(password, salt, 64) as Buffer;
  return `${salt}:${key.toString("hex")}`;
}

async function verifyPassword(password: string, hash: string) {
  const [salt, rawKey] = hash.split(":");
  const storedKey = Buffer.from(rawKey, "hex");
  const candidate = await deriveKey(password, salt, storedKey.length) as Buffer;
  return timingSafeEqual(candidate, storedKey);
}

function comparableName(name: string) {
  return name.normalize("NFC").toLocaleLowerCase("sr");
}

function credentials(req: Request) {
  const name = typeof req.body?.name === "string" ? req.body.name.trim() : "";
  const bibNumber = typeof req.body?.bibNumber === "string" ? req.body.bibNumber.trim() : "";
  const password: unknown = req.body?.password;
  if (name.length < 2 || name.length > 80 || !/^\d{1,6}$/.test(bibNumber) || !validPassword(password)) {
    return null;
  }
  return { name, bibNumber, password };
}

function tokenHash(token: string) {
  return createHash("sha256").update(token).digest("hex");
}

function requestTokenHash(req: Request) {
  const token = req.header("authorization")?.match(TOKEN_PATTERN)?.[1];
  return token ? tokenHash(token) : null;
}

export function requireRunner(pool: Pool): RequestHandler {
  return async (req, res, next) => {
    try {
      const hash = requestTokenHash(req);
      if (hash) {
        const result = await pool.query<UserRow>(
          `SELECT u.id, u.name, u.bib_number, u.xp, u.level, u.total_distance_m, u.is_simulated, u.created_at
           FROM runner_sessions s JOIN users u ON u.id = s.user_id
           WHERE s.token_hash = $1 AND s.expires_at > NOW()`,
          [hash],
        );
        if (result.rows[0]) {
          req.user = result.rows[0];
          next();
          return;
        }
      }
      res.status(401).json({ error: "Prijavi se pa pokušaj ponovo." });
    } catch (error) {
      next(error);
    }
  };
}

export function runnerAuthRoutes(pool: Pool) {
  const router = Router();
  const limit = requestsPerMinute(60);

  router.use((_req, res, next) => {
    res.set("Cache-Control", "no-store");
    next();
  });

  router.post("/register", limit, async (req, res, next) => {
    try {
      const input = credentials(req);
      if (!input) {
        res.status(400).json({ error: "Unesi ime, startni broj (1–6 cifara) i lozinku (8–128 znakova)." });
        return;
      }
      const passwordHash = await hashPassword(input.password);
      const token = randomBytes(32).toString("hex");
      const result = await pool.query<UserRow>(
        `WITH new_runner AS (
           INSERT INTO users (name, bib_number, password_hash) VALUES ($1, $2, $3)
           ON CONFLICT (bib_number) DO NOTHING
           RETURNING *
         ), new_session AS (
           INSERT INTO runner_sessions (token_hash, user_id)
           SELECT $4, id FROM new_runner
         )
         SELECT * FROM new_runner`,
        [input.name, input.bibNumber, passwordHash, tokenHash(token)],
      );
      if (!result.rows[0]) {
        res.status(409).json({ error: "Ovaj startni broj je već registrovan." });
        return;
      }
      res.status(201).json({ user: userJson(result.rows[0]), token });
    } catch (error) {
      next(error);
    }
  });

  router.post("/login", limit, async (req, res, next) => {
    try {
      const input = credentials(req);
      if (!input) {
        res.status(400).json({ error: "Unesi ime, startni broj (1–6 cifara) i lozinku (8–128 znakova)." });
        return;
      }
      const result = await pool.query<CredentialRow>("SELECT * FROM users WHERE bib_number = $1", [input.bibNumber]);
      const runner = result.rows[0];
      if (!runner?.password_hash || comparableName(runner.name) !== comparableName(input.name) ||
          !(await verifyPassword(input.password, runner.password_hash))) {
        res.status(401).json({ error: "Prijava nije uspela. Proveri podatke ili zatraži lozinku od organizatora." });
        return;
      }
      const token = randomBytes(32).toString("hex");
      const session = await pool.query(
        `INSERT INTO runner_sessions (token_hash, user_id)
         SELECT $1, id FROM users WHERE id = $2 AND password_hash = $3 FOR UPDATE`,
        [tokenHash(token), runner.id, runner.password_hash],
      );
      if (!session.rowCount) {
        res.status(401).json({ error: "Lozinka je promenjena. Prijavi se ponovo." });
        return;
      }
      res.json({ user: userJson(runner), token });
    } catch (error) {
      next(error);
    }
  });

  router.delete("/session", async (req, res, next) => {
    try {
      const hash = requestTokenHash(req);
      if (hash) await pool.query("DELETE FROM runner_sessions WHERE token_hash = $1", [hash]);
      res.status(204).end();
    } catch (error) {
      next(error);
    }
  });

  return router;
}

export async function resetRunnerPassword(pool: Pool, bibNumber: string, password: string) {
  if (!/^\d{1,6}$/.test(bibNumber) || !validPassword(password)) {
    throw new Error("Provide a bib number (1–6 digits) and a password (8–128 characters).");
  }
  const hash = await hashPassword(password);
  const client = await pool.connect();
  try {
    await client.query("BEGIN");
    const updated = await client.query<{ id: string }>(
      "UPDATE users SET password_hash = $2 WHERE bib_number = $1 RETURNING id",
      [bibNumber, hash],
    );
    if (!updated.rows[0]) throw new Error(`No runner with bib ${bibNumber}.`);
    await client.query("DELETE FROM runner_sessions WHERE user_id = $1", [updated.rows[0].id]);
    await client.query("COMMIT");
  } catch (error) {
    await client.query("ROLLBACK");
    throw error;
  } finally {
    client.release();
  }
}
