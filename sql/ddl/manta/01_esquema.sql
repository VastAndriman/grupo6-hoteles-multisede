--
-- PostgreSQL database dump
--

\restrict kaPp01V4IAJhVigaqpBOg8QVoKQxEAHWxL4ZXpPQRF3cL5v8P0rgNHCblBVlIT8

-- Dumped from database version 16.15 (Debian 16.15-1.pgdg13+2)
-- Dumped by pg_dump version 16.15 (Debian 16.15-1.pgdg13+2)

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

--
-- Name: encolar_socio_vip(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.encolar_socio_vip() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
    INSERT INTO public.cola_socios_vip (socio_id, datos)
    VALUES (NEW.socio_id, to_jsonb(NEW));
    RETURN NEW;
END;
$$;


--
-- Name: sp_CrearReservaCombinada(text, jsonb); Type: PROCEDURE; Schema: public; Owner: -
--

CREATE PROCEDURE public."sp_CrearReservaCombinada"(IN p_huesped text, IN p_tramos jsonb, OUT p_solicitud_id bigint)
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_sedes integer;
BEGIN
    IF p_huesped IS NULL OR btrim(p_huesped) = ''
       OR char_length(btrim(p_huesped)) > 120 THEN
        RAISE EXCEPTION 'El nombre del huésped debe tener entre 1 y 120 caracteres';
    END IF;

    IF jsonb_typeof(p_tramos) IS DISTINCT FROM 'array' THEN
        RAISE EXCEPTION 'Envía los tramos como una lista JSON';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM jsonb_to_recordset(p_tramos) AS t(
            hotel_id integer, habitacion_id integer,
            fecha_inicio date, fecha_fin date
        )
        WHERE t.hotel_id IS NULL OR t.hotel_id NOT IN (1, 2, 3)
           OR t.habitacion_id IS NULL OR t.habitacion_id <= 0
           OR t.fecha_inicio IS NULL OR t.fecha_fin IS NULL
           OR t.fecha_fin <= t.fecha_inicio
    ) THEN
        RAISE EXCEPTION 'Revisa la sede, la habitación y las fechas de cada tramo';
    END IF;

    SELECT count(DISTINCT (tramo->>'hotel_id')::integer)
    INTO v_sedes
    FROM jsonb_array_elements(p_tramos) AS e(tramo);

    IF v_sedes < 2 THEN
        RAISE EXCEPTION 'La reserva combinada requiere al menos dos sedes';
    END IF;

    INSERT INTO public.solicitudes_reserva_combinada (huesped_nombre, tramos)
    VALUES (btrim(p_huesped), p_tramos)
    RETURNING solicitud_id INTO p_solicitud_id;
END;
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: cola_socios_vip; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.cola_socios_vip (
    evento_id bigint NOT NULL,
    socio_id integer NOT NULL,
    datos jsonb NOT NULL,
    enviado_crucita boolean DEFAULT false NOT NULL,
    enviado_montanita boolean DEFAULT false NOT NULL
);


--
-- Name: cola_socios_vip_evento_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.cola_socios_vip ALTER COLUMN evento_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.cola_socios_vip_evento_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: decisiones_reserva_2pc; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.decisiones_reserva_2pc (
    solicitud_id bigint NOT NULL,
    decision text NOT NULL,
    registrada_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT decisiones_reserva_2pc_decision_check CHECK ((decision = ANY (ARRAY['CONFIRMAR'::text, 'REVERTIR'::text])))
);


--
-- Name: habitaciones; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.habitaciones (
    habitacion_id integer NOT NULL,
    hotel_id smallint DEFAULT 1 NOT NULL,
    tipo character varying(50) NOT NULL,
    tarifa_noche numeric(10,2) NOT NULL,
    activa boolean DEFAULT true NOT NULL,
    CONSTRAINT ck_habitaciones_hotel_manta CHECK ((hotel_id = 1)),
    CONSTRAINT habitaciones_hotel_id_check CHECK ((hotel_id = 1)),
    CONSTRAINT habitaciones_tarifa_noche_check CHECK ((tarifa_noche >= (0)::numeric))
);


--
-- Name: hoteles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.hoteles (
    hotel_id smallint NOT NULL,
    nombre character varying(100) NOT NULL,
    ciudad character varying(80) NOT NULL,
    CONSTRAINT hoteles_hotel_id_check CHECK ((hotel_id = 1))
);


--
-- Name: reservas; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.reservas (
    reserva_id integer NOT NULL,
    hotel_id smallint DEFAULT 1 NOT NULL,
    habitacion_id integer NOT NULL,
    huesped_nombre character varying(120) NOT NULL,
    fecha_inicio date NOT NULL,
    fecha_fin date NOT NULL,
    estado character varying(15) DEFAULT 'CONFIRMADA'::character varying NOT NULL,
    CONSTRAINT ck_reservas_hotel_manta CHECK ((hotel_id = 1)),
    CONSTRAINT reservas_check CHECK ((fecha_fin > fecha_inicio)),
    CONSTRAINT reservas_estado_check CHECK (((estado)::text = ANY ((ARRAY['CONFIRMADA'::character varying, 'CANCELADA'::character varying])::text[]))),
    CONSTRAINT reservas_hotel_id_check CHECK ((hotel_id = 1))
);


