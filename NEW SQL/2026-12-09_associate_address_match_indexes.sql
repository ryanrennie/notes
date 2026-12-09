-- Indexes for associate address matching (IntelLinkService.findAddressMatches).
--
-- The lookup compares street and city with case, spaces and punctuation removed:
--     REGEXP_REPLACE(LOWER(COALESCE(x.street, '')), '[^a-z0-9]', '', 'g')
-- These expressions must stay identical to the ones in IntelLinkService
-- (NORM_STREET / NORM_CITY), or PostgreSQL will not use the indexes.
--
-- Run with psql, NOT inside a transaction (no BEGIN/COMMIT):
--     psql -h <host> -U <user> -d inmatemanagement -f 2026-12-09_associate_address_match_indexes.sql
-- CONCURRENTLY builds without locking out reads or writes. Safe to re-run.
-- If a build is interrupted it leaves an INVALID index: drop it (see bottom) and re-run.

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_addresses_norm_street_city
    ON addresses (
        (REGEXP_REPLACE(LOWER(COALESCE(street, '')), '[^a-z0-9]', '', 'g')),
        (REGEXP_REPLACE(LOWER(COALESCE(city, '')), '[^a-z0-9]', '', 'g'))
    );

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_affiliate_address_norm_street_city
    ON affiliate_address (
        (REGEXP_REPLACE(LOWER(COALESCE(street, '')), '[^a-z0-9]', '', 'g')),
        (REGEXP_REPLACE(LOWER(COALESCE(city, '')), '[^a-z0-9]', '', 'g'))
    );

-- Used to load an associate's addresses and ID cards (affiliates_id -> affiliates.affiliates_pk).
CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_affiliate_address_affiliates_id
    ON affiliate_address (affiliates_id);

CREATE INDEX CONCURRENTLY IF NOT EXISTS idx_affiliates_id_cards_affiliates_id
    ON affiliates_id_cards (affiliates_id);

ANALYZE addresses;
ANALYZE affiliate_address;
ANALYZE affiliates_id_cards;

-- Check: every row should show valid = t
SELECT c.relname AS index_name, i.indisvalid AS valid
FROM pg_index i
JOIN pg_class c ON c.oid = i.indexrelid
WHERE c.relname IN ('idx_addresses_norm_street_city',
                    'idx_affiliate_address_norm_street_city',
                    'idx_affiliate_address_affiliates_id',
                    'idx_affiliates_id_cards_affiliates_id');

-- Rollback (only if needed):
-- DROP INDEX CONCURRENTLY IF EXISTS idx_addresses_norm_street_city;
-- DROP INDEX CONCURRENTLY IF EXISTS idx_affiliate_address_norm_street_city;
-- DROP INDEX CONCURRENTLY IF EXISTS idx_affiliate_address_affiliates_id;
-- DROP INDEX CONCURRENTLY IF EXISTS idx_affiliates_id_cards_affiliates_id;
