-- Indexes for associate address matching (IntelLinkService.findAddressMatches).
--
-- The lookup compares street and city with case, spaces and punctuation removed:
--     REGEXP_REPLACE(LOWER(COALESCE(x.street, '')), '[^a-z0-9]', '', 'g')
-- These expressions must stay identical to the ones in IntelLinkService
-- (NORM_STREET / NORM_CITY), or PostgreSQL will not use the indexes.
--
-- Runs anywhere: psql, pgAdmin, DBeaver, inside or outside a transaction. Safe to re-run.
--     psql -h <host> -U <user> -d inmatemanagement -f 2026-12-09_associate_address_match_indexes.sql
-- Each index briefly blocks saves to its table while it builds (well under a second: about 25,000 addresses
-- and 15,000 ID cards). Concurrent builds were not used: they cannot run inside a transaction, as GUI tools do.
-- If a build is interrupted it leaves an INVALID index: drop it (see bottom) and re-run.

CREATE INDEX IF NOT EXISTS idx_addresses_norm_street_city
    ON addresses (
        (REGEXP_REPLACE(LOWER(COALESCE(street, '')), '[^a-z0-9]', '', 'g')),
        (REGEXP_REPLACE(LOWER(COALESCE(city, '')), '[^a-z0-9]', '', 'g'))
    );

CREATE INDEX IF NOT EXISTS idx_affiliate_address_norm_street_city
    ON affiliate_address (
        (REGEXP_REPLACE(LOWER(COALESCE(street, '')), '[^a-z0-9]', '', 'g')),
        (REGEXP_REPLACE(LOWER(COALESCE(city, '')), '[^a-z0-9]', '', 'g'))
    );

-- Used to load an associate's addresses and ID cards (affiliates_id -> affiliates.affiliates_pk).
CREATE INDEX IF NOT EXISTS idx_affiliate_address_affiliates_id
    ON affiliate_address (affiliates_id);

CREATE INDEX IF NOT EXISTS idx_affiliates_id_cards_affiliates_id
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
-- DROP INDEX IF EXISTS idx_addresses_norm_street_city;
-- DROP INDEX IF EXISTS idx_affiliate_address_norm_street_city;
-- DROP INDEX IF EXISTS idx_affiliate_address_affiliates_id;
-- DROP INDEX IF EXISTS idx_affiliates_id_cards_affiliates_id;