--
-- Name: reservas_reserva_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.reservas ALTER COLUMN reserva_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.reservas_reserva_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: socios_vip; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.socios_vip (
    socio_id integer NOT NULL,
    nombre character varying(120) NOT NULL,
    nivel character varying(30) NOT NULL,
    descuento_pct numeric(5,2) NOT NULL,
    CONSTRAINT socios_vip_descuento_pct_check CHECK (((descuento_pct >= (0)::numeric) AND (descuento_pct <= (100)::numeric)))
);


--
-- Name: solicitudes_reserva_combinada; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.solicitudes_reserva_combinada (
    solicitud_id bigint NOT NULL,
    huesped_nombre character varying(120) NOT NULL,
    tramos jsonb NOT NULL,
    estado text DEFAULT 'PENDIENTE'::text NOT NULL,
    creada_en timestamp with time zone DEFAULT now() NOT NULL,
    CONSTRAINT solicitudes_reserva_combinada_estado_check CHECK ((estado = ANY (ARRAY['PENDIENTE'::text, 'CONFIRMADA'::text, 'RECHAZADA'::text]))),
    CONSTRAINT solicitudes_reserva_combinada_tramos_check CHECK ((jsonb_typeof(tramos) = 'array'::text))
);


--
-- Name: solicitudes_reserva_combinada_solicitud_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.solicitudes_reserva_combinada ALTER COLUMN solicitud_id ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME public.solicitudes_reserva_combinada_solicitud_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: v_habitaciones_manta; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_habitaciones_manta AS
 SELECT habitacion_id,
    hotel_id,
    tipo,
    tarifa_noche,
    activa
   FROM public.habitaciones
  WHERE (hotel_id = 1);


--
-- Name: v_reservas_manta; Type: VIEW; Schema: public; Owner: -
--

CREATE VIEW public.v_reservas_manta AS
 SELECT reserva_id,
    hotel_id,
    habitacion_id,
    huesped_nombre,
    fecha_inicio,
    fecha_fin,
    estado
   FROM public.reservas
  WHERE (hotel_id = 1);


--
-- Name: cola_socios_vip cola_socios_vip_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cola_socios_vip
    ADD CONSTRAINT cola_socios_vip_pkey PRIMARY KEY (evento_id);


--
-- Name: decisiones_reserva_2pc decisiones_reserva_2pc_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.decisiones_reserva_2pc
    ADD CONSTRAINT decisiones_reserva_2pc_pkey PRIMARY KEY (solicitud_id);


--
-- Name: habitaciones habitaciones_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.habitaciones
    ADD CONSTRAINT habitaciones_pkey PRIMARY KEY (habitacion_id);


--
-- Name: hoteles hoteles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.hoteles
    ADD CONSTRAINT hoteles_pkey PRIMARY KEY (hotel_id);


--
-- Name: reservas reservas_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reservas
    ADD CONSTRAINT reservas_pkey PRIMARY KEY (reserva_id);


--
-- Name: socios_vip socios_vip_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.socios_vip
    ADD CONSTRAINT socios_vip_pkey PRIMARY KEY (socio_id);


--
-- Name: solicitudes_reserva_combinada solicitudes_reserva_combinada_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.solicitudes_reserva_combinada
    ADD CONSTRAINT solicitudes_reserva_combinada_pkey PRIMARY KEY (solicitud_id);


--
-- Name: socios_vip socios_vip_encolar_cambios; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER socios_vip_encolar_cambios AFTER INSERT OR UPDATE ON public.socios_vip FOR EACH ROW EXECUTE FUNCTION public.encolar_socio_vip();


--
-- Name: decisiones_reserva_2pc decisiones_reserva_2pc_solicitud_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.decisiones_reserva_2pc
    ADD CONSTRAINT decisiones_reserva_2pc_solicitud_id_fkey FOREIGN KEY (solicitud_id) REFERENCES public.solicitudes_reserva_combinada(solicitud_id);


--
-- Name: reservas reservas_habitacion_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.reservas
    ADD CONSTRAINT reservas_habitacion_id_fkey FOREIGN KEY (habitacion_id) REFERENCES public.habitaciones(habitacion_id);


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: -
--

GRANT USAGE ON SCHEMA public TO recepcion_manta;


--
-- Name: TABLE v_habitaciones_manta; Type: ACL; Schema: public; Owner: -
--

GRANT SELECT ON TABLE public.v_habitaciones_manta TO recepcion_manta;


--
-- PostgreSQL database dump complete
--

\unrestrict kaPp01V4IAJhVigaqpBOg8QVoKQxEAHWxL4ZXpPQRF3cL5v8P0rgNHCblBVlIT8
