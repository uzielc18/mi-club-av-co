--
-- PostgreSQL database dump
--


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
-- Name: clases; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clases (
    id uuid NOT NULL,
    club_id uuid NOT NULL,
    nombre character varying(255) NOT NULL,
    edad_min integer NOT NULL,
    edad_max integer NOT NULL,
    instructor_id uuid,
    activo boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: clubes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.clubes (
    id uuid NOT NULL,
    nombre character varying(255) NOT NULL,
    tipo character varying(255) NOT NULL,
    slug character varying(255) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT clubes_tipo_check CHECK (((tipo)::text = ANY ((ARRAY['conquistadores'::character varying, 'aventureros'::character varying])::text[])))
);


--
-- Name: consejeros; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.consejeros (
    unidad_id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: especialidades; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.especialidades (
    id uuid NOT NULL,
    codigo character varying(255) NOT NULL,
    nombre character varying(255) NOT NULL,
    area character varying(255) NOT NULL,
    clase_id uuid,
    requisitos text,
    logotipo character varying(255),
    activo boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT especialidades_area_check CHECK (((area)::text = ANY ((ARRAY['AM'::character varying, 'HD'::character varying, 'EN'::character varying, 'AR'::character varying, 'AE'::character varying])::text[])))
);


--
-- Name: integrantes; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.integrantes (
    id uuid NOT NULL,
    unidad_id uuid NOT NULL,
    nombre character varying(255) NOT NULL,
    apellido character varying(255) NOT NULL,
    fecha_nacimiento date NOT NULL,
    genero character varying(255) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    created_by uuid,
    CONSTRAINT integrantes_genero_check CHECK (((genero)::text = ANY ((ARRAY['M'::character varying, 'F'::character varying])::text[])))
);


--
-- Name: migrations; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.migrations (
    id integer NOT NULL,
    migration character varying(255) NOT NULL,
    batch integer NOT NULL
);


--
-- Name: migrations_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.migrations_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: migrations_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.migrations_id_seq OWNED BY public.migrations.id;


--
-- Name: poa_actividad_detalles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.poa_actividad_detalles (
    id uuid NOT NULL,
    actividad_id uuid NOT NULL,
    clase_id uuid NOT NULL,
    especialidad_id uuid NOT NULL,
    num_sesiones integer DEFAULT 1 NOT NULL,
    responsable_clave character varying(255) DEFAULT 'instructor'::character varying NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT poa_actividad_detalles_responsable_clave_check CHECK (((responsable_clave)::text = ANY ((ARRAY['instructor'::character varying, 'consejeros'::character varying])::text[])))
);


--
-- Name: poa_actividad_responsables; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.poa_actividad_responsables (
    actividad_id uuid NOT NULL,
    usuario_id uuid NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone
);


--
-- Name: poa_actividades; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.poa_actividades (
    id uuid NOT NULL,
    poa_id uuid NOT NULL,
    tipo character varying(255) DEFAULT 'general'::character varying NOT NULL,
    mes character varying(255) NOT NULL,
    dia_inicio integer NOT NULL,
    dia_fin integer,
    nombre character varying(255) NOT NULL,
    responsable_clave character varying(255),
    detalle text,
    presupuesto_estimado numeric(12,2) DEFAULT '0'::numeric NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT poa_actividades_mes_check CHECK (((mes)::text = ANY ((ARRAY['enero'::character varying, 'febrero'::character varying, 'marzo'::character varying, 'abril'::character varying, 'mayo'::character varying, 'junio'::character varying, 'julio'::character varying, 'agosto'::character varying, 'septiembre'::character varying, 'octubre'::character varying, 'noviembre'::character varying, 'diciembre'::character varying])::text[]))),
    CONSTRAINT poa_actividades_tipo_check CHECK (((tipo)::text = ANY ((ARRAY['general'::character varying, 'regular'::character varying])::text[])))
);


--
-- Name: poa_directiva; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.poa_directiva (
    id uuid NOT NULL,
    poa_id uuid NOT NULL,
    cargo character varying(255) NOT NULL,
    usuario_id uuid NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT poa_directiva_cargo_check CHECK (((cargo)::text = ANY ((ARRAY['directora'::character varying, 'asociada'::character varying, 'secretaria'::character varying, 'tesorera'::character varying])::text[])))
);


--
-- Name: poas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.poas (
    id uuid NOT NULL,
    club_id uuid NOT NULL,
    anio integer NOT NULL,
    objetivo text,
    meta_participantes integer DEFAULT 0 NOT NULL,
    meta_miembros integer DEFAULT 0 NOT NULL,
    meta_estudiantes_biblia integer DEFAULT 0 NOT NULL,
    meta_bautismos integer DEFAULT 0 NOT NULL,
    estado character varying(255) DEFAULT 'borrador'::character varying NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT poas_estado_check CHECK (((estado)::text = ANY ((ARRAY['borrador'::character varying, 'enviado'::character varying, 'aprobado'::character varying, 'rechazado'::character varying])::text[])))
);


--
-- Name: unidades; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.unidades (
    id uuid NOT NULL,
    clase_id uuid NOT NULL,
    nombre character varying(255) NOT NULL,
    tipo character varying(255) NOT NULL,
    activo boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    created_by uuid,
    CONSTRAINT unidades_tipo_check CHECK (((tipo)::text = ANY ((ARRAY['H'::character varying, 'M'::character varying, 'Mixta'::character varying])::text[])))
);


--
-- Name: usuarios; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuarios (
    id uuid NOT NULL,
    nombre character varying(255) NOT NULL,
    apellido character varying(255) NOT NULL,
    email character varying(255) NOT NULL,
    password character varying(255) NOT NULL,
    rol character varying(255) NOT NULL,
    club_id uuid,
    telefono character varying(255),
    activo boolean DEFAULT true NOT NULL,
    created_at timestamp(0) without time zone,
    updated_at timestamp(0) without time zone,
    CONSTRAINT usuarios_rol_check CHECK (((rol)::text = ANY ((ARRAY['ADMIN'::character varying, 'DIRECTOR'::character varying, 'INSTRUCTOR'::character varying, 'CONSEJERO'::character varying, 'PADRE'::character varying])::text[])))
);


--
-- Name: migrations id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations ALTER COLUMN id SET DEFAULT nextval('public.migrations_id_seq'::regclass);


--
-- Data for Name: clases; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e69-a9f1-475c-a461-d3c0da3ea729', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', 'Amigo', 10, 10, 'a3846e69-a861-4cd7-9965-ec4c3fd6d90b', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54');
INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e6b-4f3a-4bb8-a8af-dfc99412d8d0', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', 'Compañero', 11, 11, 'a3846e6b-4e46-4276-bf1a-a7eb32c38d54', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55');
INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e6d-056c-44a6-b7f6-13a278744ebe', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', 'Explorador', 12, 12, 'a3846e6d-0433-402d-979d-9f81922e6d37', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e6e-9d7d-4139-9532-9a6a8366f225', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', 'Pionero', 13, 13, 'a3846e6e-9c98-4ec7-861a-aa7eee1726e4', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e70-3a51-4aa8-9096-d0a6cbb5c8b2', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', 'Excursionista', 14, 14, 'a3846e70-3968-48cc-b917-5a842fee2694', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e71-d11d-4cde-ada4-4b50e5a0a166', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', 'Guía', 15, 15, 'a3846e71-d026-44cb-a17e-e3de48c81070', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59');
INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e73-68d6-4f22-8396-1b7bc1fd336a', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', 'Abejitas', 6, 6, 'a3846e73-67ef-4f11-ab34-fb29b37d4f6b', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e74-f988-4ffe-be3f-4dc497011b83', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', 'Rayitos', 7, 7, 'a3846e74-f886-486e-a16a-e9eda262a642', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e76-a61e-4acb-a8bf-f61419c49d3f', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', 'Constructores', 8, 8, 'a3846e76-a436-4b19-9701-2c6b84c73eed', true, '2026-12-21 17:24:02', '2026-12-21 17:24:02');
INSERT INTO public.clases (id, club_id, nombre, edad_min, edad_max, instructor_id, activo, created_at, updated_at) VALUES ('a3846e78-68b3-4c4e-a5f3-ed0b081371eb', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', 'Manos Ayudadoras', 9, 9, 'a3846e78-67b6-4867-b593-d1d0c3b0c4da', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03');


--
-- Data for Name: clubes; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.clubes (id, nombre, tipo, slug, activo, created_at, updated_at) VALUES ('a3846e68-b721-479c-bf1f-7df017fc1f8b', 'Club de Conquistadores Rigel', 'conquistadores', 'club-de-conquistadores-rigel', true, '2026-12-21 17:23:53', '2026-12-21 17:23:53');
INSERT INTO public.clubes (id, nombre, tipo, slug, activo, created_at, updated_at) VALUES ('a3846e68-b7f3-48f2-a225-3e5d8d05384f', 'Club de Aventureros Rigel', 'aventureros', 'club-de-aventureros-rigel', true, '2026-12-21 17:23:53', '2026-12-21 17:23:53');


--
-- Data for Name: consejeros; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'a3846e69-f9c9-42a6-a85d-dcc796e618ad', '2026-12-21 17:23:54', '2026-12-21 17:23:54');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'a3846e6a-4959-4ae0-a9f1-8894e110644b', '2026-12-21 17:23:54', '2026-12-21 17:23:54');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'a3846e6a-a7e2-4cba-9b9d-f8febe046057', '2026-12-21 17:23:55', '2026-12-21 17:23:55');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'a3846e6a-f5f7-4534-afb4-ed57b114df41', '2026-12-21 17:23:55', '2026-12-21 17:23:55');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6b-f343-4535-8535-801ab9c28955', 'a3846e6b-9eab-4aa6-b8b8-165cd139f577', '2026-12-21 17:23:55', '2026-12-21 17:23:55');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6b-f343-4535-8535-801ab9c28955', 'a3846e6b-f1f8-4e79-b3de-37dfa7e9e6dd', '2026-12-21 17:23:55', '2026-12-21 17:23:55');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6c-ac01-4054-87a5-a190c705ba16', 'a3846e6c-5941-479b-b52f-005c2e031259', '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6c-ac01-4054-87a5-a190c705ba16', 'a3846e6c-ab02-4e0a-9358-befb77a31377', '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6d-a20b-4615-9700-31137fd28c10', 'a3846e6d-53bd-4c30-994a-5a7882674f15', '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6d-a20b-4615-9700-31137fd28c10', 'a3846e6d-a107-4125-8a7b-eafbe54b8620', '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6e-43e1-4258-80f4-35b008b06070', 'a3846e6d-f617-49b5-b2da-4a906b26f4fb', '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6e-43e1-4258-80f4-35b008b06070', 'a3846e6e-42ff-4d29-82f5-b5428d7afebf', '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'a3846e6e-ec47-47c9-b31f-4a1a4c9ce1ba', '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'a3846e6f-40cd-4e5a-b0ab-41d8b116fa5f', '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6f-e4e0-426b-9357-baefa92783ec', 'a3846e6f-9684-40eb-bb83-f9fc0a33ed4c', '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e6f-e4e0-426b-9357-baefa92783ec', 'a3846e6f-e3d5-4c37-bf99-b3be966cff62', '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e70-d640-4ad0-897f-bf4af2e1640c', 'a3846e70-87cf-42d7-881c-cf10956f186c', '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e70-d640-4ad0-897f-bf4af2e1640c', 'a3846e70-d561-4917-bdb6-97360f473ef6', '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e71-7a7c-49e8-95e9-345422757341', 'a3846e71-2b5e-45c7-98a3-c9c93b953c25', '2026-12-21 17:23:59', '2026-12-21 17:23:59');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e71-7a7c-49e8-95e9-345422757341', 'a3846e71-7978-40ed-aab4-44ddf913c2e4', '2026-12-21 17:23:59', '2026-12-21 17:23:59');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e72-6e67-468e-8536-3c475a990cb6', 'a3846e72-1ef7-46af-9b3f-01e83a10f700', '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e72-6e67-468e-8536-3c475a990cb6', 'a3846e72-6d66-4525-9af0-e5020e9235a1', '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e73-134b-460c-b7e3-1a55828581fa', 'a3846e72-c2f7-42dd-ae23-f6da8d41a8f9', '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e73-134b-460c-b7e3-1a55828581fa', 'a3846e73-10de-45f1-85b9-c9a24fb75dc8', '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e74-055d-4123-856c-a410a2ef95db', 'a3846e73-b659-4215-9c27-824680d89aa7', '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e74-055d-4123-856c-a410a2ef95db', 'a3846e74-0446-4160-941f-aafffec7a920', '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e74-a7ab-483d-8486-bc7a49b7f6b4', 'a3846e74-5679-4af2-9ebb-23890e10c451', '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e74-a7ab-483d-8486-bc7a49b7f6b4', 'a3846e74-a6c2-4e82-a3c7-bbcf2d5047cb', '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e75-9720-4547-baf1-4575425963a6', 'a3846e75-4735-4a07-9751-bed51b9d530f', '2026-12-21 17:24:02', '2026-12-21 17:24:02');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e75-9720-4547-baf1-4575425963a6', 'a3846e75-962a-4257-b95e-4425b47dc76d', '2026-12-21 17:24:02', '2026-12-21 17:24:02');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e76-470b-48b9-85dc-ce3db2ffff15', 'a3846e75-e9fc-46b9-be15-0b5c27741c98', '2026-12-21 17:24:02', '2026-12-21 17:24:02');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e76-470b-48b9-85dc-ce3db2ffff15', 'a3846e76-45aa-418f-a5b8-fa167f2cde81', '2026-12-21 17:24:02', '2026-12-21 17:24:02');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e77-5f53-4750-9e14-989bbed442f1', 'a3846e77-007c-4919-acdf-784ab48e8ad7', '2026-12-21 17:24:03', '2026-12-21 17:24:03');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e77-5f53-4750-9e14-989bbed442f1', 'a3846e77-5cd8-4677-976a-cf277d9140ed', '2026-12-21 17:24:03', '2026-12-21 17:24:03');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e78-0f44-4031-baff-ae0d76583f75', 'a3846e77-bb22-47fc-8d0e-5f9ebbddbe70', '2026-12-21 17:24:03', '2026-12-21 17:24:03');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e78-0f44-4031-baff-ae0d76583f75', 'a3846e78-0e31-4e17-b379-f853c5630664', '2026-12-21 17:24:03', '2026-12-21 17:24:03');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e79-1ce9-4e29-9ec3-c354604ff553', 'a3846e78-bf9c-4dae-a927-b4616586c6fb', '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e79-1ce9-4e29-9ec3-c354604ff553', 'a3846e79-1abd-46dc-b31e-6278436a305d', '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e79-cb17-46bb-aa2c-46eee78ee73d', 'a3846e79-78a3-4799-aac6-68c2aaa6d7de', '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.consejeros (unidad_id, usuario_id, created_at, updated_at) VALUES ('a3846e79-cb17-46bb-aa2c-46eee78ee73d', 'a3846e79-ca30-4b3c-a82d-5567b71e7d91', '2026-12-21 17:24:04', '2026-12-21 17:24:04');


