--
-- PostgreSQL database dump
--

\restrict tJHsucznVX5lEI9Boh6yKfWnNJ1ZWPIRnWnQ76CvbhbzFLAbhPib4zuNEKLvI3c

-- Dumped from database version 17.10
-- Dumped by pg_dump version 17.10

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: uuid-ossp; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS "uuid-ossp" WITH SCHEMA public;


--
-- Name: EXTENSION "uuid-ossp"; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION "uuid-ossp" IS 'generate universally unique identifiers (UUIDs)';


--
-- Name: log_audit_insert(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.log_audit_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO auditinserts (log_date_time, username, querystring)
    VALUES (CURRENT_TIMESTAMP, CURRENT_USER, current_query());
    RETURN NEW;
END;
$$;


--
-- Name: update_entry_date(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_entry_date() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.entry_date = CURRENT_DATE;
    RETURN NEW;
END;
$$;


--
-- Name: update_updated_at_column(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.update_updated_at_column() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: allocations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.allocations (
    allocation_id integer NOT NULL,
    station character varying(60) NOT NULL,
    division character varying(100) NOT NULL,
    cell character varying(60) NOT NULL,
    date_allocated date,
    inmate_id character varying(40),
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE NOT NULL,
    remarks character varying(255) NOT NULL
);


--
-- Name: descriptive; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.descriptive (
    descriptive_id integer NOT NULL,
    complexion character varying(20) NOT NULL,
    height character varying(10) NOT NULL,
    metric_height character varying(10) NOT NULL,
    weight character varying(10) NOT NULL,
    metric_weight character varying(10) NOT NULL,
    occupation character varying(40) NOT NULL,
    literate character varying(10) NOT NULL,
    no_of_times_in_prison character varying(20) NOT NULL,
    no_of_times_in_prison_this_year character varying(10) NOT NULL,
    last_imprsonment character varying(10) NOT NULL,
    build character varying(40) NOT NULL,
    face_shape character varying(40) NOT NULL,
    eye_colour character varying(40) NOT NULL,
    spectacles character varying(10) NOT NULL,
    moustache character varying(40) NOT NULL,
    beard character varying(40) NOT NULL,
    children character varying(10) NOT NULL,
    foreigner character varying(5) NOT NULL,
    foreigner_country character varying(100) NOT NULL,
    religion character varying(40) NOT NULL,
    race character varying(20) NOT NULL,
    dob date,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: discharge; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.discharge (
    discharged_id integer NOT NULL,
    date_discharged date,
    discharge_reason character varying(100) NOT NULL,
    warrant_id integer NOT NULL,
    inmate_id character varying(40) NOT NULL,
    remarks text NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: inmates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inmates (
    kcn character varying(255) NOT NULL,
    inmate_id character varying(40) NOT NULL,
    formof_id character varying(40) NOT NULL,
    first_name character varying(40) NOT NULL,
    last_name character varying(40) NOT NULL,
    other_name character varying(40) NOT NULL,
    gender character varying(40) NOT NULL,
    sub_classification character varying(40) NOT NULL,
    same_name_count integer,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: active_inmates; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.active_inmates AS
 SELECT i.inmate_id,
    i.first_name,
    i.last_name,
    i.other_name,
    i.gender,
    i.sub_classification,
    i.entry_date,
    d.dob,
    d.race,
    d.religion,
    a.station AS current_station,
    a.cell AS current_cell,
    a.division AS current_division
   FROM ((public.inmates i
     LEFT JOIN public.descriptive d ON (((i.inmate_id)::text = (d.inmate_id)::text)))
     LEFT JOIN public.allocations a ON (((i.inmate_id)::text = (a.inmate_id)::text)))
  WHERE (NOT ((i.inmate_id)::text IN ( SELECT DISTINCT discharge.inmate_id
           FROM public.discharge
          WHERE (discharge.date_discharged IS NOT NULL))));


--
-- Name: addresses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.addresses (
    address_id integer NOT NULL,
    street character varying(100) NOT NULL,
    city character varying(100) NOT NULL,
    region character varying(20),
    country character varying(100) NOT NULL,
    other_address_info text NOT NULL,
    inmate_id character varying(40) NOT NULL,
    author character varying(23) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: addresses_address_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.addresses_address_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: addresses_address_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.addresses_address_id_seq OWNED BY public.addresses.address_id;


--
-- Name: adjudication_and_reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.adjudication_and_reports (
    id integer NOT NULL,
    inmate_id character varying(40) NOT NULL,
    report character varying(60) NOT NULL,
    incident_date date NOT NULL,
    station character varying(60) NOT NULL,
    action text NOT NULL,
    reporting_officer character varying(40) NOT NULL,
    outcome text NOT NULL,
    remarks text NOT NULL,
    author character varying(23) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE NOT NULL
);


--
-- Name: adjudication_and_reports_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.adjudication_and_reports_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: adjudication_and_reports_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.adjudication_and_reports_id_seq OWNED BY public.adjudication_and_reports.id;


--
-- Name: affiliate_address; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.affiliate_address (
    affiliate_address_id integer NOT NULL,
    street character varying(255),
    city character varying(100),
    country character varying(100),
    affiliates_id integer,
    author character varying(100),
    entry_date date
);


--
-- Name: affiliate_address_affiliate_address_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.affiliate_address_affiliate_address_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: affiliate_address_affiliate_address_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.affiliate_address_affiliate_address_id_seq OWNED BY public.affiliate_address.affiliate_address_id;


--
-- Name: affiliates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.affiliates (
    affiliates_pk integer NOT NULL,
    affiliates_id character varying(40) NOT NULL,
    formof_id character varying(40) NOT NULL,
    firstname character varying(40) NOT NULL,
    lastname character varying(40) NOT NULL,
    othername character varying(40) NOT NULL,
    relation character varying(100) NOT NULL,
    gender character varying(20) NOT NULL,
    contact character varying(50) NOT NULL,
    affiliate_email character varying(100) NOT NULL,
    notes text NOT NULL,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: affiliates_affiliates_pk_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.affiliates_affiliates_pk_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: affiliates_affiliates_pk_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.affiliates_affiliates_pk_seq OWNED BY public.affiliates.affiliates_pk;


--
-- Name: affiliates_id_cards; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.affiliates_id_cards (
    id_card_id integer NOT NULL,
    id_number character varying(20),
    id_type character varying(30),
    affiliates_id integer NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE,
    frontimage character varying(100) NOT NULL,
    backimage character varying(100) NOT NULL,
    deleted_at timestamp without time zone
);


--
-- Name: affiliates_id_cards_id_card_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.affiliates_id_cards_id_card_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: affiliates_id_cards_id_card_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.affiliates_id_cards_id_card_id_seq OWNED BY public.affiliates_id_cards.id_card_id;


--
-- Name: aliases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.aliases (
    alias_id integer NOT NULL,
    alias character varying(100) NOT NULL,
    inmate_id character varying(255) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: aliases_alias_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.aliases_alias_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: aliases_alias_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.aliases_alias_id_seq OWNED BY public.aliases.alias_id;


--
-- Name: allocations_allocation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.allocations_allocation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: allocations_allocation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.allocations_allocation_id_seq OWNED BY public.allocations.allocation_id;


--
-- Name: appeal; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.appeal (
    appeal_id integer NOT NULL,
    date_appeal date NOT NULL,
    status character varying(255) NOT NULL,
    date_withdrawn date,
    date_abandon date,
    date_determined date,
    warrant_id integer NOT NULL,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: appeal_appeal_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.appeal_appeal_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: appeal_appeal_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.appeal_appeal_id_seq OWNED BY public.appeal.appeal_id;


--
-- Name: assessment; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.assessment (
    assess_id integer NOT NULL,
    type_of_assess character varying(150) NOT NULL,
    filename character varying(150) NOT NULL,
    file_path character varying(255) NOT NULL,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE NOT NULL
);


--
-- Name: assessment_assess_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.assessment_assess_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: assessment_assess_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.assessment_assess_id_seq OWNED BY public.assessment.assess_id;


--
-- Name: auditdelete; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditdelete (
    delete_log_id integer NOT NULL,
    log_date_time timestamp without time zone,
    querystring text,
    username character varying(60)
);


--
-- Name: auditdelete_delete_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auditdelete_delete_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: auditdelete_delete_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auditdelete_delete_log_id_seq OWNED BY public.auditdelete.delete_log_id;


--
-- Name: auditinserts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditinserts (
    insert_log_id integer NOT NULL,
    log_date_time timestamp without time zone,
    querystring text,
    username character varying(60)
);


--
-- Name: auditinserts_insert_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auditinserts_insert_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: auditinserts_insert_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auditinserts_insert_log_id_seq OWNED BY public.auditinserts.insert_log_id;


--
-- Name: auditlogin; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditlogin (
    log_id integer NOT NULL,
    log_date_time timestamp without time zone,
    type_of_log character varying(8),
    username character varying(60)
);


--
-- Name: auditlogin_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auditlogin_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: auditlogin_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auditlogin_log_id_seq OWNED BY public.auditlogin.log_id;


--
-- Name: auditupdates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.auditupdates (
    update_log_id integer NOT NULL,
    log_date_time timestamp without time zone,
    querystring text,
    username character varying(60)
);


--
-- Name: auditupdates_update_log_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.auditupdates_update_log_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: auditupdates_update_log_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.auditupdates_update_log_id_seq OWNED BY public.auditupdates.update_log_id;


--
-- Name: bail; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.bail (
    bailed_id integer NOT NULL,
    date_bailed date,
    bailed_on_committal character varying(3) NOT NULL,
    jp character varying(100) NOT NULL,
    justice_of_the_peace_id character varying(100) NOT NULL,
    deed_number character varying(100) NOT NULL,
    bail_type character varying(100) NOT NULL,
    bail_payment integer NOT NULL,
    surety character varying(100) NOT NULL,
    surety_idcard_number character varying(100) NOT NULL,
    judge_paper_and_approval character varying(60) NOT NULL,
    warrant_id integer NOT NULL,
    inmate_id character varying(40) NOT NULL,
    surety_address character varying(100) NOT NULL,
    electronic_monitoring character varying(3) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: bail_bailed_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.bail_bailed_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: bail_bailed_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.bail_bailed_id_seq OWNED BY public.bail.bailed_id;


--
-- Name: courtorderdischarge; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.courtorderdischarge (
    courtorder_discharged_id integer NOT NULL,
    date_discharged date,
    discharge_reason character varying(100),
    courtorder_id integer NOT NULL,
    remarks text,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: courtorderdischarge_courtorder_discharged_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.courtorderdischarge_courtorder_discharged_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: courtorderdischarge_courtorder_discharged_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.courtorderdischarge_courtorder_discharged_id_seq OWNED BY public.courtorderdischarge.courtorder_discharged_id;


--
-- Name: deaths; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.deaths (
    death_id integer NOT NULL,
    date_died date,
    cause_of_death character varying(100) NOT NULL,
    station character varying(60) NOT NULL,
    location character varying(100) NOT NULL,
    remarks text NOT NULL,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: deaths_death_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.deaths_death_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: deaths_death_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.deaths_death_id_seq OWNED BY public.deaths.death_id;


--
-- Name: departments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.departments (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    code character varying(20) NOT NULL,
    description text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: departments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.departments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: departments_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.departments_id_seq OWNED BY public.departments.id;


--
-- Name: descriptive_descriptive_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.descriptive_descriptive_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: descriptive_descriptive_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.descriptive_descriptive_id_seq OWNED BY public.descriptive.descriptive_id;


--
-- Name: discharge_discharged_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.discharge_discharged_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: discharge_discharged_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.discharge_discharged_id_seq OWNED BY public.discharge.discharged_id;


--
-- Name: inmate_distinguishing_marks; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inmate_distinguishing_marks (
    mark_id integer NOT NULL,
    area_of_body character varying(50),
    mark_description text,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: inmate_distinguishing_marks_mark_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.inmate_distinguishing_marks_mark_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: inmate_distinguishing_marks_mark_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.inmate_distinguishing_marks_mark_id_seq OWNED BY public.inmate_distinguishing_marks.mark_id;


--
-- Name: warrant; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.warrant (
    warrant_id integer NOT NULL,
    convict_number character varying(10) NOT NULL,
    case_number character varying(2000) NOT NULL,
    court character varying(100) NOT NULL,
    classification character varying(40) NOT NULL,
    date_of_conviction date,
    committal_date date,
    epd date,
    fd date,
    court_date date,
    nextassizes character varying(3) DEFAULT 'No'::character varying,
    bail_status character varying(100) NOT NULL,
    special_approval character varying(100) NOT NULL,
    embassy character varying(255) NOT NULL,
    primaryoffence character varying(100) NOT NULL,
    cashalternatives numeric(10,2) DEFAULT 0.00,
    debtandcost numeric(10,2) DEFAULT 0.00,
    maintainance numeric(10,2) DEFAULT 0.00,
    fine numeric(10,4) DEFAULT 0.0000,
    compensation numeric(19,2) DEFAULT 0.00,
    _years integer DEFAULT 0,
    _months integer DEFAULT 0,
    _days integer DEFAULT 0,
    _weeks integer DEFAULT 0,
    nature_of_sentence character varying(255) NOT NULL,
    sentence_run character varying(255) NOT NULL,
    bws numeric(10,2) DEFAULT 0.00,
    inmate_id character varying(40) NOT NULL,
    remarks text,
    highcout character varying(40) NOT NULL,
    highcout_casenumber character varying(50) NOT NULL,
    fine_payed_on_committal character varying(10) NOT NULL,
    bail_conditions character varying(12000) NOT NULL,
    dated date,
    at_dpp_bw character varying(25) NOT NULL,
    received_or_returned date,
    status character varying(40) NOT NULL,
    intakestation character varying(60) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: inmate_warrants; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.inmate_warrants AS
 SELECT i.inmate_id,
    i.first_name,
    i.last_name,
    w.warrant_id,
    w.case_number,
    w.court,
    w.classification,
    w.committal_date,
    w.status,
    w.primaryoffence
   FROM (public.inmates i
     JOIN public.warrant w ON (((i.inmate_id)::text = (w.inmate_id)::text)));


--
-- Name: inmateproperty; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.inmateproperty (
    property_id integer NOT NULL,
    station character varying(60),
    description text NOT NULL,
    inmate_id character varying(40) NOT NULL
);


--
-- Name: inmateproperty_property_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.inmateproperty_property_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: inmateproperty_property_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.inmateproperty_property_id_seq OWNED BY public.inmateproperty.property_id;


--
-- Name: jp; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.jp (
    jpid integer NOT NULL,
    jpname character varying(40) NOT NULL,
    district character varying(40) NOT NULL
);


--
-- Name: jp_jpid_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.jp_jpid_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: jp_jpid_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.jp_jpid_seq OWNED BY public.jp.jpid;


--
-- Name: linkid; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.linkid (
    link_id integer NOT NULL,
    first_link character varying(40) NOT NULL,
    second_link character varying(40) NOT NULL
);


--
-- Name: linkid_link_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.linkid_link_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: linkid_link_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.linkid_link_id_seq OWNED BY public.linkid.link_id;


--
-- Name: lookup_affiliate_images; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_affiliate_images (
    images_id integer NOT NULL,
    links character varying(100),
    affiliate_id integer
);


--
-- Name: lookup_affiliate_images_images_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_affiliate_images_images_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_affiliate_images_images_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_affiliate_images_images_id_seq OWNED BY public.lookup_affiliate_images.images_id;


--
-- Name: lookup_affiliate_relation; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_affiliate_relation (
    relation_id integer NOT NULL,
    relation character varying(100)
);


--
-- Name: lookup_affiliate_relation_relation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_affiliate_relation_relation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_affiliate_relation_relation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_affiliate_relation_relation_id_seq OWNED BY public.lookup_affiliate_relation.relation_id;


--
-- Name: lookup_aquaintance_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_aquaintance_types (
    aq_type_id integer NOT NULL,
    aquaintance_type character varying(40)
);


--
-- Name: lookup_aquaintance_types_aq_type_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_aquaintance_types_aq_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_aquaintance_types_aq_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_aquaintance_types_aq_type_id_seq OWNED BY public.lookup_aquaintance_types.aq_type_id;


--
-- Name: lookup_bailtype; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_bailtype (
    bailtype_id integer NOT NULL,
    bailtype character varying(80)
);


--
-- Name: lookup_bailtype_bailtype_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_bailtype_bailtype_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_bailtype_bailtype_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_bailtype_bailtype_id_seq OWNED BY public.lookup_bailtype.bailtype_id;


--
-- Name: lookup_bodybuild; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_bodybuild (
    bodybuild_id integer NOT NULL,
    build character varying(40)
);


--
-- Name: lookup_bodybuild_bodybuild_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_bodybuild_bodybuild_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_bodybuild_bodybuild_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_bodybuild_bodybuild_id_seq OWNED BY public.lookup_bodybuild.bodybuild_id;


--
-- Name: lookup_chin; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_chin (
    chin_id integer NOT NULL,
    chin character varying(40)
);


--
-- Name: lookup_chin_chin_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_chin_chin_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_chin_chin_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_chin_chin_id_seq OWNED BY public.lookup_chin.chin_id;


--
-- Name: lookup_cities; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_cities (
    city_id integer NOT NULL,
    city character varying(40),
    regional_cooperation character varying(40)
);


--
-- Name: lookup_cities_city_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_cities_city_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_cities_city_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_cities_city_id_seq OWNED BY public.lookup_cities.city_id;


--
-- Name: lookup_classifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_classifications (
    classification_id integer NOT NULL,
    classification character varying(40),
    base_classification character varying(10) NOT NULL,
    classification_rank integer NOT NULL
);


--
-- Name: lookup_classifications_classification_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_classifications_classification_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_classifications_classification_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_classifications_classification_id_seq OWNED BY public.lookup_classifications.classification_id;


--
-- Name: lookup_complexions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_complexions (
    complexion_id integer NOT NULL,
    complexion character varying(20)
);


--
-- Name: lookup_complexions_complexion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_complexions_complexion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_complexions_complexion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_complexions_complexion_id_seq OWNED BY public.lookup_complexions.complexion_id;


--
-- Name: lookup_countries; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_countries (
    country_id integer NOT NULL,
    country_code character varying(2),
    country character varying(100)
);


--
-- Name: lookup_countries_country_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_countries_country_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_countries_country_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_countries_country_id_seq OWNED BY public.lookup_countries.country_id;


--
-- Name: lookup_course_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_course_types (
    id integer NOT NULL,
    acronym character varying(20) NOT NULL,
    fullname character varying(60) NOT NULL
);


--
-- Name: lookup_course_types_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_course_types_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_course_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_course_types_id_seq OWNED BY public.lookup_course_types.id;


--
-- Name: lookup_courtdocuments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_courtdocuments (
    document_id integer NOT NULL,
    document character varying(40)
);


--
-- Name: lookup_courtdocuments_document_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_courtdocuments_document_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_courtdocuments_document_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_courtdocuments_document_id_seq OWNED BY public.lookup_courtdocuments.document_id;


--
-- Name: lookup_courtorders; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_courtorders (
    court_order_id integer NOT NULL,
    court_order character varying(150)
);


--
-- Name: lookup_courtorders_court_order_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_courtorders_court_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_courtorders_court_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_courtorders_court_order_id_seq OWNED BY public.lookup_courtorders.court_order_id;


--
-- Name: lookup_courts; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_courts (
    court_id integer NOT NULL,
    court_name character varying(40)
);


--
-- Name: lookup_courts_court_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_courts_court_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_courts_court_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_courts_court_id_seq OWNED BY public.lookup_courts.court_id;


--
-- Name: lookup_death_causes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_death_causes (
    death_causes_id integer NOT NULL,
    cause character varying(100)
);


--
-- Name: lookup_death_causes_death_causes_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_death_causes_death_causes_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_death_causes_death_causes_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_death_causes_death_causes_id_seq OWNED BY public.lookup_death_causes.death_causes_id;


--
-- Name: lookup_deformitiesoramputations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_deformitiesoramputations (
    deformitiesoramputation_id integer NOT NULL,
    deformitiesoramputations character varying(40)
);


--
-- Name: lookup_deformitiesoramputations_deformitiesoramputation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_deformitiesoramputations_deformitiesoramputation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_deformitiesoramputations_deformitiesoramputation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_deformitiesoramputations_deformitiesoramputation_id_seq OWNED BY public.lookup_deformitiesoramputations.deformitiesoramputation_id;


--
-- Name: lookup_diet_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_diet_types (
    id integer NOT NULL,
    diet character varying(60) NOT NULL
);


--
-- Name: lookup_diet_types_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_diet_types_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_diet_types_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_diet_types_id_seq OWNED BY public.lookup_diet_types.id;


--
-- Name: lookup_discharged_reasons; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_discharged_reasons (
    discharge_reason_id integer NOT NULL,
    reason character varying(150)
);


--
-- Name: lookup_discharged_reasons_discharge_reason_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_discharged_reasons_discharge_reason_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_discharged_reasons_discharge_reason_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_discharged_reasons_discharge_reason_id_seq OWNED BY public.lookup_discharged_reasons.discharge_reason_id;


--
-- Name: lookup_divisions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_divisions (
    division_id integer NOT NULL,
    division_name character varying(20) NOT NULL,
    station_id integer,
    remarks character varying(100) NOT NULL
);


--
-- Name: lookup_divisions_division_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_divisions_division_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_divisions_division_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_divisions_division_id_seq OWNED BY public.lookup_divisions.division_id;


--
-- Name: lookup_doctor_and_institutions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_doctor_and_institutions (
    id integer NOT NULL,
    doctor_or_institution character varying(100)
);


--
-- Name: lookup_doctor_and_institutions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_doctor_and_institutions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_doctor_and_institutions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_doctor_and_institutions_id_seq OWNED BY public.lookup_doctor_and_institutions.id;


--
-- Name: lookup_ears; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_ears (
    ear_id integer NOT NULL,
    ears character varying(40)
);


--
-- Name: lookup_ears_ear_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_ears_ear_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_ears_ear_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_ears_ear_id_seq OWNED BY public.lookup_ears.ear_id;


--
-- Name: lookup_embassy; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_embassy (
    embassy_id integer NOT NULL,
    embassy character varying(80)
);


--
-- Name: lookup_embassy_embassy_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_embassy_embassy_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_embassy_embassy_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_embassy_embassy_id_seq OWNED BY public.lookup_embassy.embassy_id;


--
-- Name: lookup_externalinstitutions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_externalinstitutions (
    external_institution_id integer NOT NULL,
    institution character varying(60),
    address character varying(100) NOT NULL,
    phone character varying(10) NOT NULL,
    inst_type character varying(40) NOT NULL,
    region character varying(255) NOT NULL
);


--
-- Name: lookup_externalinstitutions_external_institution_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_externalinstitutions_external_institution_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_externalinstitutions_external_institution_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_externalinstitutions_external_institution_id_seq OWNED BY public.lookup_externalinstitutions.external_institution_id;


--
-- Name: lookup_eyebrows; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_eyebrows (
    eyebrow_id integer NOT NULL,
    eyebrows character varying(40)
);


--
-- Name: lookup_eyebrows_eyebrow_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_eyebrows_eyebrow_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_eyebrows_eyebrow_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_eyebrows_eyebrow_id_seq OWNED BY public.lookup_eyebrows.eyebrow_id;


--
-- Name: lookup_eyecolours; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_eyecolours (
    eyecolour_id integer NOT NULL,
    eyecolour character varying(20)
);


--
-- Name: lookup_eyecolours_eyecolour_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_eyecolours_eyecolour_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_eyecolours_eyecolour_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_eyecolours_eyecolour_id_seq OWNED BY public.lookup_eyecolours.eyecolour_id;


--
-- Name: lookup_eyedefects; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_eyedefects (
    eyedefect_id integer NOT NULL,
    eyedefects character varying(40)
);


--
-- Name: lookup_eyedefects_eyedefect_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_eyedefects_eyedefect_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_eyedefects_eyedefect_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_eyedefects_eyedefect_id_seq OWNED BY public.lookup_eyedefects.eyedefect_id;


--
-- Name: lookup_faceshape; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_faceshape (
    faceshape_id integer NOT NULL,
    faceshape character varying(40)
);


--
-- Name: lookup_faceshape_faceshape_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_faceshape_faceshape_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_faceshape_faceshape_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_faceshape_faceshape_id_seq OWNED BY public.lookup_faceshape.faceshape_id;


--
-- Name: lookup_facialhair; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_facialhair (
    facialhair_id integer NOT NULL,
    facialhair character varying(40)
);


--
-- Name: lookup_facialhair_facialhair_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_facialhair_facialhair_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_facialhair_facialhair_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_facialhair_facialhair_id_seq OWNED BY public.lookup_facialhair.facialhair_id;


--
-- Name: lookup_facialhaircolours; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_facialhaircolours (
    facialhaircolour_id integer NOT NULL,
    facialhaircolour character varying(20)
);


--
-- Name: lookup_facialhaircolours_facialhaircolour_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_facialhaircolours_facialhaircolour_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_facialhaircolours_facialhaircolour_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_facialhaircolours_facialhaircolour_id_seq OWNED BY public.lookup_facialhaircolours.facialhaircolour_id;


--
-- Name: lookup_forehead; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_forehead (
    forehead_id integer NOT NULL,
    forehead character varying(40)
);


--
-- Name: lookup_forehead_forehead_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_forehead_forehead_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_forehead_forehead_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_forehead_forehead_id_seq OWNED BY public.lookup_forehead.forehead_id;


--
-- Name: lookup_formsofid; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_formsofid (
    card_id integer NOT NULL,
    id_card_type character varying(30)
);


--
-- Name: lookup_formsofid_card_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_formsofid_card_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_formsofid_card_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_formsofid_card_id_seq OWNED BY public.lookup_formsofid.card_id;


--
-- Name: lookup_haircolours; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_haircolours (
    haircolour_id integer NOT NULL,
    haircolour character varying(20)
);


--
-- Name: lookup_haircolours_haircolour_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_haircolours_haircolour_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_haircolours_haircolour_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_haircolours_haircolour_id_seq OWNED BY public.lookup_haircolours.haircolour_id;


--
-- Name: lookup_hairstyles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_hairstyles (
    hairstyle_id integer NOT NULL,
    hairstyle character varying(40)
);


--
-- Name: lookup_hairstyles_hairstyle_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_hairstyles_hairstyle_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_hairstyles_hairstyle_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_hairstyles_hairstyle_id_seq OWNED BY public.lookup_hairstyles.hairstyle_id;


--
-- Name: lookup_illnesses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_illnesses (
    id integer NOT NULL,
    illness character varying(60),
    communicable character varying(3),
    fatal character varying(3)
);


--
-- Name: lookup_illnesses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_illnesses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_illnesses_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_illnesses_id_seq OWNED BY public.lookup_illnesses.id;


--
-- Name: lookup_images; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_images (
    images_id integer NOT NULL,
    links character varying(200),
    inmate_id character varying(255) NOT NULL
);


--
-- Name: lookup_images_images_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_images_images_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_images_images_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_images_images_id_seq OWNED BY public.lookup_images.images_id;


--
-- Name: lookup_intake_stations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_intake_stations (
    intake_station_id integer NOT NULL,
    intake_station_name character varying(60),
    prison_type character varying(60) NOT NULL
);


--
-- Name: lookup_intake_stations_intake_station_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_intake_stations_intake_station_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_intake_stations_intake_station_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_intake_stations_intake_station_id_seq OWNED BY public.lookup_intake_stations.intake_station_id;


--
-- Name: lookup_mouth; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_mouth (
    mouth_id integer NOT NULL,
    mouth character varying(40)
);


--
-- Name: lookup_mouth_mouth_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_mouth_mouth_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_mouth_mouth_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_mouth_mouth_id_seq OWNED BY public.lookup_mouth.mouth_id;


--
-- Name: lookup_nose; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_nose (
    nose_id integer NOT NULL,
    nose character varying(40)
);


--
-- Name: lookup_nose_nose_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_nose_nose_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_nose_nose_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_nose_nose_id_seq OWNED BY public.lookup_nose.nose_id;


--
-- Name: lookup_occupations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_occupations (
    occupation_id integer NOT NULL,
    occupation character varying(60)
);


--
-- Name: lookup_occupations_occupation_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_occupations_occupation_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_occupations_occupation_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_occupations_occupation_id_seq OWNED BY public.lookup_occupations.occupation_id;


--
-- Name: lookup_offence_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_offence_categories (
    offenc_category_id integer NOT NULL,
    primary_or_secondary character varying(40)
);


--
-- Name: lookup_offence_categories_offenc_category_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_offence_categories_offenc_category_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_offence_categories_offenc_category_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_offence_categories_offenc_category_id_seq OWNED BY public.lookup_offence_categories.offenc_category_id;


--
-- Name: lookup_offences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_offences (
    offence_id integer NOT NULL,
    offence character varying(100)
);


--
-- Name: lookup_offences_offence_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_offences_offence_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_offences_offence_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_offences_offence_id_seq OWNED BY public.lookup_offences.offence_id;


--
-- Name: lookup_pecularmarks_or_habits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_pecularmarks_or_habits (
    habits_id integer NOT NULL,
    marks_or_habits character varying(40)
);


--
-- Name: lookup_pecularmarks_or_habits_habits_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_pecularmarks_or_habits_habits_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_pecularmarks_or_habits_habits_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_pecularmarks_or_habits_habits_id_seq OWNED BY public.lookup_pecularmarks_or_habits.habits_id;


--
-- Name: lookup_races; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_races (
    race_id integer NOT NULL,
    race character varying(20)
);


--
-- Name: lookup_races_race_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_races_race_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_races_race_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_races_race_id_seq OWNED BY public.lookup_races.race_id;


--
-- Name: lookup_religions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_religions (
    religion_id integer NOT NULL,
    religion character varying(40)
);


--
-- Name: lookup_religions_religion_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_religions_religion_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_religions_religion_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_religions_religion_id_seq OWNED BY public.lookup_religions.religion_id;


--
-- Name: lookup_scars; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_scars (
    scar_id integer NOT NULL,
    scars character varying(40)
);


--
-- Name: lookup_scars_scar_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_scars_scar_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_scars_scar_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_scars_scar_id_seq OWNED BY public.lookup_scars.scar_id;


--
-- Name: lookup_speech; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_speech (
    speech_id integer NOT NULL,
    speech character varying(40)
);


--
-- Name: lookup_speech_speech_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_speech_speech_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_speech_speech_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_speech_speech_id_seq OWNED BY public.lookup_speech.speech_id;


--
-- Name: lookup_stations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_stations (
    station_id integer NOT NULL,
    station_name character varying(60),
    prison_type character varying(60),
    intake_station character varying(3) NOT NULL,
    type_of_individuals_held character varying(25) NOT NULL
);


--
-- Name: lookup_stations_station_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_stations_station_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_stations_station_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_stations_station_id_seq OWNED BY public.lookup_stations.station_id;


--
-- Name: lookup_streets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_streets (
    street_id integer NOT NULL,
    street character varying(40)
);


--
-- Name: lookup_streets_street_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_streets_street_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_streets_street_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_streets_street_id_seq OWNED BY public.lookup_streets.street_id;


--
-- Name: lookup_subclassifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_subclassifications (
    sub_class_id integer NOT NULL,
    sub_class character varying(40)
);


--
-- Name: lookup_subclassifications_sub_class_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_subclassifications_sub_class_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_subclassifications_sub_class_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_subclassifications_sub_class_id_seq OWNED BY public.lookup_subclassifications.sub_class_id;


--
-- Name: lookup_tattoos; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_tattoos (
    tattoo_id integer NOT NULL,
    tattoos character varying(40)
);


--
-- Name: lookup_tattoos_tattoo_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_tattoos_tattoo_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_tattoos_tattoo_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_tattoos_tattoo_id_seq OWNED BY public.lookup_tattoos.tattoo_id;


--
-- Name: lookup_teeth; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_teeth (
    teeth_id integer NOT NULL,
    teeth character varying(40)
);


--
-- Name: lookup_teeth_teeth_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_teeth_teeth_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_teeth_teeth_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_teeth_teeth_id_seq OWNED BY public.lookup_teeth.teeth_id;


--
-- Name: lookup_towns; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_towns (
    town_id integer NOT NULL,
    community character varying(100),
    community_code character varying(20),
    region character varying(20),
    region_code character varying(10),
    latitude numeric(10,8),
    longtitude numeric(11,8)
);


--
-- Name: lookup_towns_town_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_towns_town_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_towns_town_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_towns_town_id_seq OWNED BY public.lookup_towns.town_id;


--
-- Name: lookup_training_institutions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_training_institutions (
    id integer NOT NULL,
    organisation character varying(100),
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE NOT NULL
);


--
-- Name: lookup_training_institutions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_training_institutions_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_training_institutions_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_training_institutions_id_seq OWNED BY public.lookup_training_institutions.id;


--
-- Name: lookup_training_programs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_training_programs (
    id integer NOT NULL,
    course character varying(100) NOT NULL,
    category character varying(20) NOT NULL
);


--
-- Name: lookup_training_programs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_training_programs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_training_programs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_training_programs_id_seq OWNED BY public.lookup_training_programs.id;


--
-- Name: lookup_visit_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.lookup_visit_types (
    visit_type_id integer NOT NULL,
    visit_type character varying(60)
);


--
-- Name: lookup_visit_types_visit_type_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.lookup_visit_types_visit_type_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: lookup_visit_types_visit_type_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.lookup_visit_types_visit_type_id_seq OWNED BY public.lookup_visit_types.visit_type_id;


--
-- Name: medical_complaints; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.medical_complaints (
    id integer NOT NULL,
    date_of_complaint date,
    complaint character varying(255),
    treatment character varying(150) NOT NULL,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE NOT NULL
);


--
-- Name: medical_complaints_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.medical_complaints_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: medical_complaints_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.medical_complaints_id_seq OWNED BY public.medical_complaints.id;


--
-- Name: medical_diagnosis; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.medical_diagnosis (
    id integer NOT NULL,
    date_of_diagnosis date,
    illness character varying(60),
    treatment character varying(150) NOT NULL,
    doctor_or_institution character varying(100),
    inmate_id character varying(40) NOT NULL,
    remarks text NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE NOT NULL
);


--
-- Name: medical_diagnosis_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.medical_diagnosis_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: medical_diagnosis_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.medical_diagnosis_id_seq OWNED BY public.medical_diagnosis.id;


--
-- Name: offences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.offences (
    offence_id integer NOT NULL,
    offence character varying(100) NOT NULL,
    offence_category character varying(10) NOT NULL,
    warrant_id integer NOT NULL
);


--
-- Name: offences_offence_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.offences_offence_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: offences_offence_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.offences_offence_id_seq OWNED BY public.offences.offence_id;


--
-- Name: programs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.programs (
    id integer NOT NULL,
    date_enrolled date,
    course integer NOT NULL,
    achievment character varying(20),
    instructor character varying(100),
    institution character varying(100) NOT NULL,
    remarks text,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE NOT NULL
);


--
-- Name: programs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.programs_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: programs_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.programs_id_seq OWNED BY public.programs.id;


--
-- Name: remandedcourtdates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.remandedcourtdates (
    remandedcourtdates_id integer NOT NULL,
    warrant_id integer NOT NULL,
    case_number character varying(255) NOT NULL,
    court character varying(100) NOT NULL,
    date_to_attend date,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: remandedcourtdates_remandedcourtdates_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.remandedcourtdates_remandedcourtdates_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: remandedcourtdates_remandedcourtdates_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.remandedcourtdates_remandedcourtdates_id_seq OWNED BY public.remandedcourtdates.remandedcourtdates_id;


--
-- Name: restricted_diets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.restricted_diets (
    id integer NOT NULL,
    diet character varying(60) NOT NULL,
    duration character varying(20) NOT NULL,
    start_date date NOT NULL,
    inmate_id character varying(40) NOT NULL,
    remarks character varying(150) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: restricted_diets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.restricted_diets_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: restricted_diets_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.restricted_diets_id_seq OWNED BY public.restricted_diets.id;


--
-- Name: secondaryoffence; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.secondaryoffence (
    secondary_offence_id integer NOT NULL,
    secondaryoffences character varying(100) NOT NULL,
    warrant_id integer
);


--
-- Name: secondaryoffence_secondary_offence_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.secondaryoffence_secondary_offence_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: secondaryoffence_secondary_offence_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.secondaryoffence_secondary_offence_id_seq OWNED BY public.secondaryoffence.secondary_offence_id;


--
-- Name: transferstoexternalinstitutions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.transferstoexternalinstitutions (
    transfer_id integer NOT NULL,
    institution character varying(60) NOT NULL,
    ins_section character varying(100) NOT NULL,
    date_transfered date,
    duration character varying(100) NOT NULL,
    returned character varying(100) NOT NULL,
    returndate date,
    remarks character varying(255) NOT NULL,
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: transferstoexternalinstitutions_transfer_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.transferstoexternalinstitutions_transfer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: transferstoexternalinstitutions_transfer_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.transferstoexternalinstitutions_transfer_id_seq OWNED BY public.transferstoexternalinstitutions.transfer_id;


--
-- Name: user_roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_roles (
    user_id bigint NOT NULL,
    roles character varying(50) NOT NULL,
    granted_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    username character varying(50) NOT NULL,
    password character varying(255) NOT NULL,
    email character varying(100),
    first_name character varying(50),
    last_name character varying(50),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    enabled boolean DEFAULT true,
    account_non_expired boolean DEFAULT true,
    account_non_locked boolean DEFAULT true,
    credentials_non_expired boolean DEFAULT true,
    last_login timestamp without time zone,
    role character varying(50) DEFAULT 'USER'::character varying,
    prison_id character varying(50),
    department character varying(100),
    badge_number character varying(50),
    rank character varying(50),
    account_status character varying(50) DEFAULT 'active'::character varying,
    department_id bigint,
    role_permissions character varying(10) DEFAULT 'r'::character varying
);


--
-- Name: user_roles_view; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.user_roles_view AS
 SELECT u.id,
    u.username,
    u.email,
    u.first_name,
    u.last_name,
    u.enabled,
    u.created_at,
    u.last_login,
    array_agg(ur.roles ORDER BY ur.roles) AS roles,
        CASE
            WHEN ('SUPER_ADMIN'::text = ANY ((array_agg(ur.roles))::text[])) THEN 'Super Admin'::text
            WHEN ('ADMIN'::text = ANY ((array_agg(ur.roles))::text[])) THEN 'Administrator'::text
            WHEN ('MANAGER'::text = ANY ((array_agg(ur.roles))::text[])) THEN 'Manager'::text
            WHEN ('SUPPORT'::text = ANY ((array_agg(ur.roles))::text[])) THEN 'Support Staff'::text
            WHEN ('AUDITOR'::text = ANY ((array_agg(ur.roles))::text[])) THEN 'Auditor'::text
            WHEN ('DEVELOPER'::text = ANY ((array_agg(ur.roles))::text[])) THEN 'Developer'::text
            WHEN ('USER'::text = ANY ((array_agg(ur.roles))::text[])) THEN 'Regular User'::text
            WHEN ('GUEST'::text = ANY ((array_agg(ur.roles))::text[])) THEN 'Guest'::text
            ELSE 'Unknown'::text
        END AS user_type
   FROM (public.users u
     LEFT JOIN public.user_roles ur ON ((u.id = ur.user_id)))
  GROUP BY u.id, u.username, u.email, u.first_name, u.last_name, u.enabled, u.created_at, u.last_login;


--
-- Name: users_backup; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users_backup (
    id bigint,
    username character varying(50),
    password character varying(255),
    email character varying(100),
    first_name character varying(50),
    last_name character varying(50),
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    enabled boolean,
    account_non_expired boolean,
    account_non_locked boolean,
    credentials_non_expired boolean,
    last_login timestamp without time zone,
    role character varying(50),
    prison_id character varying(50),
    department character varying(100),
    badge_number character varying(50),
    rank character varying(50),
    account_status character varying(50),
    role_id bigint,
    department_id bigint
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: users_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.users_id_seq OWNED BY public.users.id;


--
-- Name: visits; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.visits (
    visit_id integer NOT NULL,
    date_visited date,
    time_visited character varying(10) NOT NULL,
    time_out character varying(10) NOT NULL,
    national_id character varying(20) NOT NULL,
    national_id_type character varying(30) NOT NULL,
    visit_type character varying(15) NOT NULL,
    visitor_email character varying(100) NOT NULL,
    station character varying(60) NOT NULL,
    refused_visit boolean DEFAULT false NOT NULL,
    cancelled_visit boolean DEFAULT false NOT NULL,
    visit_notes character varying(255) NOT NULL,
    affiliate_id integer,
    inmate_id character varying(40),
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: visits_visit_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.visits_visit_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: visits_visit_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.visits_visit_id_seq OWNED BY public.visits.visit_id;


--
-- Name: warrant_warrant_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.warrant_warrant_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: warrant_warrant_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.warrant_warrant_id_seq OWNED BY public.warrant.warrant_id;


--
-- Name: welfare; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.welfare (
    welfare_id integer NOT NULL,
    type_of_report character varying(255) NOT NULL,
    filename character varying(255) NOT NULL,
    file_path character varying(255) NOT NULL,
    inmate_id character varying(40) NOT NULL,
    author character varying(255) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE NOT NULL
);


--
-- Name: welfare_welfare_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.welfare_welfare_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: welfare_welfare_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.welfare_welfare_id_seq OWNED BY public.welfare.welfare_id;


--
-- Name: writandnotes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.writandnotes (
    court_order_id integer NOT NULL,
    date_received date,
    date_to_attend date,
    court character varying(255) NOT NULL,
    document character varying(255) NOT NULL,
    courtorder character varying(255) NOT NULL,
    case_number character varying(255) NOT NULL,
    inmate_id character varying(40) NOT NULL,
    remarks text NOT NULL,
    status character varying(255),
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: writandnotes_court_order_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.writandnotes_court_order_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: writandnotes_court_order_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.writandnotes_court_order_id_seq OWNED BY public.writandnotes.court_order_id;


--
-- Name: writandnotescourtdates; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.writandnotescourtdates (
    writandnotescourtdates_id integer NOT NULL,
    writ_id integer NOT NULL,
    date_received date,
    date_to_attend date,
    remarks character varying(255),
    inmate_id character varying(40) NOT NULL,
    author character varying(20) NOT NULL,
    entry_date date DEFAULT CURRENT_DATE
);


--
-- Name: writandnotescourtdates_writandnotescourtdates_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.writandnotescourtdates_writandnotescourtdates_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: writandnotescourtdates_writandnotescourtdates_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.writandnotescourtdates_writandnotescourtdates_id_seq OWNED BY public.writandnotescourtdates.writandnotescourtdates_id;


--
-- Name: addresses address_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses ALTER COLUMN address_id SET DEFAULT nextval('public.addresses_address_id_seq'::regclass);


--
-- Name: adjudication_and_reports id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.adjudication_and_reports ALTER COLUMN id SET DEFAULT nextval('public.adjudication_and_reports_id_seq'::regclass);


--
-- Name: affiliate_address affiliate_address_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliate_address ALTER COLUMN affiliate_address_id SET DEFAULT nextval('public.affiliate_address_affiliate_address_id_seq'::regclass);


--
-- Name: affiliates affiliates_pk; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliates ALTER COLUMN affiliates_pk SET DEFAULT nextval('public.affiliates_affiliates_pk_seq'::regclass);


--
-- Name: affiliates_id_cards id_card_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliates_id_cards ALTER COLUMN id_card_id SET DEFAULT nextval('public.affiliates_id_cards_id_card_id_seq'::regclass);


--
-- Name: aliases alias_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aliases ALTER COLUMN alias_id SET DEFAULT nextval('public.aliases_alias_id_seq'::regclass);


--
-- Name: allocations allocation_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allocations ALTER COLUMN allocation_id SET DEFAULT nextval('public.allocations_allocation_id_seq'::regclass);


--
-- Name: appeal appeal_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appeal ALTER COLUMN appeal_id SET DEFAULT nextval('public.appeal_appeal_id_seq'::regclass);


--
-- Name: assessment assess_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment ALTER COLUMN assess_id SET DEFAULT nextval('public.assessment_assess_id_seq'::regclass);


--
-- Name: auditdelete delete_log_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditdelete ALTER COLUMN delete_log_id SET DEFAULT nextval('public.auditdelete_delete_log_id_seq'::regclass);


--
-- Name: auditinserts insert_log_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditinserts ALTER COLUMN insert_log_id SET DEFAULT nextval('public.auditinserts_insert_log_id_seq'::regclass);


--
-- Name: auditlogin log_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditlogin ALTER COLUMN log_id SET DEFAULT nextval('public.auditlogin_log_id_seq'::regclass);


--
-- Name: auditupdates update_log_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditupdates ALTER COLUMN update_log_id SET DEFAULT nextval('public.auditupdates_update_log_id_seq'::regclass);


--
-- Name: bail bailed_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bail ALTER COLUMN bailed_id SET DEFAULT nextval('public.bail_bailed_id_seq'::regclass);


--
-- Name: courtorderdischarge courtorder_discharged_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courtorderdischarge ALTER COLUMN courtorder_discharged_id SET DEFAULT nextval('public.courtorderdischarge_courtorder_discharged_id_seq'::regclass);


--
-- Name: deaths death_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deaths ALTER COLUMN death_id SET DEFAULT nextval('public.deaths_death_id_seq'::regclass);


--
-- Name: departments id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments ALTER COLUMN id SET DEFAULT nextval('public.departments_id_seq'::regclass);


--
-- Name: descriptive descriptive_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.descriptive ALTER COLUMN descriptive_id SET DEFAULT nextval('public.descriptive_descriptive_id_seq'::regclass);


--
-- Name: discharge discharged_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discharge ALTER COLUMN discharged_id SET DEFAULT nextval('public.discharge_discharged_id_seq'::regclass);


--
-- Name: inmate_distinguishing_marks mark_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inmate_distinguishing_marks ALTER COLUMN mark_id SET DEFAULT nextval('public.inmate_distinguishing_marks_mark_id_seq'::regclass);


--
-- Name: inmateproperty property_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inmateproperty ALTER COLUMN property_id SET DEFAULT nextval('public.inmateproperty_property_id_seq'::regclass);


--
-- Name: jp jpid; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jp ALTER COLUMN jpid SET DEFAULT nextval('public.jp_jpid_seq'::regclass);


--
-- Name: linkid link_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.linkid ALTER COLUMN link_id SET DEFAULT nextval('public.linkid_link_id_seq'::regclass);


--
-- Name: lookup_affiliate_images images_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_affiliate_images ALTER COLUMN images_id SET DEFAULT nextval('public.lookup_affiliate_images_images_id_seq'::regclass);


--
-- Name: lookup_affiliate_relation relation_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_affiliate_relation ALTER COLUMN relation_id SET DEFAULT nextval('public.lookup_affiliate_relation_relation_id_seq'::regclass);


--
-- Name: lookup_aquaintance_types aq_type_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_aquaintance_types ALTER COLUMN aq_type_id SET DEFAULT nextval('public.lookup_aquaintance_types_aq_type_id_seq'::regclass);


--
-- Name: lookup_bailtype bailtype_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_bailtype ALTER COLUMN bailtype_id SET DEFAULT nextval('public.lookup_bailtype_bailtype_id_seq'::regclass);


--
-- Name: lookup_bodybuild bodybuild_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_bodybuild ALTER COLUMN bodybuild_id SET DEFAULT nextval('public.lookup_bodybuild_bodybuild_id_seq'::regclass);


--
-- Name: lookup_chin chin_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_chin ALTER COLUMN chin_id SET DEFAULT nextval('public.lookup_chin_chin_id_seq'::regclass);


--
-- Name: lookup_cities city_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_cities ALTER COLUMN city_id SET DEFAULT nextval('public.lookup_cities_city_id_seq'::regclass);


--
-- Name: lookup_classifications classification_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_classifications ALTER COLUMN classification_id SET DEFAULT nextval('public.lookup_classifications_classification_id_seq'::regclass);


--
-- Name: lookup_complexions complexion_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_complexions ALTER COLUMN complexion_id SET DEFAULT nextval('public.lookup_complexions_complexion_id_seq'::regclass);


--
-- Name: lookup_countries country_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_countries ALTER COLUMN country_id SET DEFAULT nextval('public.lookup_countries_country_id_seq'::regclass);


--
-- Name: lookup_course_types id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_course_types ALTER COLUMN id SET DEFAULT nextval('public.lookup_course_types_id_seq'::regclass);


--
-- Name: lookup_courtdocuments document_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_courtdocuments ALTER COLUMN document_id SET DEFAULT nextval('public.lookup_courtdocuments_document_id_seq'::regclass);


--
-- Name: lookup_courtorders court_order_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_courtorders ALTER COLUMN court_order_id SET DEFAULT nextval('public.lookup_courtorders_court_order_id_seq'::regclass);


--
-- Name: lookup_courts court_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_courts ALTER COLUMN court_id SET DEFAULT nextval('public.lookup_courts_court_id_seq'::regclass);


--
-- Name: lookup_death_causes death_causes_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_death_causes ALTER COLUMN death_causes_id SET DEFAULT nextval('public.lookup_death_causes_death_causes_id_seq'::regclass);


--
-- Name: lookup_deformitiesoramputations deformitiesoramputation_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_deformitiesoramputations ALTER COLUMN deformitiesoramputation_id SET DEFAULT nextval('public.lookup_deformitiesoramputations_deformitiesoramputation_id_seq'::regclass);


--
-- Name: lookup_diet_types id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_diet_types ALTER COLUMN id SET DEFAULT nextval('public.lookup_diet_types_id_seq'::regclass);


--
-- Name: lookup_discharged_reasons discharge_reason_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_discharged_reasons ALTER COLUMN discharge_reason_id SET DEFAULT nextval('public.lookup_discharged_reasons_discharge_reason_id_seq'::regclass);


--
-- Name: lookup_divisions division_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_divisions ALTER COLUMN division_id SET DEFAULT nextval('public.lookup_divisions_division_id_seq'::regclass);


--
-- Name: lookup_doctor_and_institutions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_doctor_and_institutions ALTER COLUMN id SET DEFAULT nextval('public.lookup_doctor_and_institutions_id_seq'::regclass);


--
-- Name: lookup_ears ear_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_ears ALTER COLUMN ear_id SET DEFAULT nextval('public.lookup_ears_ear_id_seq'::regclass);


--
-- Name: lookup_embassy embassy_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_embassy ALTER COLUMN embassy_id SET DEFAULT nextval('public.lookup_embassy_embassy_id_seq'::regclass);


--
-- Name: lookup_externalinstitutions external_institution_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_externalinstitutions ALTER COLUMN external_institution_id SET DEFAULT nextval('public.lookup_externalinstitutions_external_institution_id_seq'::regclass);


--
-- Name: lookup_eyebrows eyebrow_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_eyebrows ALTER COLUMN eyebrow_id SET DEFAULT nextval('public.lookup_eyebrows_eyebrow_id_seq'::regclass);


--
-- Name: lookup_eyecolours eyecolour_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_eyecolours ALTER COLUMN eyecolour_id SET DEFAULT nextval('public.lookup_eyecolours_eyecolour_id_seq'::regclass);


--
-- Name: lookup_eyedefects eyedefect_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_eyedefects ALTER COLUMN eyedefect_id SET DEFAULT nextval('public.lookup_eyedefects_eyedefect_id_seq'::regclass);


--
-- Name: lookup_faceshape faceshape_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_faceshape ALTER COLUMN faceshape_id SET DEFAULT nextval('public.lookup_faceshape_faceshape_id_seq'::regclass);


--
-- Name: lookup_facialhair facialhair_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_facialhair ALTER COLUMN facialhair_id SET DEFAULT nextval('public.lookup_facialhair_facialhair_id_seq'::regclass);


--
-- Name: lookup_facialhaircolours facialhaircolour_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_facialhaircolours ALTER COLUMN facialhaircolour_id SET DEFAULT nextval('public.lookup_facialhaircolours_facialhaircolour_id_seq'::regclass);


--
-- Name: lookup_forehead forehead_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_forehead ALTER COLUMN forehead_id SET DEFAULT nextval('public.lookup_forehead_forehead_id_seq'::regclass);


--
-- Name: lookup_formsofid card_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_formsofid ALTER COLUMN card_id SET DEFAULT nextval('public.lookup_formsofid_card_id_seq'::regclass);


--
-- Name: lookup_haircolours haircolour_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_haircolours ALTER COLUMN haircolour_id SET DEFAULT nextval('public.lookup_haircolours_haircolour_id_seq'::regclass);


--
-- Name: lookup_hairstyles hairstyle_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_hairstyles ALTER COLUMN hairstyle_id SET DEFAULT nextval('public.lookup_hairstyles_hairstyle_id_seq'::regclass);


--
-- Name: lookup_illnesses id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_illnesses ALTER COLUMN id SET DEFAULT nextval('public.lookup_illnesses_id_seq'::regclass);


--
-- Name: lookup_images images_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_images ALTER COLUMN images_id SET DEFAULT nextval('public.lookup_images_images_id_seq'::regclass);


--
-- Name: lookup_intake_stations intake_station_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_intake_stations ALTER COLUMN intake_station_id SET DEFAULT nextval('public.lookup_intake_stations_intake_station_id_seq'::regclass);


--
-- Name: lookup_mouth mouth_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_mouth ALTER COLUMN mouth_id SET DEFAULT nextval('public.lookup_mouth_mouth_id_seq'::regclass);


--
-- Name: lookup_nose nose_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_nose ALTER COLUMN nose_id SET DEFAULT nextval('public.lookup_nose_nose_id_seq'::regclass);


--
-- Name: lookup_occupations occupation_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_occupations ALTER COLUMN occupation_id SET DEFAULT nextval('public.lookup_occupations_occupation_id_seq'::regclass);


--
-- Name: lookup_offence_categories offenc_category_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_offence_categories ALTER COLUMN offenc_category_id SET DEFAULT nextval('public.lookup_offence_categories_offenc_category_id_seq'::regclass);


--
-- Name: lookup_offences offence_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_offences ALTER COLUMN offence_id SET DEFAULT nextval('public.lookup_offences_offence_id_seq'::regclass);


--
-- Name: lookup_pecularmarks_or_habits habits_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_pecularmarks_or_habits ALTER COLUMN habits_id SET DEFAULT nextval('public.lookup_pecularmarks_or_habits_habits_id_seq'::regclass);


--
-- Name: lookup_races race_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_races ALTER COLUMN race_id SET DEFAULT nextval('public.lookup_races_race_id_seq'::regclass);


--
-- Name: lookup_religions religion_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_religions ALTER COLUMN religion_id SET DEFAULT nextval('public.lookup_religions_religion_id_seq'::regclass);


--
-- Name: lookup_scars scar_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_scars ALTER COLUMN scar_id SET DEFAULT nextval('public.lookup_scars_scar_id_seq'::regclass);


--
-- Name: lookup_speech speech_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_speech ALTER COLUMN speech_id SET DEFAULT nextval('public.lookup_speech_speech_id_seq'::regclass);


--
-- Name: lookup_stations station_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_stations ALTER COLUMN station_id SET DEFAULT nextval('public.lookup_stations_station_id_seq'::regclass);


--
-- Name: lookup_streets street_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_streets ALTER COLUMN street_id SET DEFAULT nextval('public.lookup_streets_street_id_seq'::regclass);


--
-- Name: lookup_subclassifications sub_class_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_subclassifications ALTER COLUMN sub_class_id SET DEFAULT nextval('public.lookup_subclassifications_sub_class_id_seq'::regclass);


--
-- Name: lookup_tattoos tattoo_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_tattoos ALTER COLUMN tattoo_id SET DEFAULT nextval('public.lookup_tattoos_tattoo_id_seq'::regclass);


--
-- Name: lookup_teeth teeth_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_teeth ALTER COLUMN teeth_id SET DEFAULT nextval('public.lookup_teeth_teeth_id_seq'::regclass);


--
-- Name: lookup_towns town_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_towns ALTER COLUMN town_id SET DEFAULT nextval('public.lookup_towns_town_id_seq'::regclass);


--
-- Name: lookup_training_institutions id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_training_institutions ALTER COLUMN id SET DEFAULT nextval('public.lookup_training_institutions_id_seq'::regclass);


--
-- Name: lookup_training_programs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_training_programs ALTER COLUMN id SET DEFAULT nextval('public.lookup_training_programs_id_seq'::regclass);


--
-- Name: lookup_visit_types visit_type_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_visit_types ALTER COLUMN visit_type_id SET DEFAULT nextval('public.lookup_visit_types_visit_type_id_seq'::regclass);


--
-- Name: medical_complaints id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medical_complaints ALTER COLUMN id SET DEFAULT nextval('public.medical_complaints_id_seq'::regclass);


--
-- Name: medical_diagnosis id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medical_diagnosis ALTER COLUMN id SET DEFAULT nextval('public.medical_diagnosis_id_seq'::regclass);


--
-- Name: offences offence_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.offences ALTER COLUMN offence_id SET DEFAULT nextval('public.offences_offence_id_seq'::regclass);


--
-- Name: programs id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.programs ALTER COLUMN id SET DEFAULT nextval('public.programs_id_seq'::regclass);


--
-- Name: remandedcourtdates remandedcourtdates_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.remandedcourtdates ALTER COLUMN remandedcourtdates_id SET DEFAULT nextval('public.remandedcourtdates_remandedcourtdates_id_seq'::regclass);


--
-- Name: restricted_diets id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.restricted_diets ALTER COLUMN id SET DEFAULT nextval('public.restricted_diets_id_seq'::regclass);


--
-- Name: secondaryoffence secondary_offence_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.secondaryoffence ALTER COLUMN secondary_offence_id SET DEFAULT nextval('public.secondaryoffence_secondary_offence_id_seq'::regclass);


--
-- Name: transferstoexternalinstitutions transfer_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transferstoexternalinstitutions ALTER COLUMN transfer_id SET DEFAULT nextval('public.transferstoexternalinstitutions_transfer_id_seq'::regclass);


--
-- Name: users id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users ALTER COLUMN id SET DEFAULT nextval('public.users_id_seq'::regclass);


--
-- Name: visits visit_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits ALTER COLUMN visit_id SET DEFAULT nextval('public.visits_visit_id_seq'::regclass);


--
-- Name: warrant warrant_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.warrant ALTER COLUMN warrant_id SET DEFAULT nextval('public.warrant_warrant_id_seq'::regclass);


--
-- Name: welfare welfare_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.welfare ALTER COLUMN welfare_id SET DEFAULT nextval('public.welfare_welfare_id_seq'::regclass);


--
-- Name: writandnotes court_order_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.writandnotes ALTER COLUMN court_order_id SET DEFAULT nextval('public.writandnotes_court_order_id_seq'::regclass);


--
-- Name: writandnotescourtdates writandnotescourtdates_id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.writandnotescourtdates ALTER COLUMN writandnotescourtdates_id SET DEFAULT nextval('public.writandnotescourtdates_writandnotescourtdates_id_seq'::regclass);


--
-- Name: addresses addresses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT addresses_pkey PRIMARY KEY (address_id);


--
-- Name: adjudication_and_reports adjudication_and_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.adjudication_and_reports
    ADD CONSTRAINT adjudication_and_reports_pkey PRIMARY KEY (id);


--
-- Name: affiliate_address affiliate_address_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliate_address
    ADD CONSTRAINT affiliate_address_pkey PRIMARY KEY (affiliate_address_id);


--
-- Name: affiliates_id_cards affiliates_id_cards_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliates_id_cards
    ADD CONSTRAINT affiliates_id_cards_key UNIQUE (id_number, id_type, affiliates_id);


--
-- Name: affiliates_id_cards affiliates_id_cards_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliates_id_cards
    ADD CONSTRAINT affiliates_id_cards_pkey PRIMARY KEY (id_card_id);


--
-- Name: affiliates affiliates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliates
    ADD CONSTRAINT affiliates_pkey PRIMARY KEY (affiliates_pk);


--
-- Name: aliases aliases_alias_inmate_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aliases
    ADD CONSTRAINT aliases_alias_inmate_key UNIQUE (alias, inmate_id);


--
-- Name: aliases aliases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aliases
    ADD CONSTRAINT aliases_pkey PRIMARY KEY (alias_id);


--
-- Name: allocations allocations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allocations
    ADD CONSTRAINT allocations_pkey PRIMARY KEY (allocation_id);


--
-- Name: appeal appeal_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appeal
    ADD CONSTRAINT appeal_pkey PRIMARY KEY (appeal_id);


--
-- Name: assessment assessment_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment
    ADD CONSTRAINT assessment_pkey PRIMARY KEY (assess_id);


--
-- Name: auditdelete auditdelete_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditdelete
    ADD CONSTRAINT auditdelete_pkey PRIMARY KEY (delete_log_id);


--
-- Name: auditinserts auditinserts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditinserts
    ADD CONSTRAINT auditinserts_pkey PRIMARY KEY (insert_log_id);


--
-- Name: auditlogin auditlogin_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditlogin
    ADD CONSTRAINT auditlogin_pkey PRIMARY KEY (log_id);


--
-- Name: auditupdates auditupdates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.auditupdates
    ADD CONSTRAINT auditupdates_pkey PRIMARY KEY (update_log_id);


--
-- Name: bail bail_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bail
    ADD CONSTRAINT bail_pkey PRIMARY KEY (bailed_id);


--
-- Name: courtorderdischarge courtorderdischarge_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courtorderdischarge
    ADD CONSTRAINT courtorderdischarge_pkey PRIMARY KEY (courtorder_discharged_id);


--
-- Name: deaths deaths_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deaths
    ADD CONSTRAINT deaths_pkey PRIMARY KEY (death_id);


--
-- Name: departments departments_code_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_code_key UNIQUE (code);


--
-- Name: departments departments_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_name_key UNIQUE (name);


--
-- Name: departments departments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.departments
    ADD CONSTRAINT departments_pkey PRIMARY KEY (id);


--
-- Name: descriptive descriptive_inmate_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.descriptive
    ADD CONSTRAINT descriptive_inmate_id_key UNIQUE (inmate_id);


--
-- Name: descriptive descriptive_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.descriptive
    ADD CONSTRAINT descriptive_pkey PRIMARY KEY (descriptive_id);


--
-- Name: discharge discharge_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discharge
    ADD CONSTRAINT discharge_pkey PRIMARY KEY (discharged_id);


--
-- Name: inmate_distinguishing_marks inmate_distinguishing_marks_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inmate_distinguishing_marks
    ADD CONSTRAINT inmate_distinguishing_marks_pkey PRIMARY KEY (mark_id);


--
-- Name: inmateproperty inmateproperty_inmate_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inmateproperty
    ADD CONSTRAINT inmateproperty_inmate_id_key UNIQUE (inmate_id);


--
-- Name: inmateproperty inmateproperty_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inmateproperty
    ADD CONSTRAINT inmateproperty_pkey PRIMARY KEY (property_id);


--
-- Name: inmates inmates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inmates
    ADD CONSTRAINT inmates_pkey PRIMARY KEY (inmate_id);


--
-- Name: jp jp_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.jp
    ADD CONSTRAINT jp_pkey PRIMARY KEY (jpid);


--
-- Name: linkid linkid_links_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.linkid
    ADD CONSTRAINT linkid_links_key UNIQUE (first_link, second_link);


--
-- Name: linkid linkid_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.linkid
    ADD CONSTRAINT linkid_pkey PRIMARY KEY (link_id);


--
-- Name: lookup_affiliate_images lookup_affiliate_images_links_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_affiliate_images
    ADD CONSTRAINT lookup_affiliate_images_links_key UNIQUE (links);


--
-- Name: lookup_affiliate_images lookup_affiliate_images_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_affiliate_images
    ADD CONSTRAINT lookup_affiliate_images_pkey PRIMARY KEY (images_id);


--
-- Name: lookup_affiliate_relation lookup_affiliate_relation_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_affiliate_relation
    ADD CONSTRAINT lookup_affiliate_relation_pkey PRIMARY KEY (relation_id);


--
-- Name: lookup_affiliate_relation lookup_affiliate_relation_relation_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_affiliate_relation
    ADD CONSTRAINT lookup_affiliate_relation_relation_key UNIQUE (relation);


--
-- Name: lookup_aquaintance_types lookup_aquaintance_types_aquaintance_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_aquaintance_types
    ADD CONSTRAINT lookup_aquaintance_types_aquaintance_type_key UNIQUE (aquaintance_type);


--
-- Name: lookup_aquaintance_types lookup_aquaintance_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_aquaintance_types
    ADD CONSTRAINT lookup_aquaintance_types_pkey PRIMARY KEY (aq_type_id);


--
-- Name: lookup_bailtype lookup_bailtype_bailtype_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_bailtype
    ADD CONSTRAINT lookup_bailtype_bailtype_key UNIQUE (bailtype);


--
-- Name: lookup_bailtype lookup_bailtype_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_bailtype
    ADD CONSTRAINT lookup_bailtype_pkey PRIMARY KEY (bailtype_id);


--
-- Name: lookup_bodybuild lookup_bodybuild_build_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_bodybuild
    ADD CONSTRAINT lookup_bodybuild_build_key UNIQUE (build);


--
-- Name: lookup_bodybuild lookup_bodybuild_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_bodybuild
    ADD CONSTRAINT lookup_bodybuild_pkey PRIMARY KEY (bodybuild_id);


--
-- Name: lookup_chin lookup_chin_chin_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_chin
    ADD CONSTRAINT lookup_chin_chin_key UNIQUE (chin);


--
-- Name: lookup_chin lookup_chin_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_chin
    ADD CONSTRAINT lookup_chin_pkey PRIMARY KEY (chin_id);


--
-- Name: lookup_cities lookup_cities_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_cities
    ADD CONSTRAINT lookup_cities_pkey PRIMARY KEY (city_id);


--
-- Name: lookup_classifications lookup_classifications_classification_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_classifications
    ADD CONSTRAINT lookup_classifications_classification_key UNIQUE (classification);


--
-- Name: lookup_classifications lookup_classifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_classifications
    ADD CONSTRAINT lookup_classifications_pkey PRIMARY KEY (classification_id);


--
-- Name: lookup_complexions lookup_complexions_complexion_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_complexions
    ADD CONSTRAINT lookup_complexions_complexion_key UNIQUE (complexion);


--
-- Name: lookup_complexions lookup_complexions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_complexions
    ADD CONSTRAINT lookup_complexions_pkey PRIMARY KEY (complexion_id);


--
-- Name: lookup_countries lookup_countries_country_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_countries
    ADD CONSTRAINT lookup_countries_country_key UNIQUE (country);


--
-- Name: lookup_countries lookup_countries_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_countries
    ADD CONSTRAINT lookup_countries_pkey PRIMARY KEY (country_id);


--
-- Name: lookup_course_types lookup_course_types_acronym_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_course_types
    ADD CONSTRAINT lookup_course_types_acronym_key UNIQUE (acronym);


--
-- Name: lookup_course_types lookup_course_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_course_types
    ADD CONSTRAINT lookup_course_types_pkey PRIMARY KEY (id);


--
-- Name: lookup_courtdocuments lookup_courtdocuments_document_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_courtdocuments
    ADD CONSTRAINT lookup_courtdocuments_document_key UNIQUE (document);


--
-- Name: lookup_courtdocuments lookup_courtdocuments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_courtdocuments
    ADD CONSTRAINT lookup_courtdocuments_pkey PRIMARY KEY (document_id);


--
-- Name: lookup_courtorders lookup_courtorders_court_order_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_courtorders
    ADD CONSTRAINT lookup_courtorders_court_order_key UNIQUE (court_order);


--
-- Name: lookup_courtorders lookup_courtorders_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_courtorders
    ADD CONSTRAINT lookup_courtorders_pkey PRIMARY KEY (court_order_id);


--
-- Name: lookup_courts lookup_courts_court_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_courts
    ADD CONSTRAINT lookup_courts_court_name_key UNIQUE (court_name);


--
-- Name: lookup_courts lookup_courts_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_courts
    ADD CONSTRAINT lookup_courts_pkey PRIMARY KEY (court_id);


--
-- Name: lookup_death_causes lookup_death_causes_cause_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_death_causes
    ADD CONSTRAINT lookup_death_causes_cause_key UNIQUE (cause);


--
-- Name: lookup_death_causes lookup_death_causes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_death_causes
    ADD CONSTRAINT lookup_death_causes_pkey PRIMARY KEY (death_causes_id);


--
-- Name: lookup_deformitiesoramputations lookup_deformitiesoramputations_deformitiesoramputations_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_deformitiesoramputations
    ADD CONSTRAINT lookup_deformitiesoramputations_deformitiesoramputations_key UNIQUE (deformitiesoramputations);


--
-- Name: lookup_deformitiesoramputations lookup_deformitiesoramputations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_deformitiesoramputations
    ADD CONSTRAINT lookup_deformitiesoramputations_pkey PRIMARY KEY (deformitiesoramputation_id);


--
-- Name: lookup_diet_types lookup_diet_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_diet_types
    ADD CONSTRAINT lookup_diet_types_pkey PRIMARY KEY (id);


--
-- Name: lookup_discharged_reasons lookup_discharged_reasons_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_discharged_reasons
    ADD CONSTRAINT lookup_discharged_reasons_pkey PRIMARY KEY (discharge_reason_id);


--
-- Name: lookup_discharged_reasons lookup_discharged_reasons_reason_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_discharged_reasons
    ADD CONSTRAINT lookup_discharged_reasons_reason_key UNIQUE (reason);


--
-- Name: lookup_divisions lookup_divisions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_divisions
    ADD CONSTRAINT lookup_divisions_pkey PRIMARY KEY (division_id);


--
-- Name: lookup_doctor_and_institutions lookup_doctor_and_institutions_doctor_or_institution_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_doctor_and_institutions
    ADD CONSTRAINT lookup_doctor_and_institutions_doctor_or_institution_key UNIQUE (doctor_or_institution);


--
-- Name: lookup_doctor_and_institutions lookup_doctor_and_institutions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_doctor_and_institutions
    ADD CONSTRAINT lookup_doctor_and_institutions_pkey PRIMARY KEY (id);


--
-- Name: lookup_ears lookup_ears_ears_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_ears
    ADD CONSTRAINT lookup_ears_ears_key UNIQUE (ears);


--
-- Name: lookup_ears lookup_ears_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_ears
    ADD CONSTRAINT lookup_ears_pkey PRIMARY KEY (ear_id);


--
-- Name: lookup_embassy lookup_embassy_embassy_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_embassy
    ADD CONSTRAINT lookup_embassy_embassy_key UNIQUE (embassy);


--
-- Name: lookup_embassy lookup_embassy_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_embassy
    ADD CONSTRAINT lookup_embassy_pkey PRIMARY KEY (embassy_id);


--
-- Name: lookup_externalinstitutions lookup_externalinstitutions_institution_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_externalinstitutions
    ADD CONSTRAINT lookup_externalinstitutions_institution_key UNIQUE (institution);


--
-- Name: lookup_externalinstitutions lookup_externalinstitutions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_externalinstitutions
    ADD CONSTRAINT lookup_externalinstitutions_pkey PRIMARY KEY (external_institution_id);


--
-- Name: lookup_eyebrows lookup_eyebrows_eyebrows_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_eyebrows
    ADD CONSTRAINT lookup_eyebrows_eyebrows_key UNIQUE (eyebrows);


--
-- Name: lookup_eyebrows lookup_eyebrows_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_eyebrows
    ADD CONSTRAINT lookup_eyebrows_pkey PRIMARY KEY (eyebrow_id);


--
-- Name: lookup_eyecolours lookup_eyecolours_eyecolour_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_eyecolours
    ADD CONSTRAINT lookup_eyecolours_eyecolour_key UNIQUE (eyecolour);


--
-- Name: lookup_eyecolours lookup_eyecolours_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_eyecolours
    ADD CONSTRAINT lookup_eyecolours_pkey PRIMARY KEY (eyecolour_id);


--
-- Name: lookup_eyedefects lookup_eyedefects_eyedefects_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_eyedefects
    ADD CONSTRAINT lookup_eyedefects_eyedefects_key UNIQUE (eyedefects);


--
-- Name: lookup_eyedefects lookup_eyedefects_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_eyedefects
    ADD CONSTRAINT lookup_eyedefects_pkey PRIMARY KEY (eyedefect_id);


--
-- Name: lookup_faceshape lookup_faceshape_faceshape_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_faceshape
    ADD CONSTRAINT lookup_faceshape_faceshape_key UNIQUE (faceshape);


--
-- Name: lookup_faceshape lookup_faceshape_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_faceshape
    ADD CONSTRAINT lookup_faceshape_pkey PRIMARY KEY (faceshape_id);


--
-- Name: lookup_facialhair lookup_facialhair_facialhair_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_facialhair
    ADD CONSTRAINT lookup_facialhair_facialhair_key UNIQUE (facialhair);


--
-- Name: lookup_facialhair lookup_facialhair_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_facialhair
    ADD CONSTRAINT lookup_facialhair_pkey PRIMARY KEY (facialhair_id);


--
-- Name: lookup_facialhaircolours lookup_facialhaircolours_facialhaircolour_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_facialhaircolours
    ADD CONSTRAINT lookup_facialhaircolours_facialhaircolour_key UNIQUE (facialhaircolour);


--
-- Name: lookup_facialhaircolours lookup_facialhaircolours_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_facialhaircolours
    ADD CONSTRAINT lookup_facialhaircolours_pkey PRIMARY KEY (facialhaircolour_id);


--
-- Name: lookup_forehead lookup_forehead_forehead_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_forehead
    ADD CONSTRAINT lookup_forehead_forehead_key UNIQUE (forehead);


--
-- Name: lookup_forehead lookup_forehead_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_forehead
    ADD CONSTRAINT lookup_forehead_pkey PRIMARY KEY (forehead_id);


--
-- Name: lookup_formsofid lookup_formsofid_id_card_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_formsofid
    ADD CONSTRAINT lookup_formsofid_id_card_type_key UNIQUE (id_card_type);


--
-- Name: lookup_formsofid lookup_formsofid_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_formsofid
    ADD CONSTRAINT lookup_formsofid_pkey PRIMARY KEY (card_id);


--
-- Name: lookup_haircolours lookup_haircolours_haircolour_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_haircolours
    ADD CONSTRAINT lookup_haircolours_haircolour_key UNIQUE (haircolour);


--
-- Name: lookup_haircolours lookup_haircolours_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_haircolours
    ADD CONSTRAINT lookup_haircolours_pkey PRIMARY KEY (haircolour_id);


--
-- Name: lookup_hairstyles lookup_hairstyles_hairstyle_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_hairstyles
    ADD CONSTRAINT lookup_hairstyles_hairstyle_key UNIQUE (hairstyle);


--
-- Name: lookup_hairstyles lookup_hairstyles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_hairstyles
    ADD CONSTRAINT lookup_hairstyles_pkey PRIMARY KEY (hairstyle_id);


--
-- Name: lookup_illnesses lookup_illnesses_illness_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_illnesses
    ADD CONSTRAINT lookup_illnesses_illness_key UNIQUE (illness);


--
-- Name: lookup_illnesses lookup_illnesses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_illnesses
    ADD CONSTRAINT lookup_illnesses_pkey PRIMARY KEY (id);


--
-- Name: lookup_images lookup_images_links_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_images
    ADD CONSTRAINT lookup_images_links_key UNIQUE (links);


--
-- Name: lookup_images lookup_images_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_images
    ADD CONSTRAINT lookup_images_pkey PRIMARY KEY (images_id);


--
-- Name: lookup_intake_stations lookup_intake_stations_intake_station_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_intake_stations
    ADD CONSTRAINT lookup_intake_stations_intake_station_name_key UNIQUE (intake_station_name);


--
-- Name: lookup_intake_stations lookup_intake_stations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_intake_stations
    ADD CONSTRAINT lookup_intake_stations_pkey PRIMARY KEY (intake_station_id);


--
-- Name: lookup_mouth lookup_mouth_mouth_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_mouth
    ADD CONSTRAINT lookup_mouth_mouth_key UNIQUE (mouth);


--
-- Name: lookup_mouth lookup_mouth_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_mouth
    ADD CONSTRAINT lookup_mouth_pkey PRIMARY KEY (mouth_id);


--
-- Name: lookup_nose lookup_nose_nose_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_nose
    ADD CONSTRAINT lookup_nose_nose_key UNIQUE (nose);


--
-- Name: lookup_nose lookup_nose_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_nose
    ADD CONSTRAINT lookup_nose_pkey PRIMARY KEY (nose_id);


--
-- Name: lookup_occupations lookup_occupations_occupation_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_occupations
    ADD CONSTRAINT lookup_occupations_occupation_key UNIQUE (occupation);


--
-- Name: lookup_occupations lookup_occupations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_occupations
    ADD CONSTRAINT lookup_occupations_pkey PRIMARY KEY (occupation_id);


--
-- Name: lookup_offence_categories lookup_offence_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_offence_categories
    ADD CONSTRAINT lookup_offence_categories_pkey PRIMARY KEY (offenc_category_id);


--
-- Name: lookup_offence_categories lookup_offence_categories_primary_or_secondary_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_offence_categories
    ADD CONSTRAINT lookup_offence_categories_primary_or_secondary_key UNIQUE (primary_or_secondary);


--
-- Name: lookup_offences lookup_offences_offence_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_offences
    ADD CONSTRAINT lookup_offences_offence_key UNIQUE (offence);


--
-- Name: lookup_offences lookup_offences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_offences
    ADD CONSTRAINT lookup_offences_pkey PRIMARY KEY (offence_id);


--
-- Name: lookup_pecularmarks_or_habits lookup_pecularmarks_or_habits_marks_or_habits_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_pecularmarks_or_habits
    ADD CONSTRAINT lookup_pecularmarks_or_habits_marks_or_habits_key UNIQUE (marks_or_habits);


--
-- Name: lookup_pecularmarks_or_habits lookup_pecularmarks_or_habits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_pecularmarks_or_habits
    ADD CONSTRAINT lookup_pecularmarks_or_habits_pkey PRIMARY KEY (habits_id);


--
-- Name: lookup_races lookup_races_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_races
    ADD CONSTRAINT lookup_races_pkey PRIMARY KEY (race_id);


--
-- Name: lookup_races lookup_races_race_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_races
    ADD CONSTRAINT lookup_races_race_key UNIQUE (race);


--
-- Name: lookup_religions lookup_religions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_religions
    ADD CONSTRAINT lookup_religions_pkey PRIMARY KEY (religion_id);


--
-- Name: lookup_religions lookup_religions_religion_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_religions
    ADD CONSTRAINT lookup_religions_religion_key UNIQUE (religion);


--
-- Name: lookup_scars lookup_scars_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_scars
    ADD CONSTRAINT lookup_scars_pkey PRIMARY KEY (scar_id);


--
-- Name: lookup_scars lookup_scars_scars_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_scars
    ADD CONSTRAINT lookup_scars_scars_key UNIQUE (scars);


--
-- Name: lookup_speech lookup_speech_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_speech
    ADD CONSTRAINT lookup_speech_pkey PRIMARY KEY (speech_id);


--
-- Name: lookup_speech lookup_speech_speech_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_speech
    ADD CONSTRAINT lookup_speech_speech_key UNIQUE (speech);


--
-- Name: lookup_stations lookup_stations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_stations
    ADD CONSTRAINT lookup_stations_pkey PRIMARY KEY (station_id);


--
-- Name: lookup_stations lookup_stations_station_name_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_stations
    ADD CONSTRAINT lookup_stations_station_name_key UNIQUE (station_name);


--
-- Name: lookup_streets lookup_streets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_streets
    ADD CONSTRAINT lookup_streets_pkey PRIMARY KEY (street_id);


--
-- Name: lookup_streets lookup_streets_street_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_streets
    ADD CONSTRAINT lookup_streets_street_key UNIQUE (street);


--
-- Name: lookup_subclassifications lookup_subclassifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_subclassifications
    ADD CONSTRAINT lookup_subclassifications_pkey PRIMARY KEY (sub_class_id);


--
-- Name: lookup_subclassifications lookup_subclassifications_sub_class_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_subclassifications
    ADD CONSTRAINT lookup_subclassifications_sub_class_key UNIQUE (sub_class);


--
-- Name: lookup_tattoos lookup_tattoos_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_tattoos
    ADD CONSTRAINT lookup_tattoos_pkey PRIMARY KEY (tattoo_id);


--
-- Name: lookup_tattoos lookup_tattoos_tattoos_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_tattoos
    ADD CONSTRAINT lookup_tattoos_tattoos_key UNIQUE (tattoos);


--
-- Name: lookup_teeth lookup_teeth_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_teeth
    ADD CONSTRAINT lookup_teeth_pkey PRIMARY KEY (teeth_id);


--
-- Name: lookup_teeth lookup_teeth_teeth_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_teeth
    ADD CONSTRAINT lookup_teeth_teeth_key UNIQUE (teeth);


--
-- Name: lookup_towns lookup_towns_community_region_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_towns
    ADD CONSTRAINT lookup_towns_community_region_key UNIQUE (community, region);


--
-- Name: lookup_towns lookup_towns_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_towns
    ADD CONSTRAINT lookup_towns_pkey PRIMARY KEY (town_id);


--
-- Name: lookup_training_institutions lookup_training_institutions_organisation_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_training_institutions
    ADD CONSTRAINT lookup_training_institutions_organisation_key UNIQUE (organisation);


--
-- Name: lookup_training_institutions lookup_training_institutions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_training_institutions
    ADD CONSTRAINT lookup_training_institutions_pkey PRIMARY KEY (id);


--
-- Name: lookup_training_programs lookup_training_programs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_training_programs
    ADD CONSTRAINT lookup_training_programs_pkey PRIMARY KEY (id);


--
-- Name: lookup_visit_types lookup_visit_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_visit_types
    ADD CONSTRAINT lookup_visit_types_pkey PRIMARY KEY (visit_type_id);


--
-- Name: lookup_visit_types lookup_visit_types_visit_type_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_visit_types
    ADD CONSTRAINT lookup_visit_types_visit_type_key UNIQUE (visit_type);


--
-- Name: medical_complaints medical_complaints_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medical_complaints
    ADD CONSTRAINT medical_complaints_pkey PRIMARY KEY (id);


--
-- Name: medical_diagnosis medical_diagnosis_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medical_diagnosis
    ADD CONSTRAINT medical_diagnosis_pkey PRIMARY KEY (id);


--
-- Name: offences offences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.offences
    ADD CONSTRAINT offences_pkey PRIMARY KEY (offence_id);


--
-- Name: programs programs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.programs
    ADD CONSTRAINT programs_pkey PRIMARY KEY (id);


--
-- Name: remandedcourtdates remandedcourtdates_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.remandedcourtdates
    ADD CONSTRAINT remandedcourtdates_key UNIQUE (inmate_id, warrant_id, date_to_attend);


--
-- Name: remandedcourtdates remandedcourtdates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.remandedcourtdates
    ADD CONSTRAINT remandedcourtdates_pkey PRIMARY KEY (remandedcourtdates_id);


--
-- Name: restricted_diets restricted_diets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.restricted_diets
    ADD CONSTRAINT restricted_diets_pkey PRIMARY KEY (id);


--
-- Name: secondaryoffence secondaryoffence_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.secondaryoffence
    ADD CONSTRAINT secondaryoffence_pkey PRIMARY KEY (secondary_offence_id);


--
-- Name: transferstoexternalinstitutions transfers_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transferstoexternalinstitutions
    ADD CONSTRAINT transfers_key UNIQUE (institution, date_transfered, inmate_id);


--
-- Name: transferstoexternalinstitutions transferstoexternalinstitutions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transferstoexternalinstitutions
    ADD CONSTRAINT transferstoexternalinstitutions_pkey PRIMARY KEY (transfer_id);


--
-- Name: user_roles user_roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_pkey PRIMARY KEY (user_id, roles);


--
-- Name: users users_email_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: users users_username_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_username_key UNIQUE (username);


--
-- Name: visits visits_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT visits_pkey PRIMARY KEY (visit_id);


--
-- Name: warrant warrant_inmate_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.warrant
    ADD CONSTRAINT warrant_inmate_unique UNIQUE (warrant_id, inmate_id);


--
-- Name: warrant warrant_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.warrant
    ADD CONSTRAINT warrant_pkey PRIMARY KEY (warrant_id);


--
-- Name: welfare welfare_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.welfare
    ADD CONSTRAINT welfare_pkey PRIMARY KEY (welfare_id);


--
-- Name: writandnotes writandnotes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.writandnotes
    ADD CONSTRAINT writandnotes_pkey PRIMARY KEY (court_order_id);


--
-- Name: writandnotescourtdates writandnotescourtdates_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.writandnotescourtdates
    ADD CONSTRAINT writandnotescourtdates_key UNIQUE (inmate_id, writ_id, date_to_attend);


--
-- Name: writandnotescourtdates writandnotescourtdates_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.writandnotescourtdates
    ADD CONSTRAINT writandnotescourtdates_pkey PRIMARY KEY (writandnotescourtdates_id);


--
-- Name: idx_addresses_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_addresses_inmate_id ON public.addresses USING btree (inmate_id);


--
-- Name: idx_affiliate_address_affiliates_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_affiliate_address_affiliates_id ON public.affiliate_address USING btree (affiliates_id);


--
-- Name: idx_affiliates_id_cards_affiliates_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_affiliates_id_cards_affiliates_id ON public.affiliates_id_cards USING btree (affiliates_id);


--
-- Name: idx_affiliates_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_affiliates_inmate_id ON public.affiliates USING btree (inmate_id);


--
-- Name: idx_affiliates_names; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_affiliates_names ON public.affiliates USING btree (firstname, lastname, othername);


--
-- Name: idx_allocations_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_allocations_inmate_id ON public.allocations USING btree (inmate_id);


--
-- Name: idx_allocations_station; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_allocations_station ON public.allocations USING btree (station);


--
-- Name: idx_appeal_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_appeal_inmate_id ON public.appeal USING btree (inmate_id);


--
-- Name: idx_appeal_warrant_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_appeal_warrant_id ON public.appeal USING btree (warrant_id);


--
-- Name: idx_bail_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_bail_inmate_id ON public.bail USING btree (inmate_id);


--
-- Name: idx_bail_warrant_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_bail_warrant_id ON public.bail USING btree (warrant_id);


--
-- Name: idx_courtorderdischarge_courtorder_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_courtorderdischarge_courtorder_id ON public.courtorderdischarge USING btree (courtorder_id);


--
-- Name: idx_deaths_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_deaths_inmate_id ON public.deaths USING btree (inmate_id);


--
-- Name: idx_discharge_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_discharge_inmate_id ON public.discharge USING btree (inmate_id);


--
-- Name: idx_discharge_warrant_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_discharge_warrant_id ON public.discharge USING btree (warrant_id);


--
-- Name: idx_inmate_distinguishing_marks_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inmate_distinguishing_marks_inmate_id ON public.inmate_distinguishing_marks USING btree (inmate_id);


--
-- Name: idx_inmates_names; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_inmates_names ON public.inmates USING btree (first_name, last_name, other_name);


--
-- Name: idx_lookup_divisions_station_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_lookup_divisions_station_id ON public.lookup_divisions USING btree (station_id);


--
-- Name: idx_medical_complaints_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_medical_complaints_inmate_id ON public.medical_complaints USING btree (inmate_id);


--
-- Name: idx_medical_diagnosis_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_medical_diagnosis_inmate_id ON public.medical_diagnosis USING btree (inmate_id);


--
-- Name: idx_offences_warrant_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_offences_warrant_id ON public.offences USING btree (warrant_id);


--
-- Name: idx_programs_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_programs_inmate_id ON public.programs USING btree (inmate_id);


--
-- Name: idx_remandedcourtdates_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_remandedcourtdates_inmate_id ON public.remandedcourtdates USING btree (inmate_id);


--
-- Name: idx_remandedcourtdates_warrant_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_remandedcourtdates_warrant_id ON public.remandedcourtdates USING btree (warrant_id);


--
-- Name: idx_secondaryoffence_warrant_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_secondaryoffence_warrant_id ON public.secondaryoffence USING btree (warrant_id);


--
-- Name: idx_transferstoexternalinstitutions_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_transferstoexternalinstitutions_inmate_id ON public.transferstoexternalinstitutions USING btree (inmate_id);


--
-- Name: idx_user_roles_roles; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_roles_roles ON public.user_roles USING btree (roles);


--
-- Name: idx_user_roles_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_user_roles_user_id ON public.user_roles USING btree (user_id);


--
-- Name: idx_users_account_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_account_status ON public.users USING btree (account_status);


--
-- Name: idx_users_department_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_department_id ON public.users USING btree (department_id);


--
-- Name: idx_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_email ON public.users USING btree (email);


--
-- Name: idx_users_enabled; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_enabled ON public.users USING btree (enabled);


--
-- Name: idx_users_prison_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_prison_id ON public.users USING btree (prison_id);


--
-- Name: idx_users_username; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_users_username ON public.users USING btree (username);


--
-- Name: idx_visits_affiliate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_visits_affiliate_id ON public.visits USING btree (affiliate_id);


--
-- Name: idx_visits_date_visited; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_visits_date_visited ON public.visits USING btree (date_visited);


--
-- Name: idx_visits_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_visits_inmate_id ON public.visits USING btree (inmate_id);


--
-- Name: idx_warrant_court; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_warrant_court ON public.warrant USING btree (court);


--
-- Name: idx_warrant_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_warrant_inmate_id ON public.warrant USING btree (inmate_id);


--
-- Name: idx_warrant_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_warrant_status ON public.warrant USING btree (status);


--
-- Name: idx_writandnotes_inmate_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_writandnotes_inmate_id ON public.writandnotes USING btree (inmate_id);


--
-- Name: idx_writandnotescourtdates_writ_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_writandnotescourtdates_writ_id ON public.writandnotescourtdates USING btree (writ_id);


--
-- Name: users update_users_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON public.users FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();


--
-- Name: addresses fk_addresses_city; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT fk_addresses_city FOREIGN KEY (city, region) REFERENCES public.lookup_towns(community, region) ON UPDATE CASCADE;


--
-- Name: addresses fk_addresses_country; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT fk_addresses_country FOREIGN KEY (country) REFERENCES public.lookup_countries(country) ON UPDATE CASCADE;


--
-- Name: addresses fk_addresses_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.addresses
    ADD CONSTRAINT fk_addresses_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: affiliate_address fk_affiliate_address_affiliation; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliate_address
    ADD CONSTRAINT fk_affiliate_address_affiliation FOREIGN KEY (affiliates_id) REFERENCES public.affiliates(affiliates_pk) ON DELETE CASCADE;


--
-- Name: lookup_affiliate_images fk_affiliate_images_affiliate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_affiliate_images
    ADD CONSTRAINT fk_affiliate_images_affiliate FOREIGN KEY (affiliate_id) REFERENCES public.affiliates(affiliates_pk) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: affiliates_id_cards fk_affiliates_id_cards_affiliate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliates_id_cards
    ADD CONSTRAINT fk_affiliates_id_cards_affiliate FOREIGN KEY (affiliates_id) REFERENCES public.affiliates(affiliates_pk) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: affiliates fk_affiliates_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.affiliates
    ADD CONSTRAINT fk_affiliates_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: aliases fk_aliases_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.aliases
    ADD CONSTRAINT fk_aliases_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: allocations fk_allocations_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allocations
    ADD CONSTRAINT fk_allocations_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: allocations fk_allocations_station; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.allocations
    ADD CONSTRAINT fk_allocations_station FOREIGN KEY (station) REFERENCES public.lookup_stations(station_name) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: appeal fk_appeal_warrant; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.appeal
    ADD CONSTRAINT fk_appeal_warrant FOREIGN KEY (warrant_id, inmate_id) REFERENCES public.warrant(warrant_id, inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: assessment fk_assessment_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.assessment
    ADD CONSTRAINT fk_assessment_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: bail fk_bail_warrant; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bail
    ADD CONSTRAINT fk_bail_warrant FOREIGN KEY (warrant_id, inmate_id) REFERENCES public.warrant(warrant_id, inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: courtorderdischarge fk_courtorderdischarge_writ; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.courtorderdischarge
    ADD CONSTRAINT fk_courtorderdischarge_writ FOREIGN KEY (courtorder_id) REFERENCES public.writandnotes(court_order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: deaths fk_deaths_cause; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deaths
    ADD CONSTRAINT fk_deaths_cause FOREIGN KEY (cause_of_death) REFERENCES public.lookup_death_causes(cause) ON UPDATE CASCADE;


--
-- Name: deaths fk_deaths_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deaths
    ADD CONSTRAINT fk_deaths_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: deaths fk_deaths_station; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.deaths
    ADD CONSTRAINT fk_deaths_station FOREIGN KEY (station) REFERENCES public.lookup_stations(station_name) ON UPDATE CASCADE;


--
-- Name: descriptive fk_descriptive_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.descriptive
    ADD CONSTRAINT fk_descriptive_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: discharge fk_discharge_reason; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discharge
    ADD CONSTRAINT fk_discharge_reason FOREIGN KEY (discharge_reason) REFERENCES public.lookup_discharged_reasons(reason) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: discharge fk_discharge_warrant; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.discharge
    ADD CONSTRAINT fk_discharge_warrant FOREIGN KEY (warrant_id, inmate_id) REFERENCES public.warrant(warrant_id, inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: inmateproperty fk_inmateproperty_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inmateproperty
    ADD CONSTRAINT fk_inmateproperty_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: inmateproperty fk_inmateproperty_station; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inmateproperty
    ADD CONSTRAINT fk_inmateproperty_station FOREIGN KEY (station) REFERENCES public.lookup_stations(station_name) ON UPDATE CASCADE;


--
-- Name: lookup_intake_stations fk_intake_station_name; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_intake_stations
    ADD CONSTRAINT fk_intake_station_name FOREIGN KEY (intake_station_name) REFERENCES public.lookup_stations(station_name) ON UPDATE CASCADE;


--
-- Name: linkid fk_linkid_first; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.linkid
    ADD CONSTRAINT fk_linkid_first FOREIGN KEY (first_link) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: linkid fk_linkid_second; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.linkid
    ADD CONSTRAINT fk_linkid_second FOREIGN KEY (second_link) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: lookup_divisions fk_lookup_divisions_station; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.lookup_divisions
    ADD CONSTRAINT fk_lookup_divisions_station FOREIGN KEY (station_id) REFERENCES public.lookup_stations(station_id) ON UPDATE CASCADE;


--
-- Name: inmate_distinguishing_marks fk_marks_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.inmate_distinguishing_marks
    ADD CONSTRAINT fk_marks_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_complaints fk_medical_complaints_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medical_complaints
    ADD CONSTRAINT fk_medical_complaints_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_diagnosis fk_medical_diagnosis_illness; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medical_diagnosis
    ADD CONSTRAINT fk_medical_diagnosis_illness FOREIGN KEY (illness) REFERENCES public.lookup_illnesses(illness) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_diagnosis fk_medical_diagnosis_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.medical_diagnosis
    ADD CONSTRAINT fk_medical_diagnosis_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: offences fk_offences_lookup; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.offences
    ADD CONSTRAINT fk_offences_lookup FOREIGN KEY (offence) REFERENCES public.lookup_offences(offence) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: offences fk_offences_warrant; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.offences
    ADD CONSTRAINT fk_offences_warrant FOREIGN KEY (warrant_id) REFERENCES public.warrant(warrant_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: programs fk_programs_course; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.programs
    ADD CONSTRAINT fk_programs_course FOREIGN KEY (course) REFERENCES public.lookup_training_programs(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: programs fk_programs_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.programs
    ADD CONSTRAINT fk_programs_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: remandedcourtdates fk_remandedcourtdates_warrant; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.remandedcourtdates
    ADD CONSTRAINT fk_remandedcourtdates_warrant FOREIGN KEY (warrant_id) REFERENCES public.warrant(warrant_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: restricted_diets fk_restricted_diets_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.restricted_diets
    ADD CONSTRAINT fk_restricted_diets_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: secondaryoffence fk_secondaryoffence_lookup; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.secondaryoffence
    ADD CONSTRAINT fk_secondaryoffence_lookup FOREIGN KEY (secondaryoffences) REFERENCES public.lookup_offences(offence) ON UPDATE CASCADE;


--
-- Name: secondaryoffence fk_secondaryoffence_warrant; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.secondaryoffence
    ADD CONSTRAINT fk_secondaryoffence_warrant FOREIGN KEY (warrant_id) REFERENCES public.warrant(warrant_id) ON UPDATE CASCADE;


--
-- Name: transferstoexternalinstitutions fk_transfers_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transferstoexternalinstitutions
    ADD CONSTRAINT fk_transfers_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: transferstoexternalinstitutions fk_transfers_institution; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transferstoexternalinstitutions
    ADD CONSTRAINT fk_transfers_institution FOREIGN KEY (institution) REFERENCES public.lookup_externalinstitutions(institution) ON UPDATE CASCADE;


--
-- Name: users fk_users_department; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_department FOREIGN KEY (department_id) REFERENCES public.departments(id) ON DELETE SET NULL;


--
-- Name: visits fk_visits_affiliate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT fk_visits_affiliate FOREIGN KEY (affiliate_id) REFERENCES public.affiliates(affiliates_pk) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: visits fk_visits_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.visits
    ADD CONSTRAINT fk_visits_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: warrant fk_warrant_court; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.warrant
    ADD CONSTRAINT fk_warrant_court FOREIGN KEY (court) REFERENCES public.lookup_courts(court_name) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: warrant fk_warrant_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.warrant
    ADD CONSTRAINT fk_warrant_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE;


--
-- Name: welfare fk_welfare_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.welfare
    ADD CONSTRAINT fk_welfare_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: writandnotes fk_writandnotes_document; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.writandnotes
    ADD CONSTRAINT fk_writandnotes_document FOREIGN KEY (document) REFERENCES public.lookup_courtdocuments(document) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: writandnotes fk_writandnotes_inmate; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.writandnotes
    ADD CONSTRAINT fk_writandnotes_inmate FOREIGN KEY (inmate_id) REFERENCES public.inmates(inmate_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: writandnotescourtdates fk_writandnotescourtdates_writ; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.writandnotescourtdates
    ADD CONSTRAINT fk_writandnotescourtdates_writ FOREIGN KEY (writ_id) REFERENCES public.writandnotes(court_order_id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: user_roles user_roles_user_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_roles
    ADD CONSTRAINT user_roles_user_id_fkey FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- PostgreSQL database dump complete
--

\unrestrict tJHsucznVX5lEI9Boh6yKfWnNJ1ZWPIRnWnQ76CvbhbzFLAbhPib4zuNEKLvI3c

