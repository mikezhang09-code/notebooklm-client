-- Restore the artifact_chunks(artifact_id, ordinal) index.
--
-- schema.sql defines ix_chunks_artifact, but a live corpus DB was found
-- without it (only the PK and the vector index). Every per-artifact chunk
-- lookup then full-scans artifact_chunks — most visibly the `chunk_count`
-- subquery in GET /api/corpus/artifacts, which took ~28 s for 200 rows over
-- 17k chunks and made every Free Forms page crawl. The FK's ON DELETE CASCADE
-- also scans the table on each artifact delete without it.
--
-- Additive and idempotent — safe to run multiple times. ONLINE keeps the
-- table readable and writable while the index builds.
--
-- Usage (from webapp/):
--   npx tsx server/corpus/run-migration.ts schema.alter-chunks-artifact-index.sql

DECLARE
  e_already_exists EXCEPTION;
  PRAGMA EXCEPTION_INIT(e_already_exists, -955);
  PRAGMA EXCEPTION_INIT(e_already_exists, -1408);
BEGIN
  EXECUTE IMMEDIATE 'CREATE INDEX ix_chunks_artifact ON artifact_chunks(artifact_id, ordinal) ONLINE';
EXCEPTION WHEN e_already_exists THEN NULL;
END;
/

SELECT index_name, status FROM user_indexes WHERE index_name = 'IX_CHUNKS_ARTIFACT';
