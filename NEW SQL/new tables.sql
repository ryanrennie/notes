queries
 · SQL
-- If you already created saved_queries, drop it first (DROP TABLE saved_queries;) unless it holds queries you want to keep
CREATE TABLE IF NOT EXISTS saved_queries (
    id          BIGSERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    description VARCHAR(500),
    spec        TEXT NOT NULL,
    shared      BOOLEAN NOT NULL DEFAULT FALSE,
    owner_id    BIGINT NOT NULL,
    created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_saved_queries_owner_name UNIQUE (owner_id, name),
    CONSTRAINT fk_saved_queries_owner FOREIGN KEY (owner_id) REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================================
-- INTELLIGENCE, GANGS, CONFISCATED PHONES, CONTACTS, MESSAGES & ASSETS
-- Compatible with PostgreSQL 12+
-- ============================================================

-- 1. Gang Registry
CREATE TABLE gangs (
    gang_id SERIAL PRIMARY KEY,
    gang_name VARCHAR(100) NOT NULL UNIQUE,
    gang_code VARCHAR(30) UNIQUE,
    territory_region VARCHAR(100),
    threat_level VARCHAR(20) NOT NULL DEFAULT 'Medium',
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    description TEXT,
    author VARCHAR(50) NOT NULL,
    entry_date DATE NOT NULL DEFAULT CURRENT_DATE
);

-- 2. Inmate-to-Gang Membership & Links
CREATE TABLE inmate_gang_links (
    inmate_gang_id SERIAL PRIMARY KEY,
    inmate_id VARCHAR(40) NOT NULL,
    gang_id INTEGER NOT NULL,
    role_in_gang VARCHAR(60),
    affil_status VARCHAR(30) NOT NULL DEFAULT 'Suspected',
    confidence_level VARCHAR(20) NOT NULL DEFAULT 'Medium',
    date_linked DATE NOT NULL DEFAULT CURRENT_DATE,
    remarks TEXT,
    author VARCHAR(50) NOT NULL,
    entry_date DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_inmate_gang_inmate FOREIGN KEY (inmate_id)
        REFERENCES inmates(inmate_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_inmate_gang_gang FOREIGN KEY (gang_id)
        REFERENCES gangs(gang_id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT uq_inmate_gang UNIQUE (inmate_id, gang_id)
);

CREATE INDEX idx_inmate_gang_inmate ON inmate_gang_links(inmate_id);
CREATE INDEX idx_inmate_gang_gang ON inmate_gang_links(gang_id);

-- 3. Confiscated Cellphones
CREATE TABLE confiscated_cellphones (
    cellphone_id SERIAL PRIMARY KEY,
    inmate_id VARCHAR(40) NOT NULL,
    station VARCHAR(60),
    date_confiscated DATE NOT NULL,
    location_found VARCHAR(100),
    brand VARCHAR(50),
    model VARCHAR(80),
    imei_1 VARCHAR(25),
    imei_2 VARCHAR(25),
    serial_number VARCHAR(60),
    phone_number_1 VARCHAR(25),
    phone_number_2 VARCHAR(25),
    carrier VARCHAR(50),
    passcode_status VARCHAR(40),
    forensic_status VARCHAR(40) NOT NULL DEFAULT 'Pending',
    evidence_tag VARCHAR(60),
    remarks TEXT,
    author VARCHAR(50) NOT NULL,
    entry_date DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_cellphone_inmate FOREIGN KEY (inmate_id)
        REFERENCES inmates(inmate_id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX idx_cellphone_inmate ON confiscated_cellphones(inmate_id);
CREATE INDEX idx_cellphone_imei1 ON confiscated_cellphones(imei_1);
CREATE INDEX idx_cellphone_phone1 ON confiscated_cellphones(phone_number_1);

-- 4. Extracted Phone Contacts
CREATE TABLE confiscated_phone_contacts (
    contact_id SERIAL PRIMARY KEY,
    cellphone_id INTEGER NOT NULL,
    contact_name VARCHAR(120),
    phone_number VARCHAR(30),
    alt_phone_number VARCHAR(30),
    email VARCHAR(120),
    organization VARCHAR(100),
    source_storage VARCHAR(40) NOT NULL DEFAULT 'DEVICE', -- DEVICE | SIM | CLOUD | BACKUP | WHATSAPP | TELEGRAM
    is_flagged BOOLEAN NOT NULL DEFAULT FALSE,
    remarks TEXT,
    author VARCHAR(50) NOT NULL,
    entry_date DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_phone_contact_cellphone FOREIGN KEY (cellphone_id)
        REFERENCES confiscated_cellphones(cellphone_id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX idx_phone_contacts_cellphone ON confiscated_phone_contacts(cellphone_id);
CREATE INDEX idx_phone_contacts_number ON confiscated_phone_contacts(phone_number);
CREATE INDEX idx_phone_contacts_flagged ON confiscated_phone_contacts(is_flagged);

-- 5. Extracted Phone Messages & Call Logs
CREATE TABLE confiscated_phone_messages (
    message_id SERIAL PRIMARY KEY,
    cellphone_id INTEGER NOT NULL,
    channel VARCHAR(30) NOT NULL DEFAULT 'SMS', -- SMS | MMS | WHATSAPP | CALL_LOG | OTHER
    direction VARCHAR(20) NOT NULL DEFAULT 'INBOUND', -- INBOUND | OUTBOUND | MISSED
    sender_value VARCHAR(120),
    recipient_value VARCHAR(120),
    message_timestamp TIMESTAMP,
    duration_seconds INTEGER NOT NULL DEFAULT 0,
    message_body TEXT,
    is_deleted_recovered BOOLEAN NOT NULL DEFAULT FALSE,
    is_flagged BOOLEAN NOT NULL DEFAULT FALSE,
    remarks TEXT,
    author VARCHAR(50) NOT NULL,
    entry_date DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_phone_message_cellphone FOREIGN KEY (cellphone_id)
        REFERENCES confiscated_cellphones(cellphone_id) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX idx_phone_messages_cellphone ON confiscated_phone_messages(cellphone_id);
CREATE INDEX idx_phone_messages_sender ON confiscated_phone_messages(sender_value);
CREATE INDEX idx_phone_messages_recipient ON confiscated_phone_messages(recipient_value);
CREATE INDEX idx_phone_messages_ts ON confiscated_phone_messages(message_timestamp);
CREATE INDEX idx_phone_messages_flagged ON confiscated_phone_messages(is_flagged);

-- 6. Assets (Vehicles, Real Estate, Accounts, Electronics, Other)
CREATE TABLE assets (
    asset_id SERIAL PRIMARY KEY,
    asset_tag VARCHAR(60) UNIQUE,
    asset_type VARCHAR(40) NOT NULL, -- VEHICLE | PROPERTY | ACCOUNT | DEVICE | OTHER
    category VARCHAR(60),
    description TEXT NOT NULL,
    identifier_value VARCHAR(120),
    estimated_value DECIMAL(15, 2) NOT NULL DEFAULT 0.00,
    currency_code VARCHAR(10) NOT NULL DEFAULT 'TTD',
    status VARCHAR(30) NOT NULL DEFAULT 'Active',
    remarks TEXT,
    author VARCHAR(50) NOT NULL,
    entry_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE INDEX idx_assets_identifier ON assets(identifier_value);
CREATE INDEX idx_assets_type ON assets(asset_type);

-- 7. Unified Multi-Entity Intelligence Links
-- entity_a_type / entity_b_type: INMATE | GANG | CELLPHONE | PHONE_NUMBER | ASSET | AFFILIATE | VISITOR | SURETY | ADDRESS | CASE
CREATE TABLE intel_entity_links (
    link_id SERIAL PRIMARY KEY,
    entity_a_type VARCHAR(30) NOT NULL,
    entity_a_id VARCHAR(80) NOT NULL,
    entity_b_type VARCHAR(30) NOT NULL,
    entity_b_id VARCHAR(80) NOT NULL,
    relationship_type VARCHAR(60) NOT NULL,
    strength_score INTEGER NOT NULL DEFAULT 1,
    notes TEXT,
    linked_date DATE NOT NULL DEFAULT CURRENT_DATE,
    author VARCHAR(50) NOT NULL,
    entry_date DATE NOT NULL DEFAULT CURRENT_DATE
);

CREATE INDEX idx_intel_links_a ON intel_entity_links(entity_a_type, entity_a_id);
CREATE INDEX idx_intel_links_b ON intel_entity_links(entity_b_type, entity_b_id);