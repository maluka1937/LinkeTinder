--
-- PostgreSQL database dump
--

\restrict iFFKS8Q9A37V2tFTdHwEK6k6FFY0wnt0AL1VBuZSQEHowVZK4IKYRwmjXwf28u6

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

-- Started on 2026-06-15 09:29:32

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
-- TOC entry 261 (class 1255 OID 16969)
-- Name: verificar_match(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.verificar_match() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE
    v_curt_cand INTEGER;
    v_curt_emp INTEGER;
BEGIN

    IF TG_TABLE_NAME = 'curtida_candidato' THEN

        SELECT id_curt_emp
        INTO v_curt_emp
        FROM curtida_empresa
        WHERE id_candidato = NEW.id_candidato
          AND id_vaga = NEW.id_vaga;

        IF v_curt_emp IS NOT NULL THEN

            INSERT INTO match (
                id_curt_cand,
                id_curt_emp,
                data_match,
                status
            )
            VALUES (
                NEW.id_curt_cand,
                v_curt_emp,
                CURRENT_DATE,
                'MATCH'
            );

        END IF;

    ELSIF TG_TABLE_NAME = 'curtida_empresa' THEN

        SELECT id_curt_cand
        INTO v_curt_cand
        FROM curtida_candidato
        WHERE id_candidato = NEW.id_candidato
          AND id_vaga = NEW.id_vaga;

        IF v_curt_cand IS NOT NULL THEN

            INSERT INTO match (
                id_curt_cand,
                id_curt_emp,
                data_match,
                status
            )
            VALUES (
                v_curt_cand,
                NEW.id_curt_emp,
                CURRENT_DATE,
                'MATCH'
            );

        END IF;

    END IF;

    RETURN NEW;
END;
$$;


ALTER FUNCTION public.verificar_match() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 238 (class 1259 OID 16759)
-- Name: avaliacao; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.avaliacao (
    id_avaliacao integer NOT NULL,
    id_candidato integer NOT NULL,
    id_empresa integer NOT NULL,
    data_aval date NOT NULL,
    percentual_compatibilidade numeric(5,2)
);


ALTER TABLE public.avaliacao OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 16758)
-- Name: avaliacao_id_avaliacao_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.avaliacao_id_avaliacao_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.avaliacao_id_avaliacao_seq OWNER TO postgres;

--
-- TOC entry 5200 (class 0 OID 0)
-- Dependencies: 237
-- Name: avaliacao_id_avaliacao_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.avaliacao_id_avaliacao_seq OWNED BY public.avaliacao.id_avaliacao;


--
-- TOC entry 221 (class 1259 OID 16658)
-- Name: candidato; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.candidato (
    id_candidato integer NOT NULL,
    cpf character(11) NOT NULL,
    data_nascimento date NOT NULL
);


ALTER TABLE public.candidato OWNER TO postgres;

--
-- TOC entry 222 (class 1259 OID 16668)
-- Name: empresa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.empresa (
    id_empresa integer NOT NULL,
    cnpj character(14) NOT NULL
);


ALTER TABLE public.empresa OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16645)
-- Name: usuario; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuario (
    id_usuario integer NOT NULL,
    nome character varying(150) NOT NULL,
    email character varying(254) NOT NULL,
    descricao character varying(500)
);


ALTER TABLE public.usuario OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16678)
-- Name: vaga; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vaga (
    id_vaga integer NOT NULL,
    id_empresa integer NOT NULL,
    titulo_vaga character varying(100) NOT NULL,
    tipo_vaga character varying(50),
    status character varying(20),
    descricao character varying(500)
);


ALTER TABLE public.vaga OWNER TO postgres;

--
-- TOC entry 241 (class 1259 OID 16923)
-- Name: cand_emp_vaga; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.cand_emp_vaga AS
 SELECT e.id_empresa,
    ue.nome AS empresa,
    c.id_candidato,
    uc.nome AS candidato,
    v.id_vaga,
    v.titulo_vaga,
    a.percentual_compatibilidade,
    a.data_aval
   FROM (((((public.avaliacao a
     JOIN public.empresa e ON ((a.id_empresa = e.id_empresa)))
     JOIN public.usuario ue ON ((e.id_empresa = ue.id_usuario)))
     JOIN public.candidato c ON ((a.id_candidato = c.id_candidato)))
     JOIN public.usuario uc ON ((c.id_candidato = uc.id_usuario)))
     JOIN public.vaga v ON ((e.id_empresa = v.id_empresa)));


ALTER VIEW public.cand_emp_vaga OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16721)
-- Name: candidato_skill; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.candidato_skill (
    id_candidato integer NOT NULL,
    id_skill integer NOT NULL,
    anos_exp integer,
    nivel character varying(30)
);


ALTER TABLE public.candidato_skill OWNER TO postgres;

--
-- TOC entry 234 (class 1259 OID 16737)
-- Name: curtida_candidato; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.curtida_candidato (
    id_curt_cand integer NOT NULL,
    id_candidato integer NOT NULL,
    id_vaga integer NOT NULL,
    dt_curtd date NOT NULL
);


ALTER TABLE public.curtida_candidato OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16736)
-- Name: curtida_candidato_id_curt_cand_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.curtida_candidato_id_curt_cand_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.curtida_candidato_id_curt_cand_seq OWNER TO postgres;

--
-- TOC entry 5201 (class 0 OID 0)
-- Dependencies: 233
-- Name: curtida_candidato_id_curt_cand_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.curtida_candidato_id_curt_cand_seq OWNED BY public.curtida_candidato.id_curt_cand;


--
-- TOC entry 236 (class 1259 OID 16748)
-- Name: curtida_empresa; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.curtida_empresa (
    id_curt_emp integer NOT NULL,
    id_candidato integer NOT NULL,
    id_vaga integer NOT NULL,
    dt_curtd date NOT NULL
);


ALTER TABLE public.curtida_empresa OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16747)
-- Name: curtida_empresa_id_curt_emp_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.curtida_empresa_id_curt_emp_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.curtida_empresa_id_curt_emp_seq OWNER TO postgres;

--
-- TOC entry 5202 (class 0 OID 0)
-- Dependencies: 235
-- Name: curtida_empresa_id_curt_emp_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.curtida_empresa_id_curt_emp_seq OWNED BY public.curtida_empresa.id_curt_emp;


--
-- TOC entry 243 (class 1259 OID 16933)
-- Name: empresa_vaga; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.empresa_vaga AS
 SELECT e.id_empresa,
    u.nome AS empresa,
    v.id_vaga,
    v.titulo_vaga,
    v.tipo_vaga,
    v.status
   FROM ((public.empresa e
     JOIN public.usuario u ON ((e.id_empresa = u.id_usuario)))
     JOIN public.vaga v ON ((e.id_empresa = v.id_empresa)));


ALTER VIEW public.empresa_vaga OWNER TO postgres;

--
-- TOC entry 248 (class 1259 OID 16951)
-- Name: endereco; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.endereco (
    id_endereco integer NOT NULL,
    id_usuario integer NOT NULL,
    pais character varying(50) NOT NULL,
    estado character varying(50) NOT NULL,
    cep character(8) NOT NULL
);


ALTER TABLE public.endereco OWNER TO postgres;

--
-- TOC entry 247 (class 1259 OID 16950)
-- Name: endereco_id_endereco_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.endereco_id_endereco_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.endereco_id_endereco_seq OWNER TO postgres;

--
-- TOC entry 5203 (class 0 OID 0)
-- Dependencies: 247
-- Name: endereco_id_endereco_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.endereco_id_endereco_seq OWNED BY public.endereco.id_endereco;


--
-- TOC entry 226 (class 1259 OID 16690)
-- Name: experiencia_prof; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.experiencia_prof (
    id_exp integer NOT NULL,
    id_candidato integer NOT NULL,
    emp_antiga character varying(150),
    cargo character varying(100),
    data_inicio date,
    data_fim date
);


ALTER TABLE public.experiencia_prof OWNER TO postgres;

--
-- TOC entry 244 (class 1259 OID 16937)
-- Name: experiencia_candidato; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.experiencia_candidato AS
 SELECT c.id_candidato,
    u.nome AS candidato,
    ep.id_exp,
    ep.emp_antiga,
    ep.cargo,
    ep.data_inicio,
    ep.data_fim
   FROM ((public.candidato c
     JOIN public.usuario u ON ((c.id_candidato = u.id_usuario)))
     JOIN public.experiencia_prof ep ON ((c.id_candidato = ep.id_candidato)));


ALTER VIEW public.experiencia_candidato OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16689)
-- Name: experiencia_prof_id_exp_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.experiencia_prof_id_exp_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.experiencia_prof_id_exp_seq OWNER TO postgres;

--
-- TOC entry 5204 (class 0 OID 0)
-- Dependencies: 225
-- Name: experiencia_prof_id_exp_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.experiencia_prof_id_exp_seq OWNED BY public.experiencia_prof.id_exp;


--
-- TOC entry 240 (class 1259 OID 16770)
-- Name: match; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.match (
    id_match integer NOT NULL,
    id_curt_cand integer NOT NULL,
    id_curt_emp integer NOT NULL,
    data_match date NOT NULL,
    status character varying(20)
);


ALTER TABLE public.match OWNER TO postgres;

--
-- TOC entry 239 (class 1259 OID 16769)
-- Name: match_id_match_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.match_id_match_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.match_id_match_seq OWNER TO postgres;

--
-- TOC entry 5205 (class 0 OID 0)
-- Dependencies: 239
-- Name: match_id_match_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.match_id_match_seq OWNED BY public.match.id_match;


--
-- TOC entry 228 (class 1259 OID 16699)
-- Name: skill; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.skill (
    id_skill integer NOT NULL,
    nome character varying(60) NOT NULL,
    descricao character varying(500)
);


ALTER TABLE public.skill OWNER TO postgres;

--
-- TOC entry 242 (class 1259 OID 16928)
-- Name: skill_cand; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.skill_cand AS
 SELECT c.id_candidato,
    u.nome AS candidato,
    s.id_skill,
    s.nome AS skill,
    cs.anos_exp,
    cs.nivel
   FROM (((public.candidato c
     JOIN public.usuario u ON ((c.id_candidato = u.id_usuario)))
     JOIN public.candidato_skill cs ON ((c.id_candidato = cs.id_candidato)))
     JOIN public.skill s ON ((cs.id_skill = s.id_skill)));


ALTER VIEW public.skill_cand OWNER TO postgres;

--
-- TOC entry 230 (class 1259 OID 16715)
-- Name: skill_comportamental; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.skill_comportamental (
    id_skill integer NOT NULL,
    categoria_comportamental character varying(50)
);


ALTER TABLE public.skill_comportamental OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16698)
-- Name: skill_id_skill_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.skill_id_skill_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.skill_id_skill_seq OWNER TO postgres;

--
-- TOC entry 5206 (class 0 OID 0)
-- Dependencies: 227
-- Name: skill_id_skill_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.skill_id_skill_seq OWNED BY public.skill.id_skill;


--
-- TOC entry 229 (class 1259 OID 16709)
-- Name: skill_tecnica; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.skill_tecnica (
    id_skill integer NOT NULL,
    categoria_tecnica character varying(50)
);


ALTER TABLE public.skill_tecnica OWNER TO postgres;

--
-- TOC entry 232 (class 1259 OID 16728)
-- Name: vaga_skill; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vaga_skill (
    id_vaga integer NOT NULL,
    id_skill integer NOT NULL,
    peso integer NOT NULL
);


ALTER TABLE public.vaga_skill OWNER TO postgres;

--
-- TOC entry 245 (class 1259 OID 16941)
-- Name: skill_vaga; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.skill_vaga AS
 SELECT v.id_vaga,
    v.titulo_vaga,
    s.id_skill,
    s.nome AS skill,
    vs.peso
   FROM ((public.vaga v
     JOIN public.vaga_skill vs ON ((v.id_vaga = vs.id_vaga)))
     JOIN public.skill s ON ((vs.id_skill = s.id_skill)));


ALTER VIEW public.skill_vaga OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 16644)
-- Name: usuario_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuario_id_usuario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuario_id_usuario_seq OWNER TO postgres;

--
-- TOC entry 5207 (class 0 OID 0)
-- Dependencies: 219
-- Name: usuario_id_usuario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuario_id_usuario_seq OWNED BY public.usuario.id_usuario;


--
-- TOC entry 249 (class 1259 OID 16972)
-- Name: usuarios_matchs; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.usuarios_matchs AS
 SELECT uc.nome AS candidato,
    ue.nome AS empresa,
    v.titulo_vaga,
    m.data_match,
    m.status
   FROM ((((((public.match m
     JOIN public.curtida_candidato cc ON ((m.id_curt_cand = cc.id_curt_cand)))
     JOIN public.vaga v ON ((cc.id_vaga = v.id_vaga)))
     JOIN public.candidato c ON ((cc.id_candidato = c.id_candidato)))
     JOIN public.usuario uc ON ((c.id_candidato = uc.id_usuario)))
     JOIN public.empresa e ON ((v.id_empresa = e.id_empresa)))
     JOIN public.usuario ue ON ((e.id_empresa = ue.id_usuario)));


ALTER VIEW public.usuarios_matchs OWNER TO postgres;

--
-- TOC entry 246 (class 1259 OID 16945)
-- Name: vaga_cand; Type: VIEW; Schema: public; Owner: postgres
--

CREATE VIEW public.vaga_cand AS
 SELECT c.id_candidato,
    u.nome AS candidato,
    v.id_vaga,
    v.titulo_vaga,
    cc.dt_curtd
   FROM (((public.candidato c
     JOIN public.usuario u ON ((c.id_candidato = u.id_usuario)))
     JOIN public.curtida_candidato cc ON ((c.id_candidato = cc.id_candidato)))
     JOIN public.vaga v ON ((cc.id_vaga = v.id_vaga)));


ALTER VIEW public.vaga_cand OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16677)
-- Name: vaga_id_vaga_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.vaga_id_vaga_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.vaga_id_vaga_seq OWNER TO postgres;

--
-- TOC entry 5208 (class 0 OID 0)
-- Dependencies: 223
-- Name: vaga_id_vaga_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.vaga_id_vaga_seq OWNED BY public.vaga.id_vaga;


--
-- TOC entry 4955 (class 2604 OID 16762)
-- Name: avaliacao id_avaliacao; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.avaliacao ALTER COLUMN id_avaliacao SET DEFAULT nextval('public.avaliacao_id_avaliacao_seq'::regclass);


--
-- TOC entry 4953 (class 2604 OID 16740)
-- Name: curtida_candidato id_curt_cand; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curtida_candidato ALTER COLUMN id_curt_cand SET DEFAULT nextval('public.curtida_candidato_id_curt_cand_seq'::regclass);


--
-- TOC entry 4954 (class 2604 OID 16751)
-- Name: curtida_empresa id_curt_emp; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curtida_empresa ALTER COLUMN id_curt_emp SET DEFAULT nextval('public.curtida_empresa_id_curt_emp_seq'::regclass);


--
-- TOC entry 4957 (class 2604 OID 16954)
-- Name: endereco id_endereco; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.endereco ALTER COLUMN id_endereco SET DEFAULT nextval('public.endereco_id_endereco_seq'::regclass);


--
-- TOC entry 4951 (class 2604 OID 16693)
-- Name: experiencia_prof id_exp; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.experiencia_prof ALTER COLUMN id_exp SET DEFAULT nextval('public.experiencia_prof_id_exp_seq'::regclass);


--
-- TOC entry 4956 (class 2604 OID 16773)
-- Name: match id_match; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.match ALTER COLUMN id_match SET DEFAULT nextval('public.match_id_match_seq'::regclass);


--
-- TOC entry 4952 (class 2604 OID 16702)
-- Name: skill id_skill; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.skill ALTER COLUMN id_skill SET DEFAULT nextval('public.skill_id_skill_seq'::regclass);


--
-- TOC entry 4949 (class 2604 OID 16648)
-- Name: usuario id_usuario; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario ALTER COLUMN id_usuario SET DEFAULT nextval('public.usuario_id_usuario_seq'::regclass);


--
-- TOC entry 4950 (class 2604 OID 16681)
-- Name: vaga id_vaga; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaga ALTER COLUMN id_vaga SET DEFAULT nextval('public.vaga_id_vaga_seq'::regclass);


--
-- TOC entry 5190 (class 0 OID 16759)
-- Dependencies: 238
-- Data for Name: avaliacao; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.avaliacao (id_avaliacao, id_candidato, id_empresa, data_aval, percentual_compatibilidade) FROM stdin;
1	1	3	2026-06-08	92.50
\.


--
-- TOC entry 5173 (class 0 OID 16658)
-- Dependencies: 221
-- Data for Name: candidato; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.candidato (id_candidato, cpf, data_nascimento) FROM stdin;
1	11122233344	2001-05-15
2	55566677788	1999-10-22
5	22233344455	1998-03-12
6	99988877766	1995-07-25
9	12345678901	2001-05-10
10	98765432100	1999-09-20
\.


--
-- TOC entry 5183 (class 0 OID 16721)
-- Dependencies: 231
-- Data for Name: candidato_skill; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.candidato_skill (id_candidato, id_skill, anos_exp, nivel) FROM stdin;
1	1	1	Júnior
1	3	1	Básico
2	2	2	Pleno
5	5	4	Pleno
5	6	2	Júnior
6	7	5	Sênior
\.


--
-- TOC entry 5186 (class 0 OID 16737)
-- Dependencies: 234
-- Data for Name: curtida_candidato; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.curtida_candidato (id_curt_cand, id_candidato, id_vaga, dt_curtd) FROM stdin;
1	1	1	2026-06-08
2	9	2	2026-06-10
\.


--
-- TOC entry 5188 (class 0 OID 16748)
-- Dependencies: 236
-- Data for Name: curtida_empresa; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.curtida_empresa (id_curt_emp, id_candidato, id_vaga, dt_curtd) FROM stdin;
1	1	1	2026-06-08
2	6	4	2026-06-09
4	9	2	2026-06-10
\.


--
-- TOC entry 5174 (class 0 OID 16668)
-- Dependencies: 222
-- Data for Name: empresa; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.empresa (id_empresa, cnpj) FROM stdin;
3	12345678000199
4	98765432000111
7	11222333000144
8	55666777000188
11	12345678400199
12	98765432300188
\.


--
-- TOC entry 5194 (class 0 OID 16951)
-- Dependencies: 248
-- Data for Name: endereco; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.endereco (id_endereco, id_usuario, pais, estado, cep) FROM stdin;
\.


--
-- TOC entry 5178 (class 0 OID 16690)
-- Dependencies: 226
-- Data for Name: experiencia_prof; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.experiencia_prof (id_exp, id_candidato, emp_antiga, cargo, data_inicio, data_fim) FROM stdin;
1	1	Projeto Universitário	Desenvolvedor Full-Stack	2025-01-10	2026-03-01
2	2	Agência Web	Estagiária Frontend	2024-05-01	2025-12-15
\.


--
-- TOC entry 5192 (class 0 OID 16770)
-- Dependencies: 240
-- Data for Name: match; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.match (id_match, id_curt_cand, id_curt_emp, data_match, status) FROM stdin;
1	1	1	2026-06-08	Ativo
2	2	4	2026-06-10	MATCH
\.


--
-- TOC entry 5180 (class 0 OID 16699)
-- Dependencies: 228
-- Data for Name: skill; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.skill (id_skill, nome, descricao) FROM stdin;
1	Java	Linguagem de programação orientada a objetos.
2	TypeScript	Superset tipado do JavaScript.
3	Scrum	Framework de gerenciamento ágil de projetos.
4	Comunicação	Habilidade de expressar ideias de forma clara.
5	C	Linguagem de programação estruturada de baixo nível.
6	Assembly	Linguagem de montagem para interação direta com o hardware.
7	Liderança Técnica	Capacidade de guiar equipes e definir arquiteturas.
\.


--
-- TOC entry 5182 (class 0 OID 16715)
-- Dependencies: 230
-- Data for Name: skill_comportamental; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.skill_comportamental (id_skill, categoria_comportamental) FROM stdin;
3	Metodologia
4	Soft Skill
7	Gestão e Liderança
\.


--
-- TOC entry 5181 (class 0 OID 16709)
-- Dependencies: 229
-- Data for Name: skill_tecnica; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.skill_tecnica (id_skill, categoria_tecnica) FROM stdin;
1	Backend
2	Frontend
5	Baixo Nível
6	Baixo Nível
\.


--
-- TOC entry 5172 (class 0 OID 16645)
-- Dependencies: 220
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuario (id_usuario, nome, email, descricao) FROM stdin;
1	Nathan Oliveira	nathan@email.com	Estudante de Sistemas de Informação, técnico em Agroecologia e focado em Full-Stack.
2	Ana Souza	ana@email.com	Desenvolvedora Frontend apaixonada por interfaces e design.
3	ZG Soluções	rh@zgsolucoes.com	Empresa de tecnologia focada em inovação e metodologias ágeis.
4	FAPUR	estagios@fapur.org.br	Fundação de apoio à pesquisa da UFRRJ, buscando talentos em TI.
5	Marcos Silva	marcos.silva@email.com	Desenvolvedor focado em sistemas embarcados e baixo nível.
6	Julia Costa	julia.costa@email.com	Engenheira de Software com foco em arquitetura e liderança.
7	TechCorp IoT	vagas@techcorp.com	Startup de inovação em Internet das Coisas e hardware.
8	Banco Finance	rh@bancofinance.com	Instituição financeira em amplo processo de transformação digital.
9	Carlos Pereira	carlos@email.com	Desenvolvedor Java Jr.
10	Fernanda Lima	fernanda@email.com	Analista de Dados
11	InovaTech	rh@inovatech.com	Empresa focada em soluções de IA
12	DevSolutions	contato@devsolutions.com	Consultoria em desenvolvimento de software
\.


