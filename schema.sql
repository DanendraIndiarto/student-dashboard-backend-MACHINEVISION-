--
-- PostgreSQL database dump
--

\restrict xfEhT8eibMLtfBfgdteVnTqbc9loBevcPqep8kPAbTZZP12XR97B2P4xPApKaXg

-- Dumped from database version 16.16
-- Dumped by pg_dump version 16.16

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: app_settings; Type: TABLE; Schema: public; Owner: machinevision
--

CREATE TABLE public.app_settings (
    id integer DEFAULT 1 NOT NULL,
    admin_name character varying(100) NOT NULL,
    admin_email character varying(100) NOT NULL,
    school_name character varying(150) NOT NULL,
    academic_year character varying(20) NOT NULL,
    semester character varying(10) NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    jabatan character varying(100) DEFAULT 'Administrator Sistem'::character varying,
    nip character varying(50) DEFAULT '199001012020121001'::character varying,
    telepon character varying(30) DEFAULT '081234567890'::character varying,
    npsn character varying(20) DEFAULT '20533803'::character varying,
    email_sekolah character varying(150) DEFAULT 'info@smktelkom-mlg.sch.id'::character varying,
    telepon_sekolah character varying(30) DEFAULT '(0341) 712500'::character varying,
    CONSTRAINT app_settings_id_check CHECK ((id = 1)),
    CONSTRAINT app_settings_semester_check CHECK (((semester)::text = ANY ((ARRAY['Ganjil'::character varying, 'Genap'::character varying])::text[])))
);


ALTER TABLE public.app_settings OWNER TO machinevision;

--
-- Name: students; Type: TABLE; Schema: public; Owner: machinevision
--

CREATE TABLE public.students (
    id uuid DEFAULT public.uuid_generate_v4() NOT NULL,
    nis character varying(30) NOT NULL,
    nama character varying(150) NOT NULL,
    kelas character varying(30) NOT NULL,
    jenis_kelamin character varying(15) NOT NULL,
    status character varying(15) DEFAULT 'Aktif'::character varying NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT students_jenis_kelamin_check CHECK (((jenis_kelamin)::text = ANY ((ARRAY['Laki-laki'::character varying, 'Perempuan'::character varying])::text[]))),
    CONSTRAINT students_status_check CHECK (((status)::text = ANY ((ARRAY['Aktif'::character varying, 'Tidak Aktif'::character varying])::text[])))
);


ALTER TABLE public.students OWNER TO machinevision;

--
-- Name: app_settings app_settings_pkey; Type: CONSTRAINT; Schema: public; Owner: machinevision
--

ALTER TABLE ONLY public.app_settings
    ADD CONSTRAINT app_settings_pkey PRIMARY KEY (id);


--
-- Name: students students_nis_key; Type: CONSTRAINT; Schema: public; Owner: machinevision
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_nis_key UNIQUE (nis);


--
-- Name: students students_pkey; Type: CONSTRAINT; Schema: public; Owner: machinevision
--

ALTER TABLE ONLY public.students
    ADD CONSTRAINT students_pkey PRIMARY KEY (id);


--
-- Name: idx_students_kelas; Type: INDEX; Schema: public; Owner: machinevision
--

CREATE INDEX idx_students_kelas ON public.students USING btree (kelas);


--
-- Name: idx_students_nama; Type: INDEX; Schema: public; Owner: machinevision
--

CREATE INDEX idx_students_nama ON public.students USING btree (nama);


--
-- Name: idx_students_status; Type: INDEX; Schema: public; Owner: machinevision
--

CREATE INDEX idx_students_status ON public.students USING btree (status);


--
-- PostgreSQL database dump complete
--

\unrestrict xfEhT8eibMLtfBfgdteVnTqbc9loBevcPqep8kPAbTZZP12XR97B2P4xPApKaXg