--
-- Data for Name: especialidades; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-d011-4d3b-92fc-c7a4eebb9d43', 'AM 001', 'Cometas', 'AM', NULL, '1. Hacer y lanzar dos tipos diferentes de aviones de papel que aterricen a una distancia superior a tres metros.
2. Hacer y volar dos tipos diferentes de cometas con armazón rígida.
3. Explicar las reglas de seguridad para jugar con cometas: • Antes de ponerlas a volar. • Cuando las estás poniendo a volar. • Cuando ya están volando. • Para recogerlas. • Cuando otra persona (y no tú) está en el control de la cometa.
4. Describir cuatro tipos de animales voladores, que vuelan de manera diferente entre sí.
5. Hacer un dibujo de tu animal volador preferido.
6. Buscar en la Biblia textos que hablen de ángeles volando.
7. Investigar sobre la historia y los pioneros de la aviación.
8. Presentar por lo menos cuatro maneras diferentes de volar, inventadas o descubiertas por el hombre.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-d196-4dd6-81bf-0c0be536c228', 'AM 002', 'Artes', 'AM', NULL, '1. Tocar una melodía en un instrumento simple, (flauta dulce, melódica, teclado).
2. Representar por lo menos tres personajes o animales utilizando gestos (mímica / sin sonido) de tal modo que el grupo pueda reconocerlo.
3. Participar de una obra creada por el grupo o de la representación de una historia bíblica.
4. Cantar un solo y un canto con un grupo en público.
5. Escribir una poesía sobre la naturaleza y presentarla en público.
6. Saber de memoria dos canciones folclóricas o tradicionales de tu país.
7. Leer y analizar con tu grupo el Salmo 66:1-2.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-d2a5-4267-a199-2c1eb7e5b264', 'AM 003', 'Música', 'AM', NULL, '1. Saber cuáles son las directrices que un 5 cristiano debe usar al escoger música para oír y para cantar.
2. Identificar seis instrumentos musicales: 6 - Visualmente. - A través del sonido que emiten.
3. Elaborar un álbum o hacer un cartel con 7 instrumentos musicales.
4. Saber el nombre de tres instrumentos musicales mencionados en la Biblia.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-d3bc-4ef7-91a2-454a5015ef98', 'AM 004', 'Artista', 'AM', NULL, '1. Explicar lo que implica ser un artista y contar la historia de un artista famoso.
2. a. Saber los nombres de los colores primarios y sus principales combinaciones (colores secundarios y terciarios). b. Mezclar los colores primarios y obtener tres de los colores secundarios y terciarios. c. Usar los seis colores obtenidos en el ítem anterior para hacer un cuadro.
3. a. Demostrar cómo se limpia los pinceles utilizando agua y describir cómo se utiliza algún otro producto en este proceso de limpieza. b. Sacar punta a dos lápices.
4. Hacer tres dibujos, cada uno utilizando una de las siguientes técnicas: • pintura con los dedos; • lápiz de color o tiza de cera; • pincel.
5. Producir muestras de uso de dos de las siguientes técnicas: • Tallado en legumbres (papa, zanahoria, remolacha, nabo, etc.). • Grabados de figuras (contorno vacío). • Pintura en arcilla. • Arte con mazapán.
6. Producir dos de los siguientes trabajos: • una invitación; • un señalador de páginas; • una tarjeta de saludo; • un cartel.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-d4f6-49cb-aaf1-857761a7b578', 'AM 005', 'Cestería', 'AM', NULL, '1. Explicar los usos de los diferentes tipos cesta.
2. Mencionar los diversos tipos de cestas que pueden existir en una casa y cuál utilidad de cada una.
3. Conocer las herramientas y materiales utiliza un fabricante de cestas.
4. Describir cómo se preparan los materiales para fabricar una cesta.
5. Decorar una cesta que se pueda utilizar es la para: costura, guardar los libros del culto familiar, flores o frutas. que
6. Hacer o decorar pequeñas cestas para dar como regalo.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-d60c-4585-a978-2f53f048298b', 'AM 006', 'Manualidades', 'AM', NULL, '1. Escoge seis de los siguientes trabajos: • Hacer una tarjeta de felicitación para dar a alguien. • Hacer un arreglo de flores secas o artificiales. • Hacer una escultura / modelada en barro o en mazapán, hornearla y pintarla. • Hacer un cuadro de conchas. • Hacer una escultura / modelado (sólida) de hilo o piola. • Hacer un móvil. • Hacer diferentes origamis de papel. • Hacer un cuadro usando cáscara de huevo o semillas. • Hacer la tapa de un álbum de fotos o de una colección. • Hacer un cuadro de colage utilizando seis materiales diferentes. • Hacer una tarjeta de invitación para un evento de tu escuela, iglesia o Club. • Hacer una artesanía de tu propia elección.
2. Da como regalo dos de los trabajos realizados en el ítem anterior, uno a un miembro de tu familia y el otro a algún enfermo de la iglesia o de un asilo.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-d839-4526-8bac-21c317ba2fc9', 'AM 007', 'Crítico de los medios de comunicación', 'AM', NULL, '1. Explicar lo que hace un crítico de medios de comunicación. Dar cuatro ejemplos.
2. Enumerar y explicar, por lo menos tres principios cristianos que te ayudarán a formar buenos hábitos de lectura, y a escoger bien lo que podrás ver y escuchar.
3. Escribir un informe sobre los programas de TV vistos o los programas de radio o CD escuchados en tu casa por dos semanas. Analizar y clasificar si son programas cristocéntricos o seculares.
4. Hacer una de las siguientes actividades junto a un adulto, haciendo un comentario crítico al final: • Ver televisión. • Leer una historia. • Escuchar una grabación. • Navegar en Internet.
5. Analizar como un “crítico de medios de comunicación”, el valor de cada uno de los ítems anteriores, de acuerdo con las orientaciones de Filipenses 4:8.
6. Junto con un adulto, usa una guía de TV y una lista de libros cristianos para escoger lo que leerás y verás la semana siguiente.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-d946-4a53-9da1-a4f218f40e71', 'HD 001', 'Arte Culinario', 'HD', NULL, '1. Mencionar los cuatro grupos básicos de alimentos y buscar figuras de alimentos agrupados en cada uno de ellos.
2. Describir un menú diario completo y balanceado, compuesto de los alimentos más adecuados para cada comida.
3. Ayudar a preparar y servir una comida con por lo menos cuatro platos diferentes.
4. Preparar (solos) dos tipos de sándwich (emparedados).
5. Preparar (solos) dos ensaladas diferentes.
6. Ayudar a preparar la comida para un picnic de la familia o del Club, y aprender a acondicionar y transportar los alimentos. (los cuatro grupos básicos de alimentos deben estar incluidos).', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-da60-4c51-8b25-45b810c1017d', 'HD 002', 'Cortesía', 'HD', NULL, '1. Explicar qué es la cortesía y qué significa ser cortés.
2. Describir y explicar la Regla de Oro.
3. Saber servirte: a. Demostrar que conoces buenos modales en la mesa. b. Saber pedir y pasar los alimentos correctamente. c. Pedir permiso antes de salir de mesa.
4. a. Saber servir a otros. b. Poner la mesa de manera adecuada.
5. Comunicación: a. Hacer una llamada telefónica usando las maneras adecuadas. b. Dar un recado a un adulto. c. Hablar con un amigo. d. Saber responder el teléfono forma correcta.
6. Presentación – uniendo a otras personas: a. Presentar un adulto a un amigo. b. Presentar tu profesor a otro adulto.
7. Contar una experiencia tuya, involucrando buenas maneras y cómo te sentiste: a. Cuando un adulto fue cortés contigo. b. Cuando fuiste cortés con otra la persona.
8. Mostrar actitudes corteses en las siguientes situaciones: a. Pedir algo para beber. b. Decir gracias al recibir un favor. c. Pedir disculpas por alguna falta. d. Saludar a alguien.
9. a. Ceder el lugar a los otros sin de protestar. b. Dar asiento a los enfermos, deficientes o gestantes.
10. Hacer una buena acción diaria a. Fuera de casa. b. Dentro de casa.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-db96-4bb9-85a1-efdb89ce9115', 'HD 003', 'Jardinería', 'HD', NULL, '1. Describir las actividades de un jardinero. 5
2. Mencionar tres tipos diferentes de cultura agrícola y describir lo que crece en cada una.
3. Descubrir tres jardines mencionados en la Biblia y memorizar el libro, el capítulo y el versículo en que se encuentran.
4. Mencionar por lo menos cinco herramientas de jardinería.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-dcb6-4363-9c39-1d04d175a187', 'HD 004', 'Manualidades Hogareñas', 'HD', NULL, '1. Coleccionar y clasificar por lo menos 10 4 materiales desechables y utilizarlos para hacer trabajos manuales.
2. Elaborar y construir una escultura o 5 montaje usando mondadientes o palitos de helados.
3. Hacer cuatro trabajos en tejido, utilizando 6 dos de las siguientes técnicas: • Crochet. • Punto Cruz. • Bordado. • Pegar Botones (10 tipos diferentes). • Tejido con agujas.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-dddd-457a-974e-fb1ec81c5cdc', 'HD 005', 'Colaboración en el Hogar', 'HD', NULL, '1. Ayudar en la realización de dos de las siguientes tareas domésticas, en por lo menos 3 fechas diferentes: • Lavar ropa. • Preparar una comida. • Comprar alimentos. • Preparar la mesa y servir los alimentos. • Lavar la loza.
2. Arreglar tu cama y ayudar a limpiar tu cuarto por tres semanas seguidas.
3. Demostrar habilidad en hacer dos de las siguientes actividades: a. Aspirar, sacudir o limpiar un tapete. b. Sacar el polvo de los muebles sin dejar caer objetos. c. Barrer o “pasar el trapo” en el suelo.
4. Sacar la basura por una semana, separando los materiales reciclables en recipientes identificados y destinados para recoger la basura en forma selectiva.
5. Explicar cómo se hace lo siguiente: • Limpiar los umbrales de las ventanas. • Limpiar las telas de araña del techo. • Limpiar los vidrios de las ventanas. • Limpiar objetos de madera o pulir metales.
6. Realizar una de las tareas presentadas en el requisito anterior.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-defb-4871-8343-949dc1e9ce02', 'HD 006', 'Higiene', 'HD', NULL, '1. Memorizar Salmo 119:9.
2. Cuáles son los cuidados que se deben tener con: • Las uñas de las manos. • Las uñas de los pies. • Los dedos de los pies. • Las orejas. • La nariz. • Los cabellos. • La piel. • Las partes íntimas.
3. Presenta tres momentos importantes los que se debe lavar las manos.
4. Demuestra la técnica adecuada para cepillar los dientes, las encías y la lengua. Demostrar cómo utilizar un hilo dental.
5. Demostrar el modo más adecuado para tomar un baño.
6. Saber cuántos vasos de agua de debe tomar por día y por qué es tan importante hacerlo.
7. Indicar cuáles son los cuidados que hay que tener para mantener la ropa y los en zapatos limpios y en buen estado de conservación.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-e010-406c-bfa0-1d2a6d74b294', 'HD 007', 'Costura y Diversión', 'HD', NULL, '1. Saber de qué estaban hechas las primeras agujas e hilos de costura manual.
2. Aprender sobre la invención de las máquinas de coser.
3. Demostrar cómo pasar el hilo por una aguja. En seguida hacer un nudo, para coser con hilo doble y con una hebra de hilo.
4. Pegar 7 botones en una misma tela, sin olvidar de hacer el remate al nudo. Debe haber por lo menos un botón de cada uno de los siguientes tipos: • Botón de un ojal. • Botón de dos ojales. • Botón de cuatro ojales.
5. Hacer una bolsa o un cojín relleno de fréjol, arena u otro material menudo.
6. Unir pedazos de tela, para hacer una capa para algún juguete u objeto. Puede ser una ropa para muñecos. Deben usarse, por lo menos, dos tipos de puntadas diferentes.
7. Planear y realizar alguna actividad inspirada en la lectura registrada en Hechos 9:36-41.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-e127-4dbd-8c70-91a38bce8f7d', 'EN 001', 'Flores', 'EN', NULL, '1. Nombrar cinco flores mencionadas en Biblia.
2. Identificar 10 de las siguientes flores: • Narciso • Margarita • Geranio • Tulipán • Violeta • Crisantemo • Rosa • Gladiolo • Clavel • Lirio EN • Rosa china • Amapola al azelarutaN ed oidutsE
3. Cultivar una flor, desde la plantación hasta la floración.
4. Hacer un señalador de páginas con flores secas.
5. Hacer un arreglo de flores silvestres y ofrecerlo a alguien.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-e25f-4161-bde8-e9e26df2828f', 'EN 002', 'Amigo de la naturaleza', 'EN', NULL, '1. Participar de una caminata por la naturaleza para observar y descubrir interesantes.
2. Contar lo encontrado, utilizando dibujos historietas.
3. Hablar sobre tres tipos de árboles diferentes y obtener, en papel, rayando tiza de cera o carbón, pequeñas muestras de la corteza de cada uno.
4. Recoger cuatro tipos diferentes de hojas y decir cuáles son las diferencias y las semejanzas que existen entre ellas.
5. Explorar, con una lupa, un área, de 5 cuadrados o más, ubicada en un parque o jardín y hacer una lista de las pequeñas criaturas que encontradas.
6. Visitar uno de los siguientes lugares; un cosas zoológico, un parque o un huerto forestal.
7. Escribir una nota o una cartita de agradecimiento a las personas que o te llevaron al lugar que visitaste, en el requisito 6.
8. Explicar lo siguiente: con Cómo te convertirse en amigo de la naturaleza. Cómo recoger una flor y cuándo esto es permitido; Cómo proteger los árboles, nidos, etc.
9. Sembrar una planta o un bulbo y hacer dibujos sobre tres diferentes estados de su crecimiento. metros 10 Descubrir una obra de la creación de Dios, en la región, que haya sido estropeada por el descuido humano. Investigar cómo y por qué ocurrió esto, y si el gobierno está o no haciendo algo al respecto.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-e37a-476f-8552-d70e9b6b9a81', 'EN 003', 'Geología', 'EN', NULL, '1. Describir las actividades de un geólogo. 6
2. Recitar, de memoria, un texto bíblico que mencione rocas o minerales. Contar una historia de la Biblia donde aparezca el 7 uso de piedras, rocas u otros elementos geológicos.
3. Construir un filtro natural para agua, 8 utilizando tierra, arena, cascajo, piedra y carbón vegetal.
4. Hacer un trabajo artístico con piedra, 9 cristales o arena colorida.
5. Hacer una colección de piedras (mínimo cinco piedras diferentes entre sí), e identificarlas por nombre.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-e4a7-48d2-bac8-7e7c6df7abc3', 'EN 004', 'Amigo de las aves', 'EN', NULL, '1. Contar la manera en que Dios cuida de las 6 aves. Mostrar un versículo bíblico sobre el asunto.
2. Armar un comedero o bebedero para 7 atraer pájaros.
3. Ser capaz de reconocer 10 aves diferentes.
4. Construir un juego basado en las aves. 8
5. Dibujar o pintar lo siguiente: 9 • Dos aves acuáticas. • Dos pajaritos. • Un ave de rapiña.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-e5c4-4d39-9f7e-b4c9ea2d4d3a', 'EN 005', 'Amigo de los animales', 'EN', NULL, '1. Cuidar a un bicho o un ave mascota, periodo de cuatro semanas por lo menos.
2. Cuidar los animalitos o aves que viven en libertad, en los alrededores de tu escuela o iglesia.
3. Identificar y representar los animales cuales estás cuidando, a través de dibujos o pinturas.
4. Construir un juego acerca de animales, casitas, sus parejas, sus crías, etc. EN al azelarutaN ed
5. Confeccionar un animal de peluche o casa, similar, con relleno, darle un nombre y un certificado de nacimiento. a los 7 Visitar un parque o refugio de animales donde puedas tener contacto con ellos, especialmente contacto directo. Escoger uno de los animales y contar tu historia sus (inventada) y cómo fue a parar en el lugar donde lo visitaste.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-037c-413f-8abe-2073c6982b6c', 'AR 021', 'Excelencia en la lectura', 'AR', NULL, '1. El Aventurero debe leer dos libros que no haya leído antes, escogiendo entre siguientes categoría: • Naturaleza. • Misiones o biografías de misioneros. • Libros históricos de la Biblia, Ester, Jonás, Rut, etc.
2. Leer en voz alta un capítulo de la Biblia más de 20 versículos.
3. Elige, por lo menos, uno de estos libros del las Nuevo Testamento. Lee el libro completo y destaca el versículo que te gustó en cada capítulo: • Mateo como • Marcos • Lucas • Juan con', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-e6d7-49b2-a9fe-b6a2bb7cf0bd', 'EN 006', 'Árboles', 'EN', NULL, '1. Investiga el lugar donde vives y cuenta descubrimientos en la reunión del Club: a. Las causas de la contaminación ambiental, cómo y por qué surgieron. b. Explicar las maneras de evitarlas. c. Explicar el proceso del agua en naturaleza y cómo se puede evitar su contaminación. d. Cuáles son los peligros de la mala calidad del aire.
2. Mencionar tres animales que están en peligro de extinción y explicar las razones.
3. Mencionar tres aves que están en peligro de extinción y explicar cómo podemos ayudar a protegerlas.
4. Estudiar sobre los árboles que están peligro de extinción en tu ciudad o estado. Plantar o cuidar un árbol.
5. Repetir Génesis 1:26. Explicar nuestra función de proteger la vida silvestre.
6. Con tu grupo ayudar a recoger papeles lanzados en el parque o en la calle del frente de tu iglesia, o de tu escuela. en 8 Ayudar a recoger papeles, latas u otros materiales reciclables.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-e808-4e56-8a7f-f3bbc61891cd', 'EN 007', 'Ecología', 'EN', NULL, '1. Hacer una lista y saber explicar 10 versículos bíblicos en los que aparezcan hojas o árboles.
2. Clasificar, conservar e identificar 10 hojas de diferentes árboles. Ser capaz de identificarlas, aun sin revisar la catalogación o lo escrito sobre la colección.
3. Plantar y cuidar una planta en su casa o comunidad (en un vaso, jardín, parque, etc.).
4. Presentar cinco maneras en las que se esparcen las semillas para producir nuevas plantas y árboles.
5. Coleccionar 25 semillas diferentes.
6. Hacer dos diferentes decoraciones utilizando hojas de árboles o de plantas.
7. Estudiar un árbol que exista cerca de tu casa y observar las cosas que ocurren con él. Escribir, en luego, la historia (inventada o basada en hechos reales) sobre él, de los animales que lo utilizan como refugio, de las personas que lo cuidan, etc.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-e960-401e-9278-e8e4ab0c86f9', 'AR 001', 'Amigo gentil', 'AR', NULL, '1. Preparar una lista de actitudes propias un amigo gentil, cuando está en casa, iglesia, en la escuela, en el parque, etc.
2. Entrevistar a una persona y preguntarle siguiente: a. Fecha de nacimiento. b. Animales que más le gustan. c. Dos colores preferidos. d. Tres alimentos favoritos. e. Cuatro cosas importantes en vida. f. Un viaje interesante que hizo.
3. Planear y hacer algo especial por un
4. Homenajear a uno de sus amigos, entregándole un regalo con una tarjeta amistad, escogida o confeccionada por mismo.
5. Demostrar cariño por los padres: a. Ayudando a mantener el cuarto y los juguetes, limpios y en orden. b. Abrazándolos, besándolos y diciéndoles “te amo”. su c. Haciendo tareas extras, sin que ellos las pidan. d. Inventando una manera propia, de manifestar aprecio por ellos. amigo.
6. Memorizar y explicar lo que está escrito en de 1 Pedro 5:5-7. el', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-ea82-441d-b2a5-bec923d68056', 'AR 002', 'Coleccionista', 'AR', NULL, '1. Explicar lo que hace un coleccionista.
2. Mencionar cinco artículos que las personas coleccionan comúnmente hoy en día.
3. Escuchar la experiencia de un coleccionista adulto sobre una de sus colecciones.
4. Participar en un grupo de coleccionistas infantiles, contribuyendo con algunos objetos, destinados a la colección común del grupo.
5. Participar de una exposición de colecciones presentando dos colecciones personales, disponiendo los objetos de forma debida y bien identificada.
6. Mostrar y explicar algo que aprendiste sobre tus colecciones durante la exposición.
7. Mostrar habilidad en clasificar, catalogar e identificar ítems dentro de una colección.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-ebce-47cc-b039-b4daecbf879e', 'AR 003', 'Astronomía', 'AR', NULL, '1. Hacer una lista de los “astrónomos” de 5 la Biblia y decir por qué pueden ser considerados así.
2. Identificar un planeta, dos estrellas, tres constelaciones y dar sus nombres correctos.
3. Preparar un trabajo que contenga 6 imágenes y descripciones de 10 constelaciones diferentes.
4. Explicar las diferencias entre un planeta y 7 una estrella.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-ed00-4b47-a662-d641dfe49d43', 'AR 004', 'Carpintería', 'AR', NULL, '1. 5 Escribir lo que hace el carpintero en los
2. siguientes versículos: • Génesis 6:14-16. • Éxodo 30:1-3.
3. trabajar con madera, explicar lo que ellas hacen y cómo cuidar de ellas. Mencionar tres productos que un
4. 7 carpintero puede hacer o fabricar.
5. • 2 Samuel 5:11. Identificar las herramientas básicas para', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-ee30-414c-bb0a-ee64edeb1f37', 'AR 005', 'Guía', 'AR', NULL, '1. Describir lo que hace un guía.
2. Saber orientar a alguien para ir a los siguientes lugares: • Agencia de correos. • Plaza o parque público. • Supermercado, panadería, almacén u otro establecimiento comercial cercano a tu casa. • Dependencia policial del barrio de la ciudad. • Iglesia a la que asistes. • Escuela que frecuentas.
3. Saber seguir un mapa o lista de instrucciones para llegar a un lugar desconocido, en compañía de tu consejero o evaluador.
4. Hacer un mapa o dar instrucciones a alguien de cómo llegar a tu casa. Memorizar el número de teléfono de la madre, el padre o de su casa, y la dirección completa.
5. Demostrar cómo pedir informaciones y enumerar las personas a las que puedes pedir sin correr ningún riesgo. o
6. Visitar dos de los siguientes lugares con tu Club (o tu familia): • Museo. • Sede del Cuerpo de Bomberos. • Exposición de artes. • Estación de tratamiento de agua. • Un monumento. • Sede de la policía. • Una fábrica.
7. Memorizar Salmo 48:14', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-ef77-4111-b7f9-b76f9f1ebc1b', 'AR 006', 'Seguridad en las carreteras', 'AR', NULL, '1. Escuchar una charla de un guardia de carreteras o de tránsito hablando sobre la seguridad en las carreteras o en las avenidas.
2. Identificar y explicar 10 de las señales tránsito urbano y de carreteras más
3. Decir cuándo, cómo y dónde es seguro atravesar: • Una calle. • Una carretera.
4. Decir las reglas de seguridad en las carreteras para: • Caminar a lo largo de una carretera tanto solo como en grupo. • Andar en bicicleta. de • Andar en carro. usadas.
5. Explicar por qué usar el cinturón de seguridad cuando se anda en carro.
6. Jugar un juego sobre seguridad.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-f096-4790-b1b8-09325bc42a08', 'AR 007', 'Seguridad', 'AR', NULL, '1. Ver un video o película sobre seguridad en 5 el hogar. Explicar lo que aprendiste.
2. Con tus padres, hacer un plan de seguridad 6 contra incendio en la casa.
3. Aprender y practicar las instrucciones en caso de incendio en el hogar, en la escuela y en ambientes públicos.
4. De acuerdo con las necesidades de tu 7 región, practicar las instrucciones de seguridad en caso de: • Vendaval, tempestad con vientos fuertes. • Huracán, tornado. 8 • Temblores, terremotos. • Inundación. • Erupción volcánica. • Tempestades con truenos, relámpagos y rayos.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-f1d4-4e04-b283-8e9087d2e367', 'AR 008', 'Patinaje', 'AR', NULL, '1. Saber las reglas de seguridad al usar 3 patines. Enumerar los cuidados que se debe tener con este tipo de equipos.
2. Explicar, por lo menos, un juego que sea practicado sobre patines.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-0516-4371-ba8f-4941360ae288', 'AR 022', 'Olimpiadas', 'AR', NULL, '1. Aprender sobre los juegos olímpicos de 4 la antigüedad y los modernos. Contar la
2. Presentar el lugar y el año de las últimas cinco olimpiadas.
3. Participar de una prueba típica de las olimpiadas modernas, en un evento
4. historia de un héroe olímpico moderno y de un héroe olímpico de la antigüedad.
5. organizado por un órgano público, escuela, Club deportivo, academia Club, etc.', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-f2ea-4a21-9d00-3d56bf3f82d8', 'AR 009', 'Observación', 'AR', NULL, '1. Ubicar, observar e identificar: • Cuatro animales diferentes. • Cuatro modelos diferentes de automóviles. • Dos tipos diferentes de aviones. • Cuatro cosas diferentes de la naturaleza vegetal. • Cuatro aves diferentes.
2. Observar a las siguientes personas con su uniforme de trabajo y hablar de lo realizan: • Policía • Bombero • Enfermero • Cartero • Conductor • Vigilante
3. Después de observar tu casa y los edificios de la escuela o de la iglesia, indicar varias maneras en que podrían ser mejorados, y cuál sería tu participación en estas mejoras.
4. Hacer un dibujo o descripción del espacio que ocupas en casa y del lugar en el que guardas tus cosas: coloca la fecha de su elaboración. (Guardar en una carpeta). Después de eso, ejecutar mejoras en la apariencia de este lugar, haciendo luego que un segundo dibujo o descripción, sin ver el primero. Al fin, comparar ambos trabajos, resaltando las diferencias observadas entre el uno y el otro.
5. Memorizar una colección de varios objetos mirándolos por uno o dos minutos. Después enumerarlos, en orden, pero sin verlos.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-f42b-4f8f-850d-b55ca6e6b346', 'AR 010', 'Natación I', 'AR', NULL, '1. Aprender las siete reglas de seguridad en el agua.
2. Con tu cabeza bajo el agua, mantener la respiración por 5 segundos.
3. Sacar algo del fondo de la piscina.
4. Jugar de “pegador” o de pelota del lado seco de la piscina.
5. Demostrar correctamente los movimientos preparatorios de piernas antes de ir a nadar.
6. Saber cuándo y dónde es posible nadar sin peligro.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-f57c-4d02-96ec-310ee32fdab5', 'AR 011', 'Natación II', 'AR', NULL, '1. Tener la Especialidad de Natación I.
2. Revisar y ampliar el tema de las “reglas seguridad en el agua”.
3. Sumergirse en el agua y tomar dos objetos que estén en el fondo en la parte menos profunda de la piscina.
4. Aprender a respirar dentro del agua, en la parte menos profunda de la piscina, por lo de menos 10 segundos.
5. Desplazarse en el agua “apoyado” en una pelota.
6. Mencionar tres cosas a hacer para ayudar a alguien que se esté ahogando.
7. Ver un vídeo o leer un libro sobre natación.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-f6ad-4a33-9dfd-23f0ff36d1f6', 'AR 012', 'Lenguaje de señas', 'AR', NULL, '1. Aprender el alfabeto manual de los 3 sordomudos y sus reglas generales de comunicación.
2. Utilizar el alfabeto manual de los sordomudos para comunicarte con tus amiguitos. 5', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-f7fe-43b9-b130-4504e6474c45', 'AR 013', 'Acampante', 'AR', NULL, '1. Acampar, por lo menos, una noche, y dedicar 3 tiempo para disfrutar de la naturaleza (árboles, flores, estrellas, pájaros, insectos, etc.), en un campamento diferente del
2. Acampando con el resto del Club o con tu familia, ayudar a montar, desmontar y
3. utilizado para cumplir el requisito 2.
4. limpiar una carpa y dormir en ella todas las noches. Este campamento debe ser realizado en fecha diferente de la utilizada para cumplir el requisito 1.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-f939-4392-ab60-3c2bfc35090b', 'AR 014', 'Periodista', 'AR', NULL, '1. Contar a tus padres cómo se realizó 4 una actividad del Club o de la Unidad, utilizando las palabras apropiadas.
2. Hacer una noticia sobre un programa 5 especial realizado por tu Club o iglesia.
3. Preparar una investigación sobre un tema 6 especial de tu interés.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-fa64-4fdc-bacf-b88ef6421cc4', 'AR 015', 'Computación', 'AR', NULL, '1. Explicar el propósito de cada componente: a. Sistema de computación b. Monitor / pantalla c. “Mouse” d. Teclado e. Procesador central f. Disco duro g. “Scanner” h. “CD ROM” i. “Módem” j. Impresora k. Placa de red l. Disquete
2. Saber en qué y para qué sirven los computadores: a. Documentos b. Centro de informaciones c. Operaciones / Cuentas d. Diversas comunicaciones e. Investigaciones f. Entretenimiento AR
3. Hacer uno de los siguientes trabajos: a. Escribir e imprimir una nota de agradecimiento. b. Jugar con un juego educativo en una computadora.
4. Hacer una de las siguientes actividades: a. Visitar una oficina y observar cómo ayudan las computadoras en el desempeño de los trabajos. b. Asistir a una presentación de un especialista en computadoras que muestre qué es lo más moderno en esa área.
5. Conocer bien el teclado a. Mostrar la posición correcta de las manos en el teclado. b. Explicar por qué es importante la posición correcta de las manos.
6. Usar un programa elemental para digitar textos y demostrar que lo conoces.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-fba5-499d-84c9-cbe12099ec87', 'AR 016', 'Ciclista', 'AR', NULL, '1. Tener la Especialidad de Seguridad en Carreteras.
2. Demostrar: a. Cómo mantener limpia la bicicleta. b. Tu habilidad para andar en bicicleta con seguridad. c. Tu conocimiento de las principales señales de tránsito, especialmente las que sirven para los ciclistas. d. Cómo cuidar de una bicicleta.
3. Hacer un paseo ciclístico de 3 kilómetros.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-fd02-4fcb-aa58-8ddbf163ab56', 'AR 017', 'Primeros auxilios', 'AR', NULL, '1. Demostrar cómo tratar excoriaciones y 6 cortes. Decir los peligros de hacer una curación con desaseo.
2. Mostrar cómo tratar una hemorragia nasal. 7
3. Identificar y demostrar cómo se usan tres tipos de vendajes en aplicaciones diferentes las unas de las otras.
4. Hacer una lista de los materiales que 8 componen un buen botiquín de primeros auxilios. Indicar cada artículo.
5. Esterilizar cada uno de los siguientes elementos: • Pinzas. • Termómetro.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-fe43-4f9f-801e-8fced88e741b', 'AR 018', 'Aptitud física', 'AR', NULL, '1. Enumerar por lo menos 4 cosas que 4 contribuyen a un buen estado físico.
2. Demostrar cómo se hace alongamiento (estirar los músculos) adecuado de tres regiones del cuerpo: (mantener la posición
3. Hacer tres de los siguientes movimientos: • Correr o caminar rápido por 500 metros;
4. de alongamiento por los menos 15 segundos): • Piernas • Cintura • Brazos / Hombros.
5. • Salto de altura – registrar el mejor de cuatro intentos; • Saltar la cuerda por 2 minutos, sin 7 parar.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e79-ff72-4916-88ac-e0a9ca8ed805', 'AR 019', 'Gimnasta', 'AR', NULL, '1. Tener la Especialidad de Estado Físico.
2. Conocer y hacer por lo menos cinco diferentes de ejercicios de calentamiento.
3. Dirigir los ejercicios de calentamiento y alongamiento de tu unidad en, por menos, tres ocasiones diferentes.
4. Hacer con precisión los siguientes movimientos: • Girar (lateralmente) en el piso. • Dar vueltas laterales (sobre pies y tipos manos) – (“estrella”). • Hacer volatines (volteretas). • Dos tipos diferentes de salto. • Pararse de cabeza apoyándose en las manos. • Caminar sobre una viga ida y lo vuelta.
5. Participar de una prueba física compatible contigo, promovida por el Club o por el Municipio.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-0096-434b-bf09-b355e616ca14', 'AR 020', 'Cuidado de la salud', 'AR', NULL, '1. Memorizar 1 Cor. 6:19-20.
2. Describir una alimentación adecuada y enumerar los grupos de alimentos básicos.
3. Explicar por qué tu cuerpo necesita de ejercicios.
4. Registrar las horas que duermes y decir por qué necesitas descanso.
5. Explicar por qué tu cuerpo necesita aire fresco y de luz solar.
6. Explicar por qué el agua es importante para tu cuerpo y decir cuántos vasos de agua se deben tomar cada día.
7. Describir y demostrar cómo se hace una buena higiene dental.
8. Mencionar tres cosas nocivas que destruyen la salud.
9. Participar de los ejercicios físicos del Club de Aventureros o en otros lugares.', NULL, true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-0646-406d-a88f-92d2d04bf5d8', 'AR 023', 'Caminata', 'AR', NULL, '1. Aprender las reglas de oro de una caminata: • Nunca arrancar plantas vivas. • No remover cualquier tipo de placa o señalización. • Permanecer fuera de las propiedades delimitadas con un “No pasar”. • Pedir permiso antes de hacer caminatas en lugares privados. • No botar basura. • Siempre caminar acompañado. • Llevar agua siempre. • Usar zapatos y ropa apropiados. • Observar bien y hacer marcas por dónde estás yendo para no perderte. • Nunca cortar árboles o ramas. • Siempre caminar del lado izquierdo de las carreteras o avenidas.
2. Hacer una caminata por la naturaleza, coleccionando cosas interesantes como: • Una hoja (explica por qué la preferiste). • Una pluma (descubre de qué ave es). • Una piedra (aprende de qué tipo es). • Una semilla (identifica de qué planta proviene).
3. Hacer otra caminata en la que al final haya un lugar para un picnic y para juegos.
4. Participar en otra caminata, liderada por el consejero de tu unidad. Durante la excursión, participar en un safari del alfabeto, donde cada participante anota objetos de la naturaleza con cada letra del alfabeto. Ejemplo: a = arena, b = bulbo de flor, c = cascajo, d = diente de león, e = estaca, f = flor, g = girasol, h = hierba, etc.
5. Hacer una caminata larga, en la que haya por lo menos, dos paradas para descanso sin pernoctar.
6. Preparar un trabajo escrito sobre las caminatas de las que participaste al cumplir la Especialidad.', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-075f-423d-86cc-cc8cf8220e2f', 'AE 001', 'Amigo de Jesús', 'AE', NULL, '1. Contar a un amigo sobre Jesús y cuán bueno es él para ti, presenta luego, por escrito, el nombre del amigo al que le hablaste y cuenta cuál fue su reacción.
2. Invitar a un amigo a ir contigo a la Escuela Sabática en la iglesia.
3. Junto a un adulto, preparar un pequeño mensaje o una oración escrita para presentarla en tu clase de Escuela Sabática, en la reunión del Club o en la Escuela.
4. Visitar a una persona inválida o enferma, de tu comunidad, para animarla. Llevar tarjeta o dibujo hecho por ti.
5. Decir por qué se debe tratar bien a los animales.
6. Asistir a un bautismo y explicar lo que significa.
7. Explicar lo que significa ser amigo de Jesús y señalar cinco amigos de Jesús, mencionados en la Biblia.
8. Saber (y hacer) las oraciones para las comidas y para antes de dormir.
9. Ser amable y bondadoso con tu familia y amigos.
10. Participar de un proyecto de limpieza en la una comunidad.
11. Participar de tres actividades misioneras (inclusive la recolección).', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-08a2-4b2a-994e-23612b050128', 'AE 002', 'Biblia I', 'AE', NULL, '1. Poseer una Biblia identificada con tu nombre.
2. Hablar sobre el respeto que se debe tener por la Biblia y cómo manejarla adecuadamente.
3. Decir los nombres del primero y del último libro de la Biblia y quiénes los escribieron.
4. Contar o representar las siguientes historias o doctrinas bíblicas: • La creación. • El origen del pecado y de la tristeza. • Jesús me ama hoy. • Jesús viene otra vez.
5. Encontrar, leer y explicar tres de los siguientes versículos, que tratan del amor de Jesús: • Juan 3:16. • Salmos 91:11. • Juan 14:3. • Salmos 23:1. • Otro, de tu elección.
6. Hacer objetos y ropas típicas para representar una historia o parábola de la Biblia.
7. Usar una caja de arena con figuras o un franelógrafo para contar una historia bíblica de tu elección.', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-09ed-4330-a7d3-c6ebd3595142', 'AE 003', 'Biblia II', 'AE', NULL, '1. Tener la Especialidad de Biblia I 4
2. Memorizar y explicar cuatro de los siguientes versículos sobre vivir para Jesús: • Éxodo 20:11-17. • Filipenses 4:13. 5 • Filipenses 2:13. • 1 Juan 2:1 y 2. • Judas 24. • Apocalipsis 22:14. • Otro versículo de tu elección. Recitar en orden todos los libros de la
3. Biblia.', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-0b2c-4a86-a80c-baf504db0a61', 'AE 004', 'Temperancia', 'AE', NULL, '1. Leer y comentar sobre 1 Corintios 6:19, 20 5 y 1 Corintios 3:17.
2. Explicar qué es la temperancia, por qué es bueno ser temperante y lo que es el abuso de “drogas”, las adicciones y la abstinencia.
3. A través de una película, video o conversación con una enfermera, con un médico o con otro adulto, aprender
4. Entrevistar, acompañado de un adulto, a parientes o personas adultas que fumen, tomen bebidas alcohólicas, o que hayan usado drogas. Explicar por qué es más sabio no seguir el ejemplo de esas personas.
5. sobre el uso y los efectos del cigarrillo, del alcohol y las drogas.', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-0c84-4cbb-9cf5-fbc59d87a912', 'AE 005', 'Mayordomo sabio', 'AE', NULL, '1. Encontrar un texto en la Biblia que muestre a quién pertenece todo en la tierra. una concordancia bíblica.
2. Describir a un mayordomo sabio.
3. Encontrar, leer y explicar Malaquías
4. Llenar tu propio sobre de diezmos y ofrendas y entregarlo a Dios, durante momento de las ofrendas en la iglesia.
5. Hacer y decorar un recipiente especial para Usar guardar tu dinero para gastos, para ahorrar y para los diezmos y ofrendas. Aprender a registrar lo que recibes y a calcular los diezmos y las ofrendas.
6. Hacer un cartel mostrando algunas de las 3:8-10. cosas para las que tu ofrenda es usada.
7. Leer la historia bíblica de la viuda y su pequeña ofrenda. el
8. Decir cómo y por qué el mayordomo sabio cuida de sus pertenencias.', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-0d9d-4f5f-8264-95b6b4664259', 'AE 006', 'Promesas bíblicas', 'AE', NULL, '1. Describir las circunstancias en que se forma un arco iris y cuáles son los elementos que lo forman.
2. Saber contar la historia del primer arcoiris, como está narrada en Génesis 9:8-17.
3. Aprender el significado de la palabra “pacto” y relacionar por lo menos cinco sinónimos de esta palabra.
4. Encontrar en la Biblia otras dos promesas divinas que, al igual que la del arcoiris, garantizan la protección de Dios.
5. Dibujar un arco iris, con los colores correctos.
6. Presentar, por lo menos, tres promesas hechas por Cristo cuando estuvo en la tierra.
7. Explicar qué promesas hizo Dios a Josué cuando él empezó a liderar a Israel (Josué 1) y cómo esas promesas sirven para hoy.', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-0ece-4c2a-8acc-11c2d54ffbff', 'AE 007', 'Pioneros de la iglesia I', 'AE', NULL, '1. Saber el nombre de cinco pioneros 4 adventistas que trabajaron (o trabajan) en
2. Conocer la historia de, por lo menos, dos reformadores en la Edad Media.
3. Aprender un himno cristiano antiguo y saber cantarlo de memoria.
4. tu país. Contar algo sobre la experiencia misionera de cada uno de ellos', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-1011-4c64-a206-c6a6ab092585', 'AE 008', 'Pioneros de la iglesia II', 'AE', NULL, '1. Tener la Especialidad Pioneros de la 4 Iglesia I
2. Saber el nombre de por lo menos, cinco 5 pastores que pasaron por tu iglesia o distrito.
3. Aprender un himno adventista antiguo y saber cantarlo de memoria.', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.especialidades (id, codigo, nombre, area, clase_id, requisitos, logotipo, activo, created_at, updated_at) VALUES ('a3846e7a-1147-4b02-b5d3-9867b88de5f9', 'AE 009', 'Regreso de Jesús', 'AE', NULL, '1. Saber encontrar tres promesas de la 4 segunda venida de Jesús en la Biblia.
2. Representar una parábola bíblica sobre la
3. Hacer una lista de las señales de la segunda venida de Cristo, encontradas en Mateo 24:3-14.
4. La administración del Club (65 min).
5. segunda venida de Jesús.
6. ANEXOS SEMINARIO PARA LIDERAZGO REQUISITO DE LA TARJETA DE LIDERAZGO Participar del seminario de 10 horas para líderes de plan para el seminario deberá ser el siguiente:
7. La Red Familiar de Aventureros (RFA) (90 min).
8. Evangelismo juvenil (55 min). INFORMACIÓN ADICIONAL SOBRE
9. Nombre a un “oficial del día”, para que su curso horarios y secuencias del programa.
10. Ofrezca clases de buena calidad: audiovisuales, transparencias. * Es necesario recordar que el contenido del programa para que no se repitan las mismas cosas en todos los cursos. aplicación se puede mejorar, ya queel aprendizaje efectivo presentan los temas. FORMULARIO - REGISTRO Club _______________________________________________________________________ Teléfonos (____) ______________-____________ Iglesia ___________________________________________ Área (Región) ________________________________________________________________ Asociación/Misión ______________________________________ Dirección ___________________________________________________ Barrio ____________________________________ Ciudad ______________________________________________________ Correo electrónico ____________________________________________________________ Página web _________________________________________________________________ Nº de Unidades ___________ Nº de Consejeros Días de reuniones __________________ Horarios Los voluntarios ¿ya completaron el formulario Director ____________________________________________________________________ Asociados __________________________________________________________________ Secretario ___________________________________________________________________ Fecha de la fundación, con el voto de la Junta ¿Con cuántos miembros comenzó el Club? ________________________________________ Primer Director ______________________________________________________________ Primeros Asociados ___________________________________________________________ Otros Colaboradores __________________________________________________________ Pastor distrital fundador _______________________________________________________ A continuación, escriba hechos importantes haga algunas referencias históricas de la misma:
11. Mateo 11 11. Marcos 16
12. Mateo 12:1-37 12. Lucas 1
13. Mateo 13 13. Lucas 2
14. Mateo 14 14. Lucas 3:1-22
15. Mateo 15:21-39 15. Lucas 4
16. Mateo 17 16. Lucas 5
17. Mateo 18 17. Lucas 6
18. Mateo 19:13-30 18. Lucas 7
19. Mateo 20 19. Lucas 8
20. Mateo 21 20. Lucas 9 21. Mateo 22:1-21 y 34-40 21. Lucas 10:25-42 22. Mateo 24 22. Lucas 11:1-23 23. Mateo 25 23. Lucas 12:22-59 24. Mateo 26:1-46 24. Lucas 13 25. Mateo 27 25. Lucas 14 26. Mateo 28 26. Lucas 15 27. Marcos 1 27. Lucas 16 28. Marcos 2 28. Lucas 17 29. Marcos 3 29. Lucas 18 30. Marcos 4 30. Lucas 19 31. Marcos 5 JUNIO', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');


--
-- Data for Name: integrantes; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-53bb-4cb7-ae13-89a34f12b21a', 'a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'Mateo', 'Gutkowski', '2016-12-21', 'M', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-54d2-4a09-8ca6-bc5f14ec5164', 'a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'Weston', 'Ritchie', '2016-12-21', 'M', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-5585-4755-bcb9-6832abc1958b', 'a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'Cicero', 'Runte', '2016-12-21', 'M', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-5654-451d-a9c0-960c4cfcda1c', 'a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'Garret', 'Nader', '2016-12-21', 'M', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-571e-475a-a3d0-69f4a6ce4214', 'a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'Garrett', 'Spencer', '2016-12-21', 'M', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-57d8-45e2-8079-d581b305da1c', 'a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'Orlando', 'Greenholt', '2016-12-21', 'M', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-5899-48dd-aaa5-d3f4c1aaad52', 'a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'Benny', 'Ward', '2016-12-21', 'M', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-596a-41d0-8577-d96f8f95249f', 'a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'Jaylon', 'Hyatt', '2016-12-21', 'M', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-f962-4872-950c-062c72edfe66', 'a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'Rebeca', 'Bosco', '2016-12-21', 'F', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-fa30-4bb8-82e9-e1dae8aa2365', 'a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'Cora', 'Sipes', '2016-12-21', 'F', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-fae1-4538-84fb-ca619d88b811', 'a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'Erika', 'Jerde', '2016-12-21', 'F', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-fb91-412c-9d29-5b2ba4efdf5b', 'a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'Dannie', 'Stark', '2016-12-21', 'F', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-fc39-4db3-843b-a458f06fc821', 'a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'Nia', 'Gislason', '2016-12-21', 'F', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-fce7-4c2b-8207-5296a15631d3', 'a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'Mia', 'Kuvalis', '2016-12-21', 'F', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-fd95-4a5d-a6c3-12c6ac51214f', 'a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'Kelsie', 'Prohaska', '2016-12-21', 'F', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-fe4e-4777-9261-dea413cdc3af', 'a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'Rubie', 'Rath', '2016-12-21', 'F', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6b-f7c3-40c3-a367-861bfcd8fd2d', 'a3846e6b-f343-4535-8535-801ab9c28955', 'Noble', 'Nolan', '2015-12-21', 'M', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6b-f960-42ff-bf64-44aecc782ff9', 'a3846e6b-f343-4535-8535-801ab9c28955', 'Royal', 'Lebsack', '2015-12-21', 'M', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6b-fad2-480e-8b5b-23da45abc7cf', 'a3846e6b-f343-4535-8535-801ab9c28955', 'Darrell', 'Hoeger', '2015-12-21', 'M', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6b-fbf3-428d-948a-d8d729e05dac', 'a3846e6b-f343-4535-8535-801ab9c28955', 'Willy', 'Heathcote', '2015-12-21', 'M', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6b-fd2b-4890-97ef-4ec35b8650e1', 'a3846e6b-f343-4535-8535-801ab9c28955', 'Lorenza', 'Ankunding', '2015-12-21', 'M', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6b-fe85-47c8-b93c-1242814f0d43', 'a3846e6b-f343-4535-8535-801ab9c28955', 'Bernard', 'Sporer', '2015-12-21', 'M', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-0010-4d3c-95e3-5ece6137bc8b', 'a3846e6b-f343-4535-8535-801ab9c28955', 'Golden', 'Kris', '2015-12-21', 'M', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-026a-45ad-a528-7aa82093000a', 'a3846e6b-f343-4535-8535-801ab9c28955', 'Maximillian', 'Gibson', '2015-12-21', 'M', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-aecf-41e2-a716-f2cd6ed9302e', 'a3846e6c-ac01-4054-87a5-a190c705ba16', 'Hope', 'Jaskolski', '2015-12-21', 'F', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-afc6-40b0-bf41-5ca046387e51', 'a3846e6c-ac01-4054-87a5-a190c705ba16', 'Pink', 'Hauck', '2015-12-21', 'F', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-b07f-4a0e-8f4c-8bab5cde95c7', 'a3846e6c-ac01-4054-87a5-a190c705ba16', 'Priscilla', 'Mitchell', '2015-12-21', 'F', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-b166-4635-85fa-19dfc0750e25', 'a3846e6c-ac01-4054-87a5-a190c705ba16', 'Leilani', 'Bosco', '2015-12-21', 'F', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-b22d-4e89-aa7e-9ca70fa9a93b', 'a3846e6c-ac01-4054-87a5-a190c705ba16', 'Malvina', 'Turcotte', '2015-12-21', 'F', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-b2dd-4417-bd9f-ffd24437effc', 'a3846e6c-ac01-4054-87a5-a190c705ba16', 'Providenci', 'O''Reilly', '2015-12-21', 'F', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-b398-4455-bf9b-13fb3611be30', 'a3846e6c-ac01-4054-87a5-a190c705ba16', 'Abigale', 'Robel', '2015-12-21', 'F', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-b465-490f-83c1-f3f53c1ad52d', 'a3846e6c-ac01-4054-87a5-a190c705ba16', 'Aubree', 'Purdy', '2015-12-21', 'F', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6d-a445-4d19-8439-70f1b9969c4e', 'a3846e6d-a20b-4615-9700-31137fd28c10', 'Jayce', 'Lubowitz', '2014-12-21', 'M', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6d-a4ff-455c-8c6c-db1b75a29ec6', 'a3846e6d-a20b-4615-9700-31137fd28c10', 'Trever', 'Crona', '2014-12-21', 'M', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6d-a5ca-4714-9f0d-114d2c9e0722', 'a3846e6d-a20b-4615-9700-31137fd28c10', 'Nat', 'Rutherford', '2014-12-21', 'M', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6d-a67a-4fba-afbc-27ab704e530a', 'a3846e6d-a20b-4615-9700-31137fd28c10', 'Ethan', 'Kling', '2014-12-21', 'M', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6d-a74b-4fc9-8637-8e5aff03c55b', 'a3846e6d-a20b-4615-9700-31137fd28c10', 'Sage', 'Rohan', '2014-12-21', 'M', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6d-a80c-47ce-9dc0-6cf1b5bce4ea', 'a3846e6d-a20b-4615-9700-31137fd28c10', 'Zachary', 'Gleason', '2014-12-21', 'M', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6d-a8ca-42ef-b9a6-cb380dd6d0c5', 'a3846e6d-a20b-4615-9700-31137fd28c10', 'Arden', 'Jaskolski', '2014-12-21', 'M', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6d-a98b-4f64-9663-e9fd175a0a13', 'a3846e6d-a20b-4615-9700-31137fd28c10', 'Eldred', 'Rolfson', '2014-12-21', 'M', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6e-4623-4f86-959f-afc63484808e', 'a3846e6e-43e1-4258-80f4-35b008b06070', 'Queen', 'Carroll', '2014-12-21', 'F', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6e-46d1-4701-b437-e2634863b10f', 'a3846e6e-43e1-4258-80f4-35b008b06070', 'Susana', 'Schaefer', '2014-12-21', 'F', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6e-477e-4f0a-8645-3c9ec4a85c8e', 'a3846e6e-43e1-4258-80f4-35b008b06070', 'Lina', 'Keeling', '2014-12-21', 'F', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6e-4844-4ca7-afc2-ec4dacef3e55', 'a3846e6e-43e1-4258-80f4-35b008b06070', 'Alana', 'Stoltenberg', '2014-12-21', 'F', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6e-48ff-4ce4-825b-3b5094139282', 'a3846e6e-43e1-4258-80f4-35b008b06070', 'Maymie', 'Sauer', '2014-12-21', 'F', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6e-49a6-4a49-a9e2-ca275db9e040', 'a3846e6e-43e1-4258-80f4-35b008b06070', 'Tara', 'Mitchell', '2014-12-21', 'F', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6e-4a4d-4ea5-b6c7-42a1a0e81c53', 'a3846e6e-43e1-4258-80f4-35b008b06070', 'Janessa', 'Lehner', '2014-12-21', 'F', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6e-4ae5-4189-bb7b-dfd025888e72', 'a3846e6e-43e1-4258-80f4-35b008b06070', 'Violet', 'Funk', '2014-12-21', 'F', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-43df-4700-820f-f5cfefff2120', 'a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'Javier', 'Bahringer', '2013-12-21', 'M', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-4492-4358-b6ee-9230529cb1d3', 'a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'Henri', 'Mohr', '2013-12-21', 'M', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-453e-4f2c-af66-6c6f25e92367', 'a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'Gunnar', 'Dare', '2013-12-21', 'M', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-460a-46a6-af4b-b4393666f9b9', 'a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'Rod', 'Wuckert', '2013-12-21', 'M', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-46dd-4522-8ad8-95863ed0b9bb', 'a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'Orion', 'VonRueden', '2013-12-21', 'M', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-4795-4ba9-8ca0-24a4f1a06077', 'a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'Silas', 'Marvin', '2013-12-21', 'M', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-4842-4838-97b4-a4f7eea1d0df', 'a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'Dayne', 'Wehner', '2013-12-21', 'M', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-48f1-40d1-8289-729c6d13ec90', 'a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'Rahul', 'Kuphal', '2013-12-21', 'M', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-e710-409b-b430-eda7713abbfb', 'a3846e6f-e4e0-426b-9357-baefa92783ec', 'Calista', 'Bartell', '2013-12-21', 'F', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-e7b4-4184-adf9-b3c8e4184773', 'a3846e6f-e4e0-426b-9357-baefa92783ec', 'Melisa', 'Walker', '2013-12-21', 'F', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-e86c-4e8e-a057-68a79d199d7c', 'a3846e6f-e4e0-426b-9357-baefa92783ec', 'Cassie', 'Ebert', '2013-12-21', 'F', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-e934-4862-998d-5286d33d1a96', 'a3846e6f-e4e0-426b-9357-baefa92783ec', 'Margret', 'Bashirian', '2013-12-21', 'F', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-ea04-494e-a7be-55a7097f16e5', 'a3846e6f-e4e0-426b-9357-baefa92783ec', 'Electa', 'Kemmer', '2013-12-21', 'F', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-eabe-4a25-a5c0-d6847ac1039a', 'a3846e6f-e4e0-426b-9357-baefa92783ec', 'Isabell', 'Welch', '2013-12-21', 'F', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-eb68-4074-8257-d19410a102fa', 'a3846e6f-e4e0-426b-9357-baefa92783ec', 'Alanna', 'Powlowski', '2013-12-21', 'F', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-ec1f-42b8-b352-b33b520b61ee', 'a3846e6f-e4e0-426b-9357-baefa92783ec', 'Eliza', 'Kessler', '2013-12-21', 'F', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e70-d8a8-4ad9-bc20-e62716e9ce68', 'a3846e70-d640-4ad0-897f-bf4af2e1640c', 'Devon', 'Stehr', '2012-12-21', 'M', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e70-d98f-46f5-933a-94284111963d', 'a3846e70-d640-4ad0-897f-bf4af2e1640c', 'Kenyon', 'Reynolds', '2012-12-21', 'M', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e70-da41-4c37-9afb-9f301f01b162', 'a3846e70-d640-4ad0-897f-bf4af2e1640c', 'Haleigh', 'Goodwin', '2012-12-21', 'M', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e70-db08-4c05-9cce-18486b2a5ac1', 'a3846e70-d640-4ad0-897f-bf4af2e1640c', 'Rolando', 'Rath', '2012-12-21', 'M', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e70-dbb5-43fd-8163-26a08ca22250', 'a3846e70-d640-4ad0-897f-bf4af2e1640c', 'Derick', 'Schamberger', '2012-12-21', 'M', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e70-dc7a-42bf-aee8-5c21bf07f05c', 'a3846e70-d640-4ad0-897f-bf4af2e1640c', 'Wallace', 'Sanford', '2012-12-21', 'M', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e70-dd3b-40c0-a119-c54285547c48', 'a3846e70-d640-4ad0-897f-bf4af2e1640c', 'Demond', 'Kuvalis', '2012-12-21', 'M', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e70-dde5-409b-8601-5fceaaf7c99a', 'a3846e70-d640-4ad0-897f-bf4af2e1640c', 'Samir', 'Kub', '2012-12-21', 'M', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e71-7d25-4b34-8d19-866d4c457e85', 'a3846e71-7a7c-49e8-95e9-345422757341', 'Chanelle', 'Dicki', '2012-12-21', 'F', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e71-7e07-440e-b07b-b7ef542d8a30', 'a3846e71-7a7c-49e8-95e9-345422757341', 'Brittany', 'Keebler', '2012-12-21', 'F', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e71-7ec4-4305-afac-868ba728defe', 'a3846e71-7a7c-49e8-95e9-345422757341', 'Golda', 'Rippin', '2012-12-21', 'F', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e71-7f8d-4cec-9217-c522263259d1', 'a3846e71-7a7c-49e8-95e9-345422757341', 'Liza', 'Wolff', '2012-12-21', 'F', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e71-804d-435b-9d53-e3931d0e759b', 'a3846e71-7a7c-49e8-95e9-345422757341', 'Alison', 'Kihn', '2012-12-21', 'F', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e71-80f3-4164-93e6-7e6ecb632702', 'a3846e71-7a7c-49e8-95e9-345422757341', 'Lavonne', 'West', '2012-12-21', 'F', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e71-819e-410d-9f4c-4f48310910d4', 'a3846e71-7a7c-49e8-95e9-345422757341', 'Haven', 'Bartell', '2012-12-21', 'F', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e71-8257-47eb-a545-b2ed1719abf3', 'a3846e71-7a7c-49e8-95e9-345422757341', 'Katharina', 'Mayer', '2012-12-21', 'F', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e72-7096-4c5c-84e2-fb4214e76ff6', 'a3846e72-6e67-468e-8536-3c475a990cb6', 'Elwin', 'Kassulke', '2011-12-21', 'M', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e72-7139-436d-9a09-4069bd056491', 'a3846e72-6e67-468e-8536-3c475a990cb6', 'Ronaldo', 'Lowe', '2011-12-21', 'M', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e72-71d7-46fd-8fb2-c191ab1435dc', 'a3846e72-6e67-468e-8536-3c475a990cb6', 'Reggie', 'Abernathy', '2011-12-21', 'M', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e72-7280-4df1-b737-55e6da4f1e0e', 'a3846e72-6e67-468e-8536-3c475a990cb6', 'Tony', 'Parisian', '2011-12-21', 'M', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e72-7343-47fd-912b-b70a7cd6dac6', 'a3846e72-6e67-468e-8536-3c475a990cb6', 'Marley', 'Wunsch', '2011-12-21', 'M', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e72-740f-42a4-851d-445131694da0', 'a3846e72-6e67-468e-8536-3c475a990cb6', 'Fredy', 'Mraz', '2011-12-21', 'M', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e72-7532-4f67-b40d-423169a1263b', 'a3846e72-6e67-468e-8536-3c475a990cb6', 'Tyree', 'Gibson', '2011-12-21', 'M', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e72-75e5-468b-8c27-655241d005e9', 'a3846e72-6e67-468e-8536-3c475a990cb6', 'D''angelo', 'Breitenberg', '2011-12-21', 'M', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e73-1592-4072-94bf-316e043f4a51', 'a3846e73-134b-460c-b7e3-1a55828581fa', 'Monique', 'Mertz', '2011-12-21', 'F', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e73-1644-4071-bef9-48982c826bc0', 'a3846e73-134b-460c-b7e3-1a55828581fa', 'Georgiana', 'Harber', '2011-12-21', 'F', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e73-171a-40aa-9470-d45b3dee28a1', 'a3846e73-134b-460c-b7e3-1a55828581fa', 'Lexi', 'Boyer', '2011-12-21', 'F', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e73-17e8-4a56-87ad-ceeef43112b9', 'a3846e73-134b-460c-b7e3-1a55828581fa', 'Kiana', 'Stanton', '2011-12-21', 'F', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e73-18aa-401a-b6df-8f464d354783', 'a3846e73-134b-460c-b7e3-1a55828581fa', 'Lizeth', 'Stamm', '2011-12-21', 'F', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e73-1965-4e47-8a87-5a280bdbb1ad', 'a3846e73-134b-460c-b7e3-1a55828581fa', 'Briana', 'Conroy', '2011-12-21', 'F', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e73-1a19-4f98-a8a0-3f511999173b', 'a3846e73-134b-460c-b7e3-1a55828581fa', 'Elyssa', 'Bradtke', '2011-12-21', 'F', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e73-1aba-4bad-a722-8b5a60c70ab2', 'a3846e73-134b-460c-b7e3-1a55828581fa', 'Christy', 'Marks', '2011-12-21', 'F', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e74-083a-4b21-92d7-97b55406dbb3', 'a3846e74-055d-4123-856c-a410a2ef95db', 'Keyon', 'Vandervort', '2020-12-21', 'M', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e74-aa69-42b7-8f96-0bb8ce1f211d', 'a3846e74-a7ab-483d-8486-bc7a49b7f6b4', 'Florence', 'Langworth', '2020-12-21', 'F', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e75-9af1-4afb-8789-3bf39cfaa07b', 'a3846e75-9720-4547-baf1-4575425963a6', 'Roman', 'Hagenes', '2019-12-21', 'M', true, '2026-12-21 17:24:02', '2026-12-21 17:24:02', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e76-4c27-4853-8069-20de9f4cb487', 'a3846e76-470b-48b9-85dc-ce3db2ffff15', 'Augusta', 'Anderson', '2019-12-21', 'F', true, '2026-12-21 17:24:02', '2026-12-21 17:24:02', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e77-6252-4e8d-9bbb-3a9c360951f9', 'a3846e77-5f53-4750-9e14-989bbed442f1', 'Jermain', 'D''Amore', '2018-12-21', 'M', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e78-1196-4e17-9b8c-eac73b104d7a', 'a3846e78-0f44-4031-baff-ae0d76583f75', 'Lina', 'Ferry', '2018-12-21', 'F', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e79-2266-47b2-b307-2ec276c2e36b', 'a3846e79-1ce9-4e29-9ec3-c354604ff553', 'Carlo', 'DuBuque', '2017-12-21', 'M', true, '2026-12-21 17:24:04', '2026-12-21 17:24:04', NULL);
INSERT INTO public.integrantes (id, unidad_id, nombre, apellido, fecha_nacimiento, genero, activo, created_at, updated_at, created_by) VALUES ('a3846e79-cd67-4af0-8b0a-8141c0f9c6d9', 'a3846e79-cb17-46bb-aa2c-46eee78ee73d', 'Zoey', 'Russel', '2017-12-21', 'F', true, '2026-12-21 17:24:04', '2026-12-21 17:24:04', NULL);


--
-- Data for Name: migrations; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.migrations (id, migration, batch) VALUES (1, '2024_01_01_000001_create_clubes_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (2, '2024_01_01_000002_create_usuarios_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (3, '2024_01_01_000003_create_clases_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (4, '2024_01_01_000004_create_unidades_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (5, '2024_01_01_000005_create_consejeros_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (6, '2024_01_01_000006_create_integrantes_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (7, '2024_01_01_000007_create_poas_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (8, '2024_01_01_000008_create_poa_directiva_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (9, '2024_01_01_000009_create_poa_actividades_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (10, '2024_01_01_000010_create_especialidades_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (11, '2024_01_01_000011_create_poa_actividad_responsables_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (12, '2024_01_01_000012_create_poa_actividad_detalles_table', 1);
INSERT INTO public.migrations (id, migration, batch) VALUES (13, '2024_01_01_000013_add_created_by_to_unidades_integrantes', 1);


--
-- Data for Name: poa_actividad_detalles; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: poa_actividad_responsables; Type: TABLE DATA; Schema: public; Owner: -
--



--
-- Data for Name: poa_actividades; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-68b0-4a0a-9f32-c82284d70f2c', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'enero', 31, NULL, 'Lanzamiento Promocional/Stand al final el programa JA', 'directiva', NULL, 350.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-69cf-4bcb-bf75-428c8e1368b1', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'febrero', 2, 7, 'Escuela Cristiana de Vacaciones/Incripciones presenciales', 'ministerio_infantil', 'Apoyo al Ministerio Infantil', 20.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-6a8d-43d9-9d86-b6b14bbdeef7', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'febrero', 14, NULL, 'Apertura de Club', 'general', NULL, 350.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-6bbb-4301-8b71-20f921cd30d4', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'febrero', 15, NULL, 'Apertura de actividades regulares', 'instructor', NULL, 150.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-6dad-44c6-9471-a3a416542ef5', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'febrero', 19, 28, '10 dias de oracion y ayuno', 'directiva', 'Patio de iglesia', 150.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-6ea9-4cc2-a4f5-d3de7d6c2f93', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'febrero', 22, NULL, 'Actividades regulares', 'instructor', 'Patio de iglesia', 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-6fbc-4ed7-ab0c-fdc6dc3c6b54', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'febrero', 28, NULL, 'Open Rigel', 'general', 'Patio de iglesia', 150.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-70a7-40d5-b9b9-fb2ba2878eb6', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'marzo', 1, NULL, 'MCA|AVT-CQT por un día', 'directiva', NULL, 150.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-71c2-4ce9-a706-2211698020e6', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'marzo', 7, NULL, '1ra Reunión de Red Familiar', 'directiva', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-728e-4676-9abf-abc40d8dd613', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'marzo', 15, NULL, 'Apertura de clases biblicas y actividades regulares', 'instructor', 'Iglesia', 150.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7352-4a2c-80ac-a1b4c8d52dfb', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'marzo', 22, NULL, 'Actividades regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7409-4b83-84bb-880d70820033', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'marzo', 24, NULL, 'AVT|Webinar para Red Familiar', 'general', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-74bb-45d3-9f57-c8c289437555', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'marzo', 29, NULL, 'Dia Libre - actividades regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7581-4629-ab37-fa62e1995c3d', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'marzo', 29, NULL, 'Semana Santa', 'ministerio_infantil', NULL, 250.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-763f-4922-b728-7d90adf6c368', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'abril', 4, NULL, 'Bendición de la Familia', 'directiva', 'Primer piso - Culto Divino', 150.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7702-49b1-901a-6f01c419facd', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'abril', 5, NULL, 'Actividades regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-77d6-4fec-85f9-8ca330834a3c', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'abril', 12, NULL, 'Actividades regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-78de-4590-807a-ee788cb09967', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'abril', 19, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7990-42dc-b9eb-eef260470574', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'abril', 25, NULL, 'Admisión de Pañoleta', 'directiva', '1er.  Piso/tarde', 250.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7a53-462e-a3a2-47137a770c83', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'abril', 25, NULL, 'MCA|Encuentro de GP MCA regional', 'general', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7b0f-4639-97f0-6cc7eb725ab0', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'abril', 26, NULL, 'Dia Libre - actividades regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7bcb-4c68-b166-56a1d8b58654', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'mayo', 3, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7c8f-4352-b48e-9cc08e637020', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'mayo', 9, NULL, '2da Reunion de Red Familiar', 'directiva', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7d5d-45cd-8263-57536631716f', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'mayo', 10, NULL, 'LIBRE- DÍA DE LA MADRE', 'general', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7e08-4de0-ada6-b8903b7e0445', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'mayo', 15, NULL, 'AVT| Recepcion de Sábado AVT y Red Familiar', 'general', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7ef1-4919-b645-19257f147c8e', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'mayo', 16, NULL, 'Sábado del Niño y día del aventurero', 'directiva', NULL, 300.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-7fa5-4b69-9a1d-a7a4637a139d', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'mayo', 17, NULL, 'AVT|Encuentro AVT y Red Familiar regional', 'general', NULL, 100.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8065-4b36-8eec-a4502f6f9586', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'mayo', 24, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-811b-4a73-9878-5ef5b13a8eca', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'mayo', 31, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-81ca-4450-af66-f7ddd68a498b', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'junio', 7, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8284-4728-8460-dd34ad3c13d2', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'junio', 13, NULL, '3da Reunion de Red Familiar', 'directiva', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-834b-4ebd-9891-37367ff58d54', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'junio', 14, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8404-4bfa-b873-730b77f697af', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'junio', 1, NULL, 'Aniversario Club de Aventureros Rigel - 21 años', 'general', NULL, 100.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-84c3-4173-a598-61bf148860c9', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'junio', 16, NULL, 'AVT|Webinar para Red Familiar', 'general', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-857c-4d63-9ea7-27f75a1cc8ab', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'junio', 21, NULL, 'Libre (Día del padre)', 'directiva', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-862e-4548-b3a6-53cf0edf6cbd', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'junio', 28, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-86df-45da-88c3-4d0a2129a537', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'julio', 5, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8799-4176-8688-da8f9f595feb', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'julio', 11, NULL, '4da Reunion de Red Familiar', 'directiva', NULL, 20.00, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8846-4b75-95a1-e9c5cce1bcbb', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'julio', 5, 18, 'Misión Caleb Alfa (Caleb de la Pañoleta)', 'directiva', NULL, 150.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8914-4fbc-a392-4abefdb71817', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'julio', 19, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-89f2-47e7-b1c0-23587d1af307', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'julio', 26, NULL, 'Libre', 'directiva', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8ae5-4f76-b0b5-efa9b0699430', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'julio', 24, NULL, 'Misión Caleb UPN (Omega)', 'general', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8bac-46e0-a1f9-327ba4b2ab26', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'agosto', 2, NULL, 'Libre', 'general', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8c59-45aa-81e6-1462f3a8e48a', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'agosto', 8, NULL, '5ta Reunion de Red Familiar', 'general', NULL, 20.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8d06-47fd-aa4b-004a6d35e12c', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'agosto', 9, NULL, 'Actividades Regulares', 'instructor', NULL, 20.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8dc3-415e-bb40-6904cd9260e0', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'agosto', 16, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8e76-41d5-bf5c-14621fb376f6', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'agosto', 22, NULL, 'Proyecto “Basta de silencio”', 'general', NULL, 100.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8f3b-4613-8b06-3c12e3789732', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'agosto', 23, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-8ff7-4a4b-948d-b4d98f69b509', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'agosto', 24, 29, 'Semana de Mayordomía Kids (AVT-MI)', 'ministerio_infantil', NULL, 200.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-909c-41f5-afa1-76471533f9cf', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'agosto', 29, NULL, 'I Investidura de Especialidades', 'directiva', 'Tarde', 300.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-914c-41e7-8823-06842ef982c9', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'agosto', 30, NULL, 'Libre', 'general', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-91f0-4f05-bbf2-359b63796612', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'septiembre', 6, NULL, 'Actividades Regulares', 'instructor', NULL, 20.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-92aa-4e1a-9ef3-c6fa680b3539', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'septiembre', 8, NULL, 'AVT|Webinar para Red Familiar', 'general', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9355-4d79-accd-3c4c1d3251e1', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'septiembre', 12, NULL, '6ta Reunion de Red Familiar', 'general', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9404-4275-8937-8547292c7660', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'septiembre', 14, 18, 'Evangelismo Primavera - Nuevas Generaciones', 'directiva', NULL, 100.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-94c2-4d41-8803-421779e87267', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'septiembre', 20, 26, 'Semana de la Esperanza', 'general', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-956e-4a26-a3d1-ddf19f92526c', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'septiembre', 27, NULL, 'Libre', 'directiva', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9651-4388-b10c-333357f9c995', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'octubre', 2, 4, '8vo Aventuri APCE', 'general', NULL, 900.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9717-4f40-b057-4c286137473f', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'octubre', 10, NULL, '7va Reunión de Red Familiar', 'directiva', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-97cd-4416-a992-1a56ebb08a64', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'octubre', 17, NULL, 'Impacto Esperanza', 'directiva', NULL, 50.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9896-4803-ad90-898ec115a968', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'octubre', 25, NULL, 'MCA|Maranata Faith cqt,avt', 'directiva', NULL, 20.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-995f-4b23-83af-4dd4c301606a', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'octubre', 25, NULL, 'Dia Rigel', 'general', NULL, 100.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9a2a-485b-b47f-ca29c6076bad', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'noviembre', 1, NULL, 'Dia libre', 'directiva', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9ad8-4214-965e-6b781c93ea7f', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'noviembre', 8, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9b90-4a00-9fc2-17ea3505c6e8', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'noviembre', 14, NULL, '9na Reunión de Red Familiar', 'directiva', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9c6b-47d8-8f13-d978d0b86e55', 'a3846e7b-6340-4b85-984d-9409188bd650', 'regular', 'noviembre', 15, NULL, 'Actividades Regulares', 'instructor', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9d18-4121-9257-713f77dbf5cb', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'noviembre', 22, 27, 'Evaluaciones', 'directiva', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9dca-4dc5-ab27-57ae1a10771e', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'noviembre', 28, NULL, 'Investidura de especialidades', 'directiva', NULL, 300.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9e72-45cc-834d-dcf66ee485d0', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'diciembre', 5, NULL, 'Clausura y Acción de Gracias 2026', 'general', NULL, 200.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9f14-47da-8513-7f06bb866d1d', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'diciembre', 12, NULL, 'Aniversario', 'general', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-9fc9-4175-8a20-6295f8a17604', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'diciembre', 20, NULL, 'Clausura', 'general', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');
INSERT INTO public.poa_actividades (id, poa_id, tipo, mes, dia_inicio, dia_fin, nombre, responsable_clave, detalle, presupuesto_estimado, created_at, updated_at) VALUES ('a3846e7b-a077-47e3-965b-87d5dbb28200', 'a3846e7b-6340-4b85-984d-9409188bd650', 'general', 'diciembre', 1, NULL, 'Programa “Más amor en Navidad”', 'general', NULL, 0.00, '2026-12-21 17:24:06', '2026-12-21 17:24:06');


--
-- Data for Name: poa_directiva; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.poa_directiva (id, poa_id, cargo, usuario_id, created_at, updated_at) VALUES ('a3846e7b-6517-41f6-b58e-4cb6ca5c0020', 'a3846e7b-6340-4b85-984d-9409188bd650', 'directora', 'a3846e7a-6aeb-4b5a-b8bc-5d3d1669080a', '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_directiva (id, poa_id, cargo, usuario_id, created_at, updated_at) VALUES ('a3846e7b-6640-495d-8d80-af924f783bca', 'a3846e7b-6340-4b85-984d-9409188bd650', 'asociada', 'a3846e7a-b933-4820-8c1a-943451dd7ae5', '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_directiva (id, poa_id, cargo, usuario_id, created_at, updated_at) VALUES ('a3846e7b-6703-406c-b4cd-7e349dd0cd37', 'a3846e7b-6340-4b85-984d-9409188bd650', 'secretaria', 'a3846e7b-0886-4127-bc13-80e9e2631ed1', '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.poa_directiva (id, poa_id, cargo, usuario_id, created_at, updated_at) VALUES ('a3846e7b-67b6-4fd0-85c1-a08e662500ed', 'a3846e7b-6340-4b85-984d-9409188bd650', 'tesorera', 'a3846e7b-60f7-4dc1-9f27-80a0df44cfc5', '2026-12-21 17:24:05', '2026-12-21 17:24:05');


--
-- Data for Name: poas; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.poas (id, club_id, anio, objetivo, meta_participantes, meta_miembros, meta_estudiantes_biblia, meta_bautismos, estado, created_at, updated_at) VALUES ('a3846e7b-6340-4b85-984d-9409188bd650', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', 2026, 'EL CLUB DE AVENTUREROS RIGEL TIENE COMO ENFOQUE PRIMORDIAL LA SALVACIÓN DE LOS NIÑOS ENTRE 6 A 9 AÑOS A TRAVES DE JESUCRISTO.', 100, 80, 40, 8, 'borrador', '2026-12-21 17:24:05', '2026-12-21 17:24:05');


--
-- Data for Name: unidades; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-4acf-4d25-80c7-8c4d0d1669d5', 'a3846e69-a9f1-475c-a461-d3c0da3ea729', 'Amigo Hombres', 'H', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e6a-f6d2-4321-a8e9-76bb3fbe9aa0', 'a3846e69-a9f1-475c-a461-d3c0da3ea729', 'Amigo Mujeres', 'M', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e6b-f343-4535-8535-801ab9c28955', 'a3846e6b-4f3a-4bb8-a8af-dfc99412d8d0', 'Compañero Hombres', 'H', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e6c-ac01-4054-87a5-a190c705ba16', 'a3846e6b-4f3a-4bb8-a8af-dfc99412d8d0', 'Compañero Mujeres', 'M', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e6d-a20b-4615-9700-31137fd28c10', 'a3846e6d-056c-44a6-b7f6-13a278744ebe', 'Explorador Hombres', 'H', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e6e-43e1-4258-80f4-35b008b06070', 'a3846e6d-056c-44a6-b7f6-13a278744ebe', 'Explorador Mujeres', 'M', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-41aa-4dcf-98da-52d7911c08f6', 'a3846e6e-9d7d-4139-9532-9a6a8366f225', 'Pionero Hombres', 'H', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e6f-e4e0-426b-9357-baefa92783ec', 'a3846e6e-9d7d-4139-9532-9a6a8366f225', 'Pionero Mujeres', 'M', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e70-d640-4ad0-897f-bf4af2e1640c', 'a3846e70-3a51-4aa8-9096-d0a6cbb5c8b2', 'Excursionista Hombres', 'H', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e71-7a7c-49e8-95e9-345422757341', 'a3846e70-3a51-4aa8-9096-d0a6cbb5c8b2', 'Excursionista Mujeres', 'M', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e72-6e67-468e-8536-3c475a990cb6', 'a3846e71-d11d-4cde-ada4-4b50e5a0a166', 'Guía Hombres', 'H', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e73-134b-460c-b7e3-1a55828581fa', 'a3846e71-d11d-4cde-ada4-4b50e5a0a166', 'Guía Mujeres', 'M', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e74-055d-4123-856c-a410a2ef95db', 'a3846e73-68d6-4f22-8396-1b7bc1fd336a', 'Abejitas Hombres', 'H', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e74-a7ab-483d-8486-bc7a49b7f6b4', 'a3846e73-68d6-4f22-8396-1b7bc1fd336a', 'Abejitas Mujeres', 'M', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e75-9720-4547-baf1-4575425963a6', 'a3846e74-f988-4ffe-be3f-4dc497011b83', 'Rayitos Hombres', 'H', true, '2026-12-21 17:24:02', '2026-12-21 17:24:02', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e76-470b-48b9-85dc-ce3db2ffff15', 'a3846e74-f988-4ffe-be3f-4dc497011b83', 'Rayitos Mujeres', 'M', true, '2026-12-21 17:24:02', '2026-12-21 17:24:02', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e77-5f53-4750-9e14-989bbed442f1', 'a3846e76-a61e-4acb-a8bf-f61419c49d3f', 'Constructores Hombres', 'H', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e78-0f44-4031-baff-ae0d76583f75', 'a3846e76-a61e-4acb-a8bf-f61419c49d3f', 'Constructores Mujeres', 'M', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e79-1ce9-4e29-9ec3-c354604ff553', 'a3846e78-68b3-4c4e-a5f3-ed0b081371eb', 'Manos Ayudadoras Hombres', 'H', true, '2026-12-21 17:24:04', '2026-12-21 17:24:04', NULL);
INSERT INTO public.unidades (id, clase_id, nombre, tipo, activo, created_at, updated_at, created_by) VALUES ('a3846e79-cb17-46bb-aa2c-46eee78ee73d', 'a3846e78-68b3-4c4e-a5f3-ed0b081371eb', 'Manos Ayudadoras Mujeres', 'M', true, '2026-12-21 17:24:04', '2026-12-21 17:24:04', NULL);


--
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: -
--

INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e68-b1ba-4f89-8ee2-5d23cf1c7d14', 'Admin', 'General', 'admin@rigel.org', '$2y$12$XqNrHoGFL4lr35NsJUD6MukEgG9b/KAUtcT3SuLEBVog.dfkd7mzq', 'ADMIN', NULL, '+1 (920) 855-5338', true, '2026-12-21 17:23:53', '2026-12-21 17:23:53');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e69-07b1-45a0-b778-f08a8550d081', 'Directora', 'Aventureros', 'director-aventureros@rigel.org', '$2y$12$b6fWTaJT0gmvzqIlbynBoeCWGuTWY/sWENlcau1dEWUZvpsTAB6JO', 'DIRECTOR', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '346-282-9372', true, '2026-12-21 17:23:53', '2026-12-21 17:23:53');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e69-581a-4fb2-b5a8-1b3d25ceccab', 'Director', 'Conquistadores', 'director-conquistadores@rigel.org', '$2y$12$vpdNDW0oWlPt4LpJXOPDjeru1VjqtXqRqZDemZ58UKKntnEWGspCK', 'DIRECTOR', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1-341-692-2236', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e69-a861-4cd7-9965-ec4c3fd6d90b', 'Instructor', 'amigo', 'instructor-amigo@rigel.org', '$2y$12$aH5c3A./4VhX6Uc3Wg1cvuWBOew.ZM1O75aeR9f8B4zm9g5HvJ5rm', 'INSTRUCTOR', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '713-655-9484', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e69-f9c9-42a6-a85d-dcc796e618ad', 'Consejero', 'amigo-hombres-1', 'consejero-amigo-hombres-1@rigel.org', '$2y$12$Ju4Sk8NqwWfF4i7ZQeJnzeVBit953UemSWJYOvOLgsaX4qqKqIi8y', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1.689.426.4002', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6a-4959-4ae0-a9f1-8894e110644b', 'Consejero', 'amigo-hombres-2', 'consejero-amigo-hombres-2@rigel.org', '$2y$12$oRNRq74cCCQZ/YBqJJl4IehYw9o2CwXTT79CLFCc9dEfsSlolVELe', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1-573-983-7764', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6a-a7e2-4cba-9b9d-f8febe046057', 'Consejero', 'amigo-mujeres-1', 'consejero-amigo-mujeres-1@rigel.org', '$2y$12$vVYIHlLkT8z7G0UpUachOO.ddUtietq6Jr7uwoamNhA1DdIGDHP2y', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '231.397.9434', true, '2026-12-21 17:23:54', '2026-12-21 17:23:54');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6a-f5f7-4534-afb4-ed57b114df41', 'Consejero', 'amigo-mujeres-2', 'consejero-amigo-mujeres-2@rigel.org', '$2y$12$CVI3MwNSjmZGYexydrGoiOfusZSnVBwSgCw6IadlKH7ED3b7vt9ym', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+17204650988', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6b-4e46-4276-bf1a-a7eb32c38d54', 'Instructor', 'companero', 'instructor-companero@rigel.org', '$2y$12$X1CUk3AhzOJVwthbrw2fueRHcd.SMpOV6atTFm6D2utOOqWXfzt.6', 'INSTRUCTOR', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '(346) 515-7279', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6b-9eab-4aa6-b8b8-165cd139f577', 'Consejero', 'companero-hombres-1', 'consejero-companero-hombres-1@rigel.org', '$2y$12$gWHlc36GBeWpACfF/sdSqOOOs1.s7.1wTgzOl.VJI3gA28XkkC2c.', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '859-768-9837', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6b-f1f8-4e79-b3de-37dfa7e9e6dd', 'Consejero', 'companero-hombres-2', 'consejero-companero-hombres-2@rigel.org', '$2y$12$byK8OvsGyK71mmLVQ69feebwZ8EVblS9Mjr13lxj2zs9z4teXTLZu', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '361-380-6612', true, '2026-12-21 17:23:55', '2026-12-21 17:23:55');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6c-5941-479b-b52f-005c2e031259', 'Consejero', 'companero-mujeres-1', 'consejero-companero-mujeres-1@rigel.org', '$2y$12$lhpDZHU8RLp8tAXjsSSTWerRBj0WrMYCCOt9x8y5pW3cETVjMowNW', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1 (959) 349-4072', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6c-ab02-4e0a-9358-befb77a31377', 'Consejero', 'companero-mujeres-2', 'consejero-companero-mujeres-2@rigel.org', '$2y$12$dOjRP13Gn5E0T99M6YAfH.bialk58oriPiyDTIjW7Y32GpgCuX1k6', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+19047050785', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6d-0433-402d-979d-9f81922e6d37', 'Instructor', 'explorador', 'instructor-explorador@rigel.org', '$2y$12$MoSWRvsbRSve3zWQFZ.n1er9GN3KikCo/dT7/D5//jN4RfnxVLj0i', 'INSTRUCTOR', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '1-830-339-5246', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6d-53bd-4c30-994a-5a7882674f15', 'Consejero', 'explorador-hombres-1', 'consejero-explorador-hombres-1@rigel.org', '$2y$12$yZC4ShLFvqU59bNKDR0up.PwzWFBJjDTFE608fzCdMqdmGi71mCZa', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '(678) 412-3148', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6d-a107-4125-8a7b-eafbe54b8620', 'Consejero', 'explorador-hombres-2', 'consejero-explorador-hombres-2@rigel.org', '$2y$12$kDFSrclcyWQ/2rWMjxEaqekIV.F2H8HylFO84qLcVdCvKAuFCDNyu', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1.657.489.3074', true, '2026-12-21 17:23:56', '2026-12-21 17:23:56');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6d-f617-49b5-b2da-4a906b26f4fb', 'Consejero', 'explorador-mujeres-1', 'consejero-explorador-mujeres-1@rigel.org', '$2y$12$02HH5S4aLqD4c.JbMCkyM.tJtaGdRmO2D46T8qDaU2qIfZlujijxC', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1.909.405.7737', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6e-42ff-4d29-82f5-b5428d7afebf', 'Consejero', 'explorador-mujeres-2', 'consejero-explorador-mujeres-2@rigel.org', '$2y$12$ZhXhPeBV8wAzvvAXQeS3qujtizCEfIFliMEAFYcXJORcFt2AnuxhS', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1-878-710-2178', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6e-9c98-4ec7-861a-aa7eee1726e4', 'Instructor', 'pionero', 'instructor-pionero@rigel.org', '$2y$12$msdjpOPvFDNZrXuu17Po8.Fwl0oyi9Dg8EUZzdAvPV9NwXX6VkecO', 'INSTRUCTOR', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '(830) 621-1180', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6e-ec47-47c9-b31f-4a1a4c9ce1ba', 'Consejero', 'pionero-hombres-1', 'consejero-pionero-hombres-1@rigel.org', '$2y$12$dcatLucXF5ADkaM49mfFfebhR9ZwOuHQ8dXzpg11m.vIaoxoyX5i6', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '832-475-6675', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6f-40cd-4e5a-b0ab-41d8b116fa5f', 'Consejero', 'pionero-hombres-2', 'consejero-pionero-hombres-2@rigel.org', '$2y$12$V7jSFwOlK97/fwDCRrXcpejx57vfjOWN5O3HOzwbpzqUHLrKWvL9G', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '(434) 616-9906', true, '2026-12-21 17:23:57', '2026-12-21 17:23:57');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6f-9684-40eb-bb83-f9fc0a33ed4c', 'Consejero', 'pionero-mujeres-1', 'consejero-pionero-mujeres-1@rigel.org', '$2y$12$TJo758hcStk4w0WlXHJvye6y85.eAABEkn/RPp/gpGQmIrehJWKgm', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1 (703) 833-5115', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e6f-e3d5-4c37-bf99-b3be966cff62', 'Consejero', 'pionero-mujeres-2', 'consejero-pionero-mujeres-2@rigel.org', '$2y$12$YaeEXuPIeLpWQAMqJ8osVuQDZkE9/R7VfeyTgSyDNVn.vB3J7xNWe', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '657.403.1179', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e70-3968-48cc-b917-5a842fee2694', 'Instructor', 'excursionista', 'instructor-excursionista@rigel.org', '$2y$12$5mNSo8OZqfi1ymZ4piz/6uPVfoNOArB4MtHABZmQwXh8CWxS3Mf2e', 'INSTRUCTOR', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1-539-425-1873', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e70-87cf-42d7-881c-cf10956f186c', 'Consejero', 'excursionista-hombres-1', 'consejero-excursionista-hombres-1@rigel.org', '$2y$12$ckSc882./kGEznT2WJlHBuB.HprC/KMTeOC/exSROTdbR5Dyi0QCe', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '1-305-279-2519', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e70-d561-4917-bdb6-97360f473ef6', 'Consejero', 'excursionista-hombres-2', 'consejero-excursionista-hombres-2@rigel.org', '$2y$12$YgxPKFs3lR4bNukHGRFPpuHLy/J2uSEu7pEc6gBb4TM78f3Thm.Di', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '737.588.5168', true, '2026-12-21 17:23:58', '2026-12-21 17:23:58');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e71-2b5e-45c7-98a3-c9c93b953c25', 'Consejero', 'excursionista-mujeres-1', 'consejero-excursionista-mujeres-1@rigel.org', '$2y$12$AsimNKeBThvCP2X7dzaCJeBdAbUzwtuQ3Q4731SaXAFv7Ie96M1Ou', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1 (765) 279-0084', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e71-7978-40ed-aab4-44ddf913c2e4', 'Consejero', 'excursionista-mujeres-2', 'consejero-excursionista-mujeres-2@rigel.org', '$2y$12$c65x6ouFozYd7/nPxR07kuHBhmTuR6dVplW04jHFiEJF16AiTt0mm', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1.820.617.0503', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e71-d026-44cb-a17e-e3de48c81070', 'Instructor', 'guia', 'instructor-guia@rigel.org', '$2y$12$JAdjOIMryogFOp7bNl/f5.ODpuXPfD/FwJBgYfp3bNhq1IV67Te3S', 'INSTRUCTOR', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '845.227.3126', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e72-1ef7-46af-9b3f-01e83a10f700', 'Consejero', 'guia-hombres-1', 'consejero-guia-hombres-1@rigel.org', '$2y$12$BOS7i4qdiYeXzBDELa3CDeb4wrCpHmekjIGkKGCqstdZ7yf7Ib0q6', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '1-458-222-7530', true, '2026-12-21 17:23:59', '2026-12-21 17:23:59');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e72-6d66-4525-9af0-e5020e9235a1', 'Consejero', 'guia-hombres-2', 'consejero-guia-hombres-2@rigel.org', '$2y$12$jwa.pPfyaQgcc/gZaD17jO971c5Allsa3qxs3EBZtniSxJ0i4VxTe', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+15206809823', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e72-c2f7-42dd-ae23-f6da8d41a8f9', 'Consejero', 'guia-mujeres-1', 'consejero-guia-mujeres-1@rigel.org', '$2y$12$lebZLiRjLYIZO/PEm44Wh.0jB1cLiixYjrdT6xcHCRDy5D/.vIBju', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '+1.217.762.4144', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e73-10de-45f1-85b9-c9a24fb75dc8', 'Consejero', 'guia-mujeres-2', 'consejero-guia-mujeres-2@rigel.org', '$2y$12$ySYTp6CIatlRtJPHBSVvg.FgliL1KL4XfHF0U/.SC0cqFdAGVtghW', 'CONSEJERO', 'a3846e68-b721-479c-bf1f-7df017fc1f8b', '1-915-776-3648', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e73-67ef-4f11-ab34-fb29b37d4f6b', 'Instructor', 'abejitas', 'instructor-abejitas@rigel.org', '$2y$12$EOHT/By3Rb7pCWDhYxSUWOQBIPbTz3S.aQceu.a.yO/dF2vhwWl1q', 'INSTRUCTOR', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '1-272-390-2403', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e73-b659-4215-9c27-824680d89aa7', 'Consejero', 'abejitas-hombres-1', 'consejero-abejitas-hombres-1@rigel.org', '$2y$12$5LDyeqtA3a2tGHJyHB/BduTl4ou7jjfVb0mvhBjB.8nYmv/UL6Yia', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '276.259.3573', true, '2026-12-21 17:24:00', '2026-12-21 17:24:00');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e74-0446-4160-941f-aafffec7a920', 'Consejero', 'abejitas-hombres-2', 'consejero-abejitas-hombres-2@rigel.org', '$2y$12$9Zpb6/N2laHXR5v5R7kzA.S/IMSg9N2C98SgDpnj3ycrcVAm0/Rgu', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '1-859-419-7160', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e74-5679-4af2-9ebb-23890e10c451', 'Consejero', 'abejitas-mujeres-1', 'consejero-abejitas-mujeres-1@rigel.org', '$2y$12$4iUejTuj5xPWejZ3znk5aejbxuAg6oUImPsdZ5cYbfVNNlL2VFaW.', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '+1.380.986.9401', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e74-a6c2-4e82-a3c7-bbcf2d5047cb', 'Consejero', 'abejitas-mujeres-2', 'consejero-abejitas-mujeres-2@rigel.org', '$2y$12$j8gsL1eM8KP8XphhYanSf.ebku7mdDMzv.pKLf0tGSftSZDz4vXMG', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '1-412-448-6166', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e74-f886-486e-a16a-e9eda262a642', 'Instructor', 'rayitos', 'instructor-rayitos@rigel.org', '$2y$12$ID/l8knVq/rXCGDsoGV6tODvEBnMaoPF3ussqrwVfSFfGEVG.jKDK', 'INSTRUCTOR', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '978-489-2856', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e75-4735-4a07-9751-bed51b9d530f', 'Consejero', 'rayitos-hombres-1', 'consejero-rayitos-hombres-1@rigel.org', '$2y$12$wH4D4MncfdQZFHvWnVnQjeuDPuMKtSBXle7Nmlj.d4bZrVPsIZ9Im', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '(760) 409-4031', true, '2026-12-21 17:24:01', '2026-12-21 17:24:01');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e75-962a-4257-b95e-4425b47dc76d', 'Consejero', 'rayitos-hombres-2', 'consejero-rayitos-hombres-2@rigel.org', '$2y$12$SaRmDbJtGjFFm8mSsxpydeYkv8zBSryNuoqdCjHgn/Pwo0laj2rnC', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '+1 (838) 984-5433', true, '2026-12-21 17:24:02', '2026-12-21 17:24:02');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e75-e9fc-46b9-be15-0b5c27741c98', 'Consejero', 'rayitos-mujeres-1', 'consejero-rayitos-mujeres-1@rigel.org', '$2y$12$eTGkZQYe/RIYWUmCWzFasuThDW/H8tAn.T/6qvCZVksuvoz8V2gHG', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '+1 (845) 480-3038', true, '2026-12-21 17:24:02', '2026-12-21 17:24:02');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e76-45aa-418f-a5b8-fa167f2cde81', 'Consejero', 'rayitos-mujeres-2', 'consejero-rayitos-mujeres-2@rigel.org', '$2y$12$V33PXUAL5NczDtOkBLfeauVfHBDQlTdHgUs/I6d/PPzLOWUpM2Gt.', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '+1-442-209-8784', true, '2026-12-21 17:24:02', '2026-12-21 17:24:02');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e76-a436-4b19-9701-2c6b84c73eed', 'Instructor', 'constructores', 'instructor-constructores@rigel.org', '$2y$12$gYhlcxQ5BiCJGvKQbDpdQ.4JceR2xOXq66sEB8tUf0jUjuweSo6Ga', 'INSTRUCTOR', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '+17247529726', true, '2026-12-21 17:24:02', '2026-12-21 17:24:02');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e77-007c-4919-acdf-784ab48e8ad7', 'Consejero', 'constructores-hombres-1', 'consejero-constructores-hombres-1@rigel.org', '$2y$12$7jdYTQsjwNSfY0s7Ze/oTuy1PcHWAINwrsPS.3XML99jx3cPtwgwS', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '(845) 225-0589', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e77-5cd8-4677-976a-cf277d9140ed', 'Consejero', 'constructores-hombres-2', 'consejero-constructores-hombres-2@rigel.org', '$2y$12$G4KJGEyoKKnjCtrc9kWfTOKzhbdKqkHXQ0bWN2I.LSqtJRYm/ZMuG', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '+1.253.961.4724', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e77-bb22-47fc-8d0e-5f9ebbddbe70', 'Consejero', 'constructores-mujeres-1', 'consejero-constructores-mujeres-1@rigel.org', '$2y$12$M925gH76YrAmNq8LygRlKeyvRh/UH.LXK3FIABKw8hKkj6.JfYAna', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '+1-628-901-1965', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e78-0e31-4e17-b379-f853c5630664', 'Consejero', 'constructores-mujeres-2', 'consejero-constructores-mujeres-2@rigel.org', '$2y$12$WQW27CmtbfQZP5FoDcyVCeQaL33uy3kSxtXxerDzagiNPpmryDydm', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '779-797-2450', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e78-67b6-4867-b593-d1d0c3b0c4da', 'Instructor', 'manos-ayudadoras', 'instructor-manos-ayudadoras@rigel.org', '$2y$12$mgXmCijuqoovfBOrY9aL3ugtCNQXevtPx5m4bObVwkcSW8zHuqjAO', 'INSTRUCTOR', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '480.682.4831', true, '2026-12-21 17:24:03', '2026-12-21 17:24:03');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e78-bf9c-4dae-a927-b4616586c6fb', 'Consejero', 'manos-ayudadoras-hombres-1', 'consejero-manos-ayudadoras-hombres-1@rigel.org', '$2y$12$YWcMs59C7459lMHkr6vQJ.8AqbK2VmyXHSnLuZYxIU19knRGnnc0K', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '432.320.2148', true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e79-1abd-46dc-b31e-6278436a305d', 'Consejero', 'manos-ayudadoras-hombres-2', 'consejero-manos-ayudadoras-hombres-2@rigel.org', '$2y$12$GilHYjEYAbxUGe7TsB32ZOiDiZmN.cb5hKW11y6Zum8UYFva0QiR2', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '404-266-3291', true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e79-78a3-4799-aac6-68c2aaa6d7de', 'Consejero', 'manos-ayudadoras-mujeres-1', 'consejero-manos-ayudadoras-mujeres-1@rigel.org', '$2y$12$v28mZ.BU3aTtqxvZRMNpaewQ4TTn8bYUa1nAnM5fQ1gGdcRIe.r2q', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '(646) 793-2017', true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e79-ca30-4b3c-a82d-5567b71e7d91', 'Consejero', 'manos-ayudadoras-mujeres-2', 'consejero-manos-ayudadoras-mujeres-2@rigel.org', '$2y$12$jk.xPm1.pvgccwpnON/fGu1O8hc5Yhwpg2cwFpVNLW3zBSbI08Yn.', 'CONSEJERO', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', '+1-986-297-3065', true, '2026-12-21 17:24:04', '2026-12-21 17:24:04');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e7a-6aeb-4b5a-b8bc-5d3d1669080a', 'Wuagner', 'Arica', 'wuagner-arica@rigel.org', '$2y$12$JVCfZ0xdFAD6ELgr3TsTr.BS5R8r8H4swMIghSpoGRE5BULKcvGWC', 'DIRECTOR', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e7a-b933-4820-8c1a-943451dd7ae5', 'MAGALY', 'GARCIA SILVA / YANETH VELASQUEZ VALENZUELA', 'magaly-garcia@rigel.org', '$2y$12$7XnZ1wPsTz5wpLMCgdA4QO6pyPsqWEA9t/.I/cOGee2qnfx7cdrSa', 'DIRECTOR', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e7b-0886-4127-bc13-80e9e2631ed1', 'Flor', 'Sulca', 'flor-sulca@rigel.org', '$2y$12$mKlO/EhvVq926Q5N/bR.5eE5.XpIXl1T48jkPyCPzt72jRJnEpb1S', 'DIRECTOR', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');
INSERT INTO public.usuarios (id, nombre, apellido, email, password, rol, club_id, telefono, activo, created_at, updated_at) VALUES ('a3846e7b-60f7-4dc1-9f27-80a0df44cfc5', 'Cristian', 'Flores', 'cristian-flores@rigel.org', '$2y$12$Uf4Pl2I2HOb/OqTi9aIFWeTQz0CEbtqsjE9zfIdXyX2YaJaydG95i', 'DIRECTOR', 'a3846e68-b7f3-48f2-a225-3e5d8d05384f', NULL, true, '2026-12-21 17:24:05', '2026-12-21 17:24:05');


--
-- Name: migrations_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.migrations_id_seq', 13, true);


--
-- Name: clases clases_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clases
    ADD CONSTRAINT clases_pkey PRIMARY KEY (id);


--
-- Name: clubes clubes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clubes
    ADD CONSTRAINT clubes_pkey PRIMARY KEY (id);


--
-- Name: clubes clubes_slug_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clubes
    ADD CONSTRAINT clubes_slug_unique UNIQUE (slug);


--
-- Name: consejeros consejeros_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.consejeros
    ADD CONSTRAINT consejeros_pkey PRIMARY KEY (unidad_id, usuario_id);


--
-- Name: especialidades especialidades_codigo_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.especialidades
    ADD CONSTRAINT especialidades_codigo_unique UNIQUE (codigo);


--
-- Name: especialidades especialidades_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.especialidades
    ADD CONSTRAINT especialidades_pkey PRIMARY KEY (id);


--
-- Name: integrantes integrantes_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.integrantes
    ADD CONSTRAINT integrantes_pkey PRIMARY KEY (id);


--
-- Name: migrations migrations_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.migrations
    ADD CONSTRAINT migrations_pkey PRIMARY KEY (id);


--
-- Name: poa_actividad_detalles poa_actividad_detalles_actividad_id_clase_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividad_detalles
    ADD CONSTRAINT poa_actividad_detalles_actividad_id_clase_id_unique UNIQUE (actividad_id, clase_id);


--
-- Name: poa_actividad_detalles poa_actividad_detalles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividad_detalles
    ADD CONSTRAINT poa_actividad_detalles_pkey PRIMARY KEY (id);


--
-- Name: poa_actividad_responsables poa_actividad_responsables_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividad_responsables
    ADD CONSTRAINT poa_actividad_responsables_pkey PRIMARY KEY (actividad_id, usuario_id);


--
-- Name: poa_actividades poa_actividades_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividades
    ADD CONSTRAINT poa_actividades_pkey PRIMARY KEY (id);


--
-- Name: poa_directiva poa_directiva_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_directiva
    ADD CONSTRAINT poa_directiva_pkey PRIMARY KEY (id);


--
-- Name: poa_directiva poa_directiva_poa_id_cargo_usuario_id_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_directiva
    ADD CONSTRAINT poa_directiva_poa_id_cargo_usuario_id_unique UNIQUE (poa_id, cargo, usuario_id);


--
-- Name: poas poas_club_id_anio_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poas
    ADD CONSTRAINT poas_club_id_anio_unique UNIQUE (club_id, anio);


--
-- Name: poas poas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poas
    ADD CONSTRAINT poas_pkey PRIMARY KEY (id);


--
-- Name: unidades unidades_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades
    ADD CONSTRAINT unidades_pkey PRIMARY KEY (id);


--
-- Name: usuarios usuarios_email_unique; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_email_unique UNIQUE (email);


--
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id);