--
-- TOC entry 5176 (class 0 OID 16678)
-- Dependencies: 224
-- Data for Name: vaga; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vaga (id_vaga, id_empresa, titulo_vaga, tipo_vaga, status, descricao) FROM stdin;
1	3	Desenvolvedor Backend Junior	CLT	Aberta	Vaga para atuar com Java, Groovy e metodologias ágeis.
2	4	Estágio em Suporte e TI	Estágio	Aberta	Vaga para auxiliar na manutenção de hardware e redes.
3	7	Desenvolvedor C/C++ Embarcados	PJ	Aberta	Vaga para atuar com microcontroladores e sistemas IoT.
4	8	Engenheiro de Software Sênior	CLT	Aberta	Vaga para liderança técnica em migração de sistemas legado.
\.


--
-- TOC entry 5184 (class 0 OID 16728)
-- Dependencies: 232
-- Data for Name: vaga_skill; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vaga_skill (id_vaga, id_skill, peso) FROM stdin;
1	1	5
1	3	3
2	4	4
3	5	5
3	6	3
4	7	5
\.


--
-- TOC entry 5209 (class 0 OID 0)
-- Dependencies: 237
-- Name: avaliacao_id_avaliacao_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.avaliacao_id_avaliacao_seq', 1, true);


--
-- TOC entry 5210 (class 0 OID 0)
-- Dependencies: 233
-- Name: curtida_candidato_id_curt_cand_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.curtida_candidato_id_curt_cand_seq', 2, true);


--
-- TOC entry 5211 (class 0 OID 0)
-- Dependencies: 235
-- Name: curtida_empresa_id_curt_emp_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.curtida_empresa_id_curt_emp_seq', 4, true);


--
-- TOC entry 5212 (class 0 OID 0)
-- Dependencies: 247
-- Name: endereco_id_endereco_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.endereco_id_endereco_seq', 1, false);


--
-- TOC entry 5213 (class 0 OID 0)
-- Dependencies: 225
-- Name: experiencia_prof_id_exp_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.experiencia_prof_id_exp_seq', 2, true);


--
-- TOC entry 5214 (class 0 OID 0)
-- Dependencies: 239
-- Name: match_id_match_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.match_id_match_seq', 2, true);


--
-- TOC entry 5215 (class 0 OID 0)
-- Dependencies: 227
-- Name: skill_id_skill_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.skill_id_skill_seq', 7, true);


--
-- TOC entry 5216 (class 0 OID 0)
-- Dependencies: 219
-- Name: usuario_id_usuario_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuario_id_usuario_seq', 12, true);


--
-- TOC entry 5217 (class 0 OID 0)
-- Dependencies: 223
-- Name: vaga_id_vaga_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vaga_id_vaga_seq', 4, true);


--
-- TOC entry 4989 (class 2606 OID 16768)
-- Name: avaliacao avaliacao_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.avaliacao
    ADD CONSTRAINT avaliacao_pkey PRIMARY KEY (id_avaliacao);


--
-- TOC entry 4963 (class 2606 OID 16667)
-- Name: candidato candidato_cpf_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.candidato
    ADD CONSTRAINT candidato_cpf_key UNIQUE (cpf);


--
-- TOC entry 4965 (class 2606 OID 16665)
-- Name: candidato candidato_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.candidato
    ADD CONSTRAINT candidato_pkey PRIMARY KEY (id_candidato);


--
-- TOC entry 4981 (class 2606 OID 16727)
-- Name: candidato_skill candidato_skill_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.candidato_skill
    ADD CONSTRAINT candidato_skill_pkey PRIMARY KEY (id_candidato, id_skill);


--
-- TOC entry 4985 (class 2606 OID 16746)
-- Name: curtida_candidato curtida_candidato_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curtida_candidato
    ADD CONSTRAINT curtida_candidato_pkey PRIMARY KEY (id_curt_cand);


--
-- TOC entry 4987 (class 2606 OID 16757)
-- Name: curtida_empresa curtida_empresa_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curtida_empresa
    ADD CONSTRAINT curtida_empresa_pkey PRIMARY KEY (id_curt_emp);


--
-- TOC entry 4967 (class 2606 OID 16676)
-- Name: empresa empresa_cnpj_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.empresa
    ADD CONSTRAINT empresa_cnpj_key UNIQUE (cnpj);


--
-- TOC entry 4969 (class 2606 OID 16674)
-- Name: empresa empresa_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.empresa
    ADD CONSTRAINT empresa_pkey PRIMARY KEY (id_empresa);


