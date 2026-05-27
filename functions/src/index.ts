import { onCall, HttpsError } from "firebase-functions/v2/https";
import { initializeApp } from "firebase-admin/app";
import { Pool, PoolClient } from "pg";

initializeApp();

// ---------------------------------------------------------------------------
// Database connection
//
// In the local emulator the Data Connect emulator exposes the same Postgres
// instance it uses internally, so we can connect directly for true
// BEGIN/COMMIT/ROLLBACK semantics.
//
// In production, replace this Pool with the Cloud SQL Node.js connector:
//   https://github.com/GoogleCloudPlatform/cloud-sql-nodejs-connector
// ---------------------------------------------------------------------------
const pool = new Pool({
  host: process.env.POSTGRES_HOST ?? "127.0.0.1",
  port: parseInt(process.env.POSTGRES_PORT ?? "5432"),
  database: process.env.POSTGRES_DB ?? "fdcdb",
  user: process.env.POSTGRES_USER ?? "postgres",
  ssl: false,
});

// ---------------------------------------------------------------------------
// Types
// ---------------------------------------------------------------------------
interface QuestionInput {
  prompt: string;
  rightAnswer: string;
  wrongAnswers: string[];
}

interface CreateQuizPayload {
  title: string;
  description: string;
  quizTime: number | null;
  questions: QuestionInput[];
}

// ---------------------------------------------------------------------------
// createQuizWithQuestions
//
// Creates a quiz and all its questions inside a single Postgres transaction.
// If any question insert fails the whole operation rolls back — no orphaned
// quiz rows, no partially-populated quizzes.
//
// Ownership enforcement: creatorUserId is taken from the verified Firebase
// Auth token (request.auth.uid), never from client-supplied data.
// ---------------------------------------------------------------------------
export const createQuizWithQuestions = onCall(async (request) => {
  if (!request.auth) {
    throw new HttpsError("unauthenticated", "Must be signed in");
  }

  const { title, description, quizTime, questions } =
    request.data as CreateQuizPayload;

  const uid = request.auth.uid;
  const token = request.auth.token;
  const username =
    (token["name"] as string | undefined)?.trim() ||
    (token["email"] as string | undefined) ||
    "Unknown";

  const client: PoolClient = await pool.connect();
  try {
    await client.query("BEGIN");

    const quizResult = await client.query<{ id: string }>(
      `INSERT INTO quiz
         (title, description, quiz_time, created_by_username, creator_user_id, created_at)
       VALUES ($1, $2, $3, $4, $5, NOW())
       RETURNING id`,
      [title, description, quizTime ?? null, username, uid]
    );
    const quizId = quizResult.rows[0].id;

    for (const q of questions) {
      await client.query(
        `INSERT INTO question (quiz_id, prompt, right_answer, wrong_answers)
         VALUES ($1, $2, $3, $4)`,
        [quizId, q.prompt, q.rightAnswer, q.wrongAnswers]
      );
    }

    await client.query("COMMIT");
    return { quizId };
  } catch (e) {
    await client.query("ROLLBACK");
    console.error("createQuizWithQuestions transaction failed:", e);
    throw new HttpsError("internal", "Failed to create quiz");
  } finally {
    client.release();
  }
});