--
-- Name: clases clases_club_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clases
    ADD CONSTRAINT clases_club_id_foreign FOREIGN KEY (club_id) REFERENCES public.clubes(id) ON DELETE CASCADE;


--
-- Name: clases clases_instructor_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.clases
    ADD CONSTRAINT clases_instructor_id_foreign FOREIGN KEY (instructor_id) REFERENCES public.usuarios(id) ON DELETE SET NULL;


--
-- Name: consejeros consejeros_unidad_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.consejeros
    ADD CONSTRAINT consejeros_unidad_id_foreign FOREIGN KEY (unidad_id) REFERENCES public.unidades(id) ON DELETE CASCADE;


--
-- Name: consejeros consejeros_usuario_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.consejeros
    ADD CONSTRAINT consejeros_usuario_id_foreign FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: especialidades especialidades_clase_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.especialidades
    ADD CONSTRAINT especialidades_clase_id_foreign FOREIGN KEY (clase_id) REFERENCES public.clases(id) ON DELETE SET NULL;


--
-- Name: integrantes integrantes_created_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.integrantes
    ADD CONSTRAINT integrantes_created_by_foreign FOREIGN KEY (created_by) REFERENCES public.usuarios(id) ON DELETE SET NULL;


--
-- Name: integrantes integrantes_unidad_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.integrantes
    ADD CONSTRAINT integrantes_unidad_id_foreign FOREIGN KEY (unidad_id) REFERENCES public.unidades(id) ON DELETE RESTRICT;