--
-- TOC entry 4993 (class 2606 OID 16963)
-- Name: endereco endereco_id_usuario_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.endereco
    ADD CONSTRAINT endereco_id_usuario_key UNIQUE (id_usuario);


--
-- TOC entry 4995 (class 2606 OID 16961)
-- Name: endereco endereco_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.endereco
    ADD CONSTRAINT endereco_pkey PRIMARY KEY (id_endereco);


--
-- TOC entry 4973 (class 2606 OID 16697)
-- Name: experiencia_prof experiencia_prof_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.experiencia_prof
    ADD CONSTRAINT experiencia_prof_pkey PRIMARY KEY (id_exp);


--
-- TOC entry 4991 (class 2606 OID 16779)
-- Name: match match_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_pkey PRIMARY KEY (id_match);


--
-- TOC entry 4979 (class 2606 OID 16720)
-- Name: skill_comportamental skill_comportamental_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.skill_comportamental
    ADD CONSTRAINT skill_comportamental_pkey PRIMARY KEY (id_skill);


--
-- TOC entry 4975 (class 2606 OID 16708)
-- Name: skill skill_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.skill
    ADD CONSTRAINT skill_pkey PRIMARY KEY (id_skill);


--
-- TOC entry 4977 (class 2606 OID 16714)
-- Name: skill_tecnica skill_tecnica_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.skill_tecnica
    ADD CONSTRAINT skill_tecnica_pkey PRIMARY KEY (id_skill);


--
-- TOC entry 4959 (class 2606 OID 16657)
-- Name: usuario usuario_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_email_key UNIQUE (email);


--
-- TOC entry 4961 (class 2606 OID 16655)
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4971 (class 2606 OID 16688)
-- Name: vaga vaga_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaga
    ADD CONSTRAINT vaga_pkey PRIMARY KEY (id_vaga);


--
-- TOC entry 4983 (class 2606 OID 16735)
-- Name: vaga_skill vaga_skill_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaga_skill
    ADD CONSTRAINT vaga_skill_pkey PRIMARY KEY (id_vaga, id_skill);


--
-- TOC entry 5015 (class 2620 OID 16970)
-- Name: curtida_candidato trg_match_candidato; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_match_candidato AFTER INSERT ON public.curtida_candidato FOR EACH ROW EXECUTE FUNCTION public.verificar_match();


--
-- TOC entry 5016 (class 2620 OID 16971)
-- Name: curtida_empresa trg_match_empresa; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_match_empresa AFTER INSERT ON public.curtida_empresa FOR EACH ROW EXECUTE FUNCTION public.verificar_match();


--
-- TOC entry 5010 (class 2606 OID 16850)
-- Name: avaliacao avaliacao_id_candidato_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.avaliacao
    ADD CONSTRAINT avaliacao_id_candidato_fkey FOREIGN KEY (id_candidato) REFERENCES public.candidato(id_candidato) ON DELETE CASCADE;


--
-- TOC entry 5011 (class 2606 OID 16855)
-- Name: avaliacao avaliacao_id_empresa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.avaliacao
    ADD CONSTRAINT avaliacao_id_empresa_fkey FOREIGN KEY (id_empresa) REFERENCES public.empresa(id_empresa) ON DELETE CASCADE;


--
-- TOC entry 4996 (class 2606 OID 16780)
-- Name: candidato candidato_id_candidato_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.candidato
    ADD CONSTRAINT candidato_id_candidato_fkey FOREIGN KEY (id_candidato) REFERENCES public.usuario(id_usuario) ON DELETE CASCADE;


--
-- TOC entry 5002 (class 2606 OID 16810)
-- Name: candidato_skill candidato_skill_id_candidato_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.candidato_skill
    ADD CONSTRAINT candidato_skill_id_candidato_fkey FOREIGN KEY (id_candidato) REFERENCES public.candidato(id_candidato) ON DELETE CASCADE;


--
-- TOC entry 5003 (class 2606 OID 16815)
-- Name: candidato_skill candidato_skill_id_skill_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.candidato_skill
    ADD CONSTRAINT candidato_skill_id_skill_fkey FOREIGN KEY (id_skill) REFERENCES public.skill(id_skill) ON DELETE CASCADE;


--
-- TOC entry 5006 (class 2606 OID 16830)
-- Name: curtida_candidato curtida_candidato_id_candidato_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curtida_candidato
    ADD CONSTRAINT curtida_candidato_id_candidato_fkey FOREIGN KEY (id_candidato) REFERENCES public.candidato(id_candidato) ON DELETE CASCADE;


