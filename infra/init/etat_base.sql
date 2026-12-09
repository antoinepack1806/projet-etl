--
-- Schéma : entrepot_vente et journal_rejet
--

SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;

--
-- Nettoyage
--

DROP TABLE IF EXISTS public.entrepot_vente;
DROP TABLE IF EXISTS public.journal_rejet;
DROP SEQUENCE IF EXISTS public.journal_rejet_id_rejet_seq;

--
-- Name: entrepot_vente; Type: TABLE; Schema: public; Owner: hop
--

CREATE TABLE public.entrepot_vente (
    code_cremier text NOT NULL,
    reference text NOT NULL,
    montant_ttc numeric(12,2),
    quantite integer
);


ALTER TABLE public.entrepot_vente OWNER TO hop;

--
-- Name: journal_rejet; Type: TABLE; Schema: public; Owner: hop
--

CREATE TABLE public.journal_rejet (
    id_rejet bigint NOT NULL,
    code_cremier text,
    date_livraison date,
    reference text,
    prix_unitaire numeric(12,2),
    quantite integer,
    motif_rejet text,
    ligne_origine text
);


ALTER TABLE public.journal_rejet OWNER TO hop;

--
-- Name: journal_rejet_id_rejet_seq; Type: SEQUENCE; Schema: public; Owner: hop
--

CREATE SEQUENCE public.journal_rejet_id_rejet_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.journal_rejet_id_rejet_seq OWNER TO hop;

--
-- Name: journal_rejet_id_rejet_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: hop
--

ALTER SEQUENCE public.journal_rejet_id_rejet_seq OWNED BY public.journal_rejet.id_rejet;


--
-- Name: journal_rejet id_rejet; Type: DEFAULT; Schema: public; Owner: hop
--

ALTER TABLE ONLY public.journal_rejet ALTER COLUMN id_rejet SET DEFAULT nextval('public.journal_rejet_id_rejet_seq'::regclass);


--
-- Name: entrepot_vente entrepot_vente_pkey; Type: CONSTRAINT; Schema: public; Owner: hop
--

ALTER TABLE ONLY public.entrepot_vente
    ADD CONSTRAINT entrepot_vente_pkey PRIMARY KEY (code_cremier, reference);


--
-- Name: journal_rejet journal_rejet_pkey; Type: CONSTRAINT; Schema: public; Owner: hop
--

ALTER TABLE ONLY public.journal_rejet
    ADD CONSTRAINT journal_rejet_pkey PRIMARY KEY (id_rejet);