--
-- Name: poa_actividad_detalles poa_actividad_detalles_actividad_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividad_detalles
    ADD CONSTRAINT poa_actividad_detalles_actividad_id_foreign FOREIGN KEY (actividad_id) REFERENCES public.poa_actividades(id) ON DELETE CASCADE;


--
-- Name: poa_actividad_detalles poa_actividad_detalles_clase_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividad_detalles
    ADD CONSTRAINT poa_actividad_detalles_clase_id_foreign FOREIGN KEY (clase_id) REFERENCES public.clases(id) ON DELETE CASCADE;


--
-- Name: poa_actividad_detalles poa_actividad_detalles_especialidad_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividad_detalles
    ADD CONSTRAINT poa_actividad_detalles_especialidad_id_foreign FOREIGN KEY (especialidad_id) REFERENCES public.especialidades(id) ON DELETE RESTRICT;


--
-- Name: poa_actividad_responsables poa_actividad_responsables_actividad_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividad_responsables
    ADD CONSTRAINT poa_actividad_responsables_actividad_id_foreign FOREIGN KEY (actividad_id) REFERENCES public.poa_actividades(id) ON DELETE CASCADE;


--
-- Name: poa_actividad_responsables poa_actividad_responsables_usuario_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividad_responsables
    ADD CONSTRAINT poa_actividad_responsables_usuario_id_foreign FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: poa_actividades poa_actividades_poa_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_actividades
    ADD CONSTRAINT poa_actividades_poa_id_foreign FOREIGN KEY (poa_id) REFERENCES public.poas(id) ON DELETE CASCADE;