--
-- TOC entry 5007 (class 2606 OID 16835)
-- Name: curtida_candidato curtida_candidato_id_vaga_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curtida_candidato
    ADD CONSTRAINT curtida_candidato_id_vaga_fkey FOREIGN KEY (id_vaga) REFERENCES public.vaga(id_vaga) ON DELETE CASCADE;


--
-- TOC entry 5008 (class 2606 OID 16840)
-- Name: curtida_empresa curtida_empresa_id_candidato_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curtida_empresa
    ADD CONSTRAINT curtida_empresa_id_candidato_fkey FOREIGN KEY (id_candidato) REFERENCES public.candidato(id_candidato) ON DELETE CASCADE;


--
-- TOC entry 5009 (class 2606 OID 16845)
-- Name: curtida_empresa curtida_empresa_id_vaga_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.curtida_empresa
    ADD CONSTRAINT curtida_empresa_id_vaga_fkey FOREIGN KEY (id_vaga) REFERENCES public.vaga(id_vaga) ON DELETE CASCADE;


--
-- TOC entry 4997 (class 2606 OID 16785)
-- Name: empresa empresa_id_empresa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.empresa
    ADD CONSTRAINT empresa_id_empresa_fkey FOREIGN KEY (id_empresa) REFERENCES public.usuario(id_usuario) ON DELETE CASCADE;


--
-- TOC entry 5014 (class 2606 OID 16964)
-- Name: endereco endereco_id_usuario_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.endereco
    ADD CONSTRAINT endereco_id_usuario_fkey FOREIGN KEY (id_usuario) REFERENCES public.usuario(id_usuario) ON DELETE CASCADE;


--
-- TOC entry 4999 (class 2606 OID 16795)
-- Name: experiencia_prof experiencia_prof_id_candidato_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.experiencia_prof
    ADD CONSTRAINT experiencia_prof_id_candidato_fkey FOREIGN KEY (id_candidato) REFERENCES public.candidato(id_candidato) ON DELETE CASCADE;


--
-- TOC entry 5012 (class 2606 OID 16860)
-- Name: match match_id_curt_cand_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_id_curt_cand_fkey FOREIGN KEY (id_curt_cand) REFERENCES public.curtida_candidato(id_curt_cand) ON DELETE CASCADE;


--
-- TOC entry 5013 (class 2606 OID 16865)
-- Name: match match_id_curt_emp_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.match
    ADD CONSTRAINT match_id_curt_emp_fkey FOREIGN KEY (id_curt_emp) REFERENCES public.curtida_empresa(id_curt_emp) ON DELETE CASCADE;


--
-- TOC entry 5001 (class 2606 OID 16805)
-- Name: skill_comportamental skill_comportamental_id_skill_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.skill_comportamental
    ADD CONSTRAINT skill_comportamental_id_skill_fkey FOREIGN KEY (id_skill) REFERENCES public.skill(id_skill) ON DELETE CASCADE;


--
-- TOC entry 5000 (class 2606 OID 16800)
-- Name: skill_tecnica skill_tecnica_id_skill_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.skill_tecnica
    ADD CONSTRAINT skill_tecnica_id_skill_fkey FOREIGN KEY (id_skill) REFERENCES public.skill(id_skill) ON DELETE CASCADE;


--
-- TOC entry 4998 (class 2606 OID 16790)
-- Name: vaga vaga_id_empresa_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaga
    ADD CONSTRAINT vaga_id_empresa_fkey FOREIGN KEY (id_empresa) REFERENCES public.empresa(id_empresa) ON DELETE CASCADE;


--
-- TOC entry 5004 (class 2606 OID 16825)
-- Name: vaga_skill vaga_skill_id_skill_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaga_skill
    ADD CONSTRAINT vaga_skill_id_skill_fkey FOREIGN KEY (id_skill) REFERENCES public.skill(id_skill) ON DELETE CASCADE;


--
-- TOC entry 5005 (class 2606 OID 16820)
-- Name: vaga_skill vaga_skill_id_vaga_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vaga_skill
    ADD CONSTRAINT vaga_skill_id_vaga_fkey FOREIGN KEY (id_vaga) REFERENCES public.vaga(id_vaga) ON DELETE CASCADE;


-- Completed on 2026-06-15 09:29:33

--
-- PostgreSQL database dump complete
--

\unrestrict iFFKS8Q9A37V2tFTdHwEK6k6FFY0wnt0AL1VBuZSQEHowVZK4IKYRwmjXwf28u6

