--
-- PostgreSQL database dump
--

\restrict LrJzj1NzcGQBdaZqfytKwJx8GleLCl07Fc30W6VkyuBljdRxb8X9yO4qFeeXXBk

-- Dumped from database version 17.7
-- Dumped by pg_dump version 17.7

-- Started on 2026-05-26 02:02:01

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

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 222 (class 1259 OID 74044)
-- Name: emprestimos; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.emprestimos (
    id_emprestimo integer NOT NULL,
    data_emprestimo date DEFAULT CURRENT_DATE NOT NULL,
    data_prevista_devolucao date NOT NULL,
    data_real_devolucao date,
    multa numeric(10,2) DEFAULT 0.00,
    status character varying(20) DEFAULT 'Emprestado'::character varying,
    id_usuario integer NOT NULL,
    id_livro integer NOT NULL,
    CONSTRAINT emprestimos_multa_check CHECK ((multa >= (0)::numeric)),
    CONSTRAINT emprestimos_status_check CHECK (((status)::text = ANY ((ARRAY['Ativo'::character varying, 'Devolvido'::character varying, 'Emprestado'::character varying])::text[])))
);


ALTER TABLE public.emprestimos OWNER TO postgres;

--
-- TOC entry 221 (class 1259 OID 74043)
-- Name: emprestimos_id_emprestimo_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.emprestimos_id_emprestimo_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.emprestimos_id_emprestimo_seq OWNER TO postgres;

--
-- TOC entry 4829 (class 0 OID 0)
-- Dependencies: 221
-- Name: emprestimos_id_emprestimo_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.emprestimos_id_emprestimo_seq OWNED BY public.emprestimos.id_emprestimo;


--
-- TOC entry 220 (class 1259 OID 74035)
-- Name: livros; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.livros (
    id_livro integer NOT NULL,
    nome character varying(200) NOT NULL,
    autor character varying(150) NOT NULL,
    quantidade integer DEFAULT 0 NOT NULL,
    faixa_etaria character varying(10) NOT NULL,
    categoria character varying(100),
    ano_publicacao integer,
    CONSTRAINT livros_quantidade_check CHECK ((quantidade >= 0))
);


ALTER TABLE public.livros OWNER TO postgres;

--
-- TOC entry 219 (class 1259 OID 74034)
-- Name: livros_id_livro_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.livros_id_livro_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.livros_id_livro_seq OWNER TO postgres;

--
-- TOC entry 4830 (class 0 OID 0)
-- Dependencies: 219
-- Name: livros_id_livro_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.livros_id_livro_seq OWNED BY public.livros.id_livro;


--
-- TOC entry 218 (class 1259 OID 74022)
-- Name: usuarios; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.usuarios (
    id_usuario integer NOT NULL,
    nome character varying(150) NOT NULL,
    data_nascimento date NOT NULL,
    email character varying(100),
    senha character varying(255) NOT NULL,
    status character varying(20) DEFAULT 'Ativo'::character varying,
    CONSTRAINT usuarios_status_check CHECK (((status)::text = ANY ((ARRAY['Ativo'::character varying, 'Inativo'::character varying])::text[])))
);


ALTER TABLE public.usuarios OWNER TO postgres;

--
-- TOC entry 217 (class 1259 OID 74021)
-- Name: usuarios_id_usuario_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.usuarios_id_usuario_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.usuarios_id_usuario_seq OWNER TO postgres;

--
-- TOC entry 4831 (class 0 OID 0)
-- Dependencies: 217
-- Name: usuarios_id_usuario_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.usuarios_id_usuario_seq OWNED BY public.usuarios.id_usuario;


--
-- TOC entry 4655 (class 2604 OID 74047)
-- Name: emprestimos id_emprestimo; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.emprestimos ALTER COLUMN id_emprestimo SET DEFAULT nextval('public.emprestimos_id_emprestimo_seq'::regclass);


--
-- TOC entry 4653 (class 2604 OID 74038)
-- Name: livros id_livro; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.livros ALTER COLUMN id_livro SET DEFAULT nextval('public.livros_id_livro_seq'::regclass);