--
-- Name: poa_directiva poa_directiva_poa_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_directiva
    ADD CONSTRAINT poa_directiva_poa_id_foreign FOREIGN KEY (poa_id) REFERENCES public.poas(id) ON DELETE CASCADE;


--
-- Name: poa_directiva poa_directiva_usuario_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poa_directiva
    ADD CONSTRAINT poa_directiva_usuario_id_foreign FOREIGN KEY (usuario_id) REFERENCES public.usuarios(id) ON DELETE CASCADE;


--
-- Name: poas poas_club_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.poas
    ADD CONSTRAINT poas_club_id_foreign FOREIGN KEY (club_id) REFERENCES public.clubes(id) ON DELETE CASCADE;


--
-- Name: unidades unidades_clase_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades
    ADD CONSTRAINT unidades_clase_id_foreign FOREIGN KEY (clase_id) REFERENCES public.clases(id) ON DELETE CASCADE;


--
-- Name: unidades unidades_created_by_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.unidades
    ADD CONSTRAINT unidades_created_by_foreign FOREIGN KEY (created_by) REFERENCES public.usuarios(id) ON DELETE SET NULL;


--
-- Name: usuarios usuarios_club_id_foreign; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_club_id_foreign FOREIGN KEY (club_id) REFERENCES public.clubes(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--


