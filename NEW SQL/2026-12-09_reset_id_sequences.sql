-- Move every ID sequence forward to the highest ID already in its table.
--
-- Why: the data was imported with explicit IDs, but the sequences were left at 1.
-- Every insert that relies on the sequence then fails with
--     duplicate key value violates unique constraint "<table>_pkey"
-- (found on the dev database for about 85 tables: warrant, bail, aliases, visits, ...).
--
-- Safe to run at any time and to re-run:
--   * no table data is changed, only sequence positions;
--   * a sequence is only ever moved forward (GREATEST), never back.
--
-- Run with psql (one transaction is fine here):
--     psql -h <host> -U <user> -d inmatemanagement -f 2026-12-09_reset_id_sequences.sql
-- The user needs UPDATE (or ownership) on the sequences.

DO $$
DECLARE
    r        record;
    max_id   bigint;
    seq_last bigint;
    seq_used boolean;
    fixed    int := 0;
BEGIN
    FOR r IN
        SELECT c.table_name,
               c.column_name,
               pg_get_serial_sequence(format('%I.%I', c.table_schema, c.table_name), c.column_name) AS seq
        FROM information_schema.columns c
        WHERE c.table_schema = 'public'
          AND c.column_default LIKE 'nextval(%'
    LOOP
        CONTINUE WHEN r.seq IS NULL;

        EXECUTE format('SELECT COALESCE(MAX(%I), 0) FROM public.%I', r.column_name, r.table_name) INTO max_id;
        EXECUTE format('SELECT last_value, is_called FROM %s', r.seq) INTO seq_last, seq_used;

        -- next value the sequence would hand out
        IF (CASE WHEN seq_used THEN seq_last + 1 ELSE seq_last END) <= max_id THEN
            PERFORM setval(r.seq, max_id, true);   -- next nextval() returns max_id + 1
            fixed := fixed + 1;
            RAISE NOTICE 'fixed %.%: next id is now %', r.table_name, r.column_name, max_id + 1;
        END IF;
    END LOOP;
    RAISE NOTICE 'sequences moved forward: %', fixed;
END $$;

-- Check: should return no rows
SELECT c.table_name, c.column_name
FROM information_schema.columns c
CROSS JOIN LATERAL (
    SELECT pg_get_serial_sequence(format('%I.%I', c.table_schema, c.table_name), c.column_name) AS seq
) s
WHERE c.table_schema = 'public'
  AND c.column_default LIKE 'nextval(%'
  AND s.seq IS NOT NULL
  AND (xpath('/row/m/text()',
             query_to_xml(format('SELECT COALESCE(MAX(%I),0) AS m FROM public.%I', c.column_name, c.table_name),
                          false, true, '')))[1]::text::bigint
      >= (xpath('/row/n/text()',
                query_to_xml(format('SELECT CASE WHEN is_called THEN last_value + 1 ELSE last_value END AS n FROM %s', s.seq),
                             false, true, '')))[1]::text::bigint;