--
-- TOC entry 4651 (class 2604 OID 74025)
-- Name: usuarios id_usuario; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios ALTER COLUMN id_usuario SET DEFAULT nextval('public.usuarios_id_usuario_seq'::regclass);


--
-- TOC entry 4823 (class 0 OID 74044)
-- Dependencies: 222
-- Data for Name: emprestimos; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.emprestimos (id_emprestimo, data_emprestimo, data_prevista_devolucao, data_real_devolucao, multa, status, id_usuario, id_livro) FROM stdin;
5	2026-05-10	2026-05-28	2026-05-26	0.00	Devolvido	3	1
\.


--
-- TOC entry 4821 (class 0 OID 74035)
-- Dependencies: 220
-- Data for Name: livros; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.livros (id_livro, nome, autor, quantidade, faixa_etaria, categoria, ano_publicacao) FROM stdin;
2	O Iluminado	Stephen King	2	18	Terror	1977
3	Livro Esgotado	Autor Desconhecido	0	12	Suspense	2020
4	Dom Pedro	Tiao	2	Livre	Mundo	2026
1	Dom Casmurro	Machado de Assis	5	Livre	Romance	1899
\.


--
-- TOC entry 4819 (class 0 OID 74022)
-- Dependencies: 218
-- Data for Name: usuarios; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.usuarios (id_usuario, nome, data_nascimento, email, senha, status) FROM stdin;
1	Administrador do Sistema	1990-05-15	admin@biblioteca.com	123456	Ativo
2	João Silva	2010-08-20	joao@email.com	senha123	Ativo
3	KAIQUE RODRIGUES DOS SANTOS	2006-08-13	sdkaiquerodrigues@gmail.com	123456	Ativo
\.


--
-- TOC entry 4832 (class 0 OID 0)
-- Dependencies: 221
-- Name: emprestimos_id_emprestimo_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.emprestimos_id_emprestimo_seq', 5, true);


--
-- TOC entry 4833 (class 0 OID 0)
-- Dependencies: 219
-- Name: livros_id_livro_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.livros_id_livro_seq', 4, true);


--
-- TOC entry 4834 (class 0 OID 0)
-- Dependencies: 217
-- Name: usuarios_id_usuario_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.usuarios_id_usuario_seq', 3, true);


--
-- TOC entry 4670 (class 2606 OID 74054)
-- Name: emprestimos emprestimos_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.emprestimos
    ADD CONSTRAINT emprestimos_pkey PRIMARY KEY (id_emprestimo);


--
-- TOC entry 4668 (class 2606 OID 74042)
-- Name: livros livros_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.livros
    ADD CONSTRAINT livros_pkey PRIMARY KEY (id_livro);


--
-- TOC entry 4664 (class 2606 OID 74033)
-- Name: usuarios usuarios_email_key; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_email_key UNIQUE (email);


--
-- TOC entry 4666 (class 2606 OID 74031)
-- Name: usuarios usuarios_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.usuarios
    ADD CONSTRAINT usuarios_pkey PRIMARY KEY (id_usuario);


--
-- TOC entry 4671 (class 2606 OID 74060)
-- Name: emprestimos fk_livro; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.emprestimos
    ADD CONSTRAINT fk_livro FOREIGN KEY (id_livro) REFERENCES public.livros(id_livro) ON DELETE RESTRICT;


--
-- TOC entry 4672 (class 2606 OID 74055)
-- Name: emprestimos fk_usuario; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.emprestimos
    ADD CONSTRAINT fk_usuario FOREIGN KEY (id_usuario) REFERENCES public.usuarios(id_usuario) ON DELETE RESTRICT;


-- Completed on 2026-05-26 02:02:01

--
-- PostgreSQL database dump complete
--

\unrestrict LrJzj1NzcGQBdaZqfytKwJx8GleLCl07Fc30W6VkyuBljdRxb8X9yO4qFeeXXBk

