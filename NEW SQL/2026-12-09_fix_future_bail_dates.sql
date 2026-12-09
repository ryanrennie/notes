-- 2026-12-09_fix_future_bail_dates.sql
-- Corrects bail records whose date_bailed was mistyped into the future (found 2026-12-09).
-- Each UPDATE only changes the row while it still holds the wrong date, so the script is safe to run twice.
-- The corrected date comes from the other dates on the same record:
--
--  bailed_id | inmate  | was        | now        | evidence
--  13090     | 1586/25 | 2026-12-12 | 2025-12-12 | bailed on committal (committed 2025-12-01), entered 2025-12-13: wrong year
--  13323     | 3290/04 | 2026-12-30 | 2026-01-30 | committed 2026-01-29, entered 2026-01-31: month 12 typed for 01
--  13190     | 1721/25 | 2026-12-31 | 2025-12-31 | committed 2025-12-30, entered 2026-01-04: wrong year
--  13939     | 762/26  | 2062-05-28 | 2026-05-28 | "Bailed at Court", court date 2026-05-28, entered 2026-05-29: digits swapped
--
-- Not corrected: 14027 (853/26) recorded 2027-01-07, which is the warrant's next court date. The real bail date is
-- between committal (2026-06-05) and entry (2026-06-16) and must be taken from the bail papers.

BEGIN;

UPDATE bail SET date_bailed = DATE '2025-12-12' WHERE bailed_id = 13090 AND date_bailed = DATE '2026-12-12';
UPDATE bail SET date_bailed = DATE '2026-01-30' WHERE bailed_id = 13323 AND date_bailed = DATE '2026-12-30';
UPDATE bail SET date_bailed = DATE '2025-12-31' WHERE bailed_id = 13190 AND date_bailed = DATE '2026-12-31';
UPDATE bail SET date_bailed = DATE '2026-05-28' WHERE bailed_id = 13939 AND date_bailed = DATE '2062-05-28';

-- To correct 14027 once the date is known (replace YYYY-MM-DD):
-- UPDATE bail SET date_bailed = DATE 'YYYY-MM-DD' WHERE bailed_id = 14027 AND date_bailed = DATE '2027-01-07';

-- what is still in the future after this (expect only 14027 until it is corrected)
SELECT bailed_id, inmate_id, date_bailed, entry_date FROM bail WHERE date_bailed > CURRENT_DATE ORDER BY date_bailed;

COMMIT;
