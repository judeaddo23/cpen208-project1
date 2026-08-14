--
-- PostgreSQL database dump
--

\restrict D2RKNSPgWP9cM68cIYh0lD24kLhCAsSBhtfYaV76AYlVn71uoj8p4ElOiqS62uC

-- Dumped from database version 18.4
-- Dumped by pg_dump version 18.4

-- Started on 2026-08-14 00:04:42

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
-- TOC entry 6 (class 2615 OID 16385)
-- Name: academic; Type: SCHEMA; Schema: -; Owner: postgres
--

CREATE SCHEMA academic;


ALTER SCHEMA academic OWNER TO postgres;

--
-- TOC entry 239 (class 1255 OID 16552)
-- Name: get_outstanding_fees(); Type: FUNCTION; Schema: academic; Owner: postgres
--

CREATE FUNCTION academic.get_outstanding_fees() RETURNS json
    LANGUAGE plpgsql
    AS $$
DECLARE
    result JSON;
BEGIN
    SELECT json_agg(row_to_json(t))
    INTO result
    FROM (
        SELECT
            s.student_id,
            s.index_number,
            s.first_name || ' ' || s.last_name AS full_name,
            s.program,
            s.level,
            COALESCE(fs.amount_due, 0)          AS amount_due,
            COALESCE(SUM(fp.amount_paid), 0)    AS amount_paid,
            COALESCE(fs.amount_due, 0) - COALESCE(SUM(fp.amount_paid), 0) AS outstanding_balance
        FROM academic.students s
        LEFT JOIN academic.fee_structure fs
               ON fs.program = s.program AND fs.level = s.level
        LEFT JOIN academic.fee_payments fp
               ON fp.student_id = s.student_id
        GROUP BY s.student_id, s.index_number, s.first_name, s.last_name,
                 s.program, s.level, fs.amount_due
        ORDER BY s.student_id
    ) t;

    RETURN result;
END;
$$;


ALTER FUNCTION academic.get_outstanding_fees() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- TOC entry 222 (class 1259 OID 16406)
-- Name: courses; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.courses (
    course_code character varying(10) NOT NULL,
    title character varying(150) NOT NULL,
    credits integer NOT NULL
);


ALTER TABLE academic.courses OWNER TO postgres;

--
-- TOC entry 224 (class 1259 OID 16415)
-- Name: enrollments; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.enrollments (
    enrollment_id integer NOT NULL,
    student_id integer NOT NULL,
    course_code character varying(10) NOT NULL,
    semester character varying(30) NOT NULL,
    grade character varying(5)
);


ALTER TABLE academic.enrollments OWNER TO postgres;

--
-- TOC entry 223 (class 1259 OID 16414)
-- Name: enrollments_enrollment_id_seq; Type: SEQUENCE; Schema: academic; Owner: postgres
--

CREATE SEQUENCE academic.enrollments_enrollment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE academic.enrollments_enrollment_id_seq OWNER TO postgres;

--
-- TOC entry 5086 (class 0 OID 0)
-- Dependencies: 223
-- Name: enrollments_enrollment_id_seq; Type: SEQUENCE OWNED BY; Schema: academic; Owner: postgres
--

ALTER SEQUENCE academic.enrollments_enrollment_id_seq OWNED BY academic.enrollments.enrollment_id;


--
-- TOC entry 236 (class 1259 OID 16533)
-- Name: fee_payments; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.fee_payments (
    payment_id integer NOT NULL,
    student_id integer NOT NULL,
    amount_paid numeric(10,2) NOT NULL,
    payment_date date DEFAULT CURRENT_DATE NOT NULL,
    semester character varying(30) NOT NULL
);


ALTER TABLE academic.fee_payments OWNER TO postgres;

--
-- TOC entry 235 (class 1259 OID 16532)
-- Name: fee_payments_payment_id_seq; Type: SEQUENCE; Schema: academic; Owner: postgres
--

CREATE SEQUENCE academic.fee_payments_payment_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE academic.fee_payments_payment_id_seq OWNER TO postgres;

--
-- TOC entry 5087 (class 0 OID 0)
-- Dependencies: 235
-- Name: fee_payments_payment_id_seq; Type: SEQUENCE OWNED BY; Schema: academic; Owner: postgres
--

ALTER SEQUENCE academic.fee_payments_payment_id_seq OWNED BY academic.fee_payments.payment_id;


--
-- TOC entry 234 (class 1259 OID 16519)
-- Name: fee_structure; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.fee_structure (
    fee_id integer NOT NULL,
    program character varying(100) NOT NULL,
    level integer NOT NULL,
    semester character varying(30) NOT NULL,
    amount_due numeric(10,2) NOT NULL
);


ALTER TABLE academic.fee_structure OWNER TO postgres;

--
-- TOC entry 233 (class 1259 OID 16518)
-- Name: fee_structure_fee_id_seq; Type: SEQUENCE; Schema: academic; Owner: postgres
--

CREATE SEQUENCE academic.fee_structure_fee_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE academic.fee_structure_fee_id_seq OWNER TO postgres;

--
-- TOC entry 5088 (class 0 OID 0)
-- Dependencies: 233
-- Name: fee_structure_fee_id_seq; Type: SEQUENCE OWNED BY; Schema: academic; Owner: postgres
--

ALTER SEQUENCE academic.fee_structure_fee_id_seq OWNED BY academic.fee_structure.fee_id;


--
-- TOC entry 228 (class 1259 OID 16451)
-- Name: lecturer_courses; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.lecturer_courses (
    id integer NOT NULL,
    lecturer_id integer NOT NULL,
    course_code character varying(10) NOT NULL,
    semester character varying(30) NOT NULL
);


ALTER TABLE academic.lecturer_courses OWNER TO postgres;

--
-- TOC entry 227 (class 1259 OID 16450)
-- Name: lecturer_courses_id_seq; Type: SEQUENCE; Schema: academic; Owner: postgres
--

CREATE SEQUENCE academic.lecturer_courses_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE academic.lecturer_courses_id_seq OWNER TO postgres;

--
-- TOC entry 5089 (class 0 OID 0)
-- Dependencies: 227
-- Name: lecturer_courses_id_seq; Type: SEQUENCE OWNED BY; Schema: academic; Owner: postgres
--

ALTER SEQUENCE academic.lecturer_courses_id_seq OWNED BY academic.lecturer_courses.id;


--
-- TOC entry 232 (class 1259 OID 16490)
-- Name: lecturer_tas; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.lecturer_tas (
    id integer NOT NULL,
    lecturer_id integer NOT NULL,
    ta_id integer NOT NULL,
    course_code character varying(10) NOT NULL,
    semester character varying(30) NOT NULL
);


ALTER TABLE academic.lecturer_tas OWNER TO postgres;

--
-- TOC entry 231 (class 1259 OID 16489)
-- Name: lecturer_tas_id_seq; Type: SEQUENCE; Schema: academic; Owner: postgres
--

CREATE SEQUENCE academic.lecturer_tas_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE academic.lecturer_tas_id_seq OWNER TO postgres;

--
-- TOC entry 5090 (class 0 OID 0)
-- Dependencies: 231
-- Name: lecturer_tas_id_seq; Type: SEQUENCE OWNED BY; Schema: academic; Owner: postgres
--

ALTER SEQUENCE academic.lecturer_tas_id_seq OWNED BY academic.lecturer_tas.id;


--
-- TOC entry 226 (class 1259 OID 16438)
-- Name: lecturers; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.lecturers (
    lecturer_id integer NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    email character varying(100) NOT NULL,
    office character varying(50)
);


ALTER TABLE academic.lecturers OWNER TO postgres;

--
-- TOC entry 225 (class 1259 OID 16437)
-- Name: lecturers_lecturer_id_seq; Type: SEQUENCE; Schema: academic; Owner: postgres
--

CREATE SEQUENCE academic.lecturers_lecturer_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE academic.lecturers_lecturer_id_seq OWNER TO postgres;

--
-- TOC entry 5091 (class 0 OID 0)
-- Dependencies: 225
-- Name: lecturers_lecturer_id_seq; Type: SEQUENCE OWNED BY; Schema: academic; Owner: postgres
--

ALTER SEQUENCE academic.lecturers_lecturer_id_seq OWNED BY academic.lecturers.lecturer_id;


--
-- TOC entry 221 (class 1259 OID 16387)
-- Name: students; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.students (
    student_id integer NOT NULL,
    index_number character varying(20) NOT NULL,
    first_name character varying(50) NOT NULL,
    last_name character varying(50) NOT NULL,
    email character varying(100) NOT NULL,
    program character varying(100) NOT NULL,
    level integer NOT NULL,
    date_enrolled date DEFAULT CURRENT_DATE NOT NULL
);


ALTER TABLE academic.students OWNER TO postgres;

--
-- TOC entry 220 (class 1259 OID 16386)
-- Name: students_student_id_seq; Type: SEQUENCE; Schema: academic; Owner: postgres
--

CREATE SEQUENCE academic.students_student_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE academic.students_student_id_seq OWNER TO postgres;

--
-- TOC entry 5092 (class 0 OID 0)
-- Dependencies: 220
-- Name: students_student_id_seq; Type: SEQUENCE OWNED BY; Schema: academic; Owner: postgres
--

ALTER SEQUENCE academic.students_student_id_seq OWNED BY academic.students.student_id;


--
-- TOC entry 230 (class 1259 OID 16474)
-- Name: teaching_assistants; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.teaching_assistants (
    ta_id integer NOT NULL,
    student_id integer NOT NULL
);


ALTER TABLE academic.teaching_assistants OWNER TO postgres;

--
-- TOC entry 229 (class 1259 OID 16473)
-- Name: teaching_assistants_ta_id_seq; Type: SEQUENCE; Schema: academic; Owner: postgres
--

CREATE SEQUENCE academic.teaching_assistants_ta_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE academic.teaching_assistants_ta_id_seq OWNER TO postgres;

--
-- TOC entry 5093 (class 0 OID 0)
-- Dependencies: 229
-- Name: teaching_assistants_ta_id_seq; Type: SEQUENCE OWNED BY; Schema: academic; Owner: postgres
--

ALTER SEQUENCE academic.teaching_assistants_ta_id_seq OWNED BY academic.teaching_assistants.ta_id;


--
-- TOC entry 238 (class 1259 OID 16554)
-- Name: users; Type: TABLE; Schema: academic; Owner: postgres
--

CREATE TABLE academic.users (
    user_id integer NOT NULL,
    full_name character varying(100) NOT NULL,
    email character varying(100) NOT NULL,
    password_hash text NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE academic.users OWNER TO postgres;

--
-- TOC entry 237 (class 1259 OID 16553)
-- Name: users_user_id_seq; Type: SEQUENCE; Schema: academic; Owner: postgres
--

CREATE SEQUENCE academic.users_user_id_seq
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE academic.users_user_id_seq OWNER TO postgres;

--
-- TOC entry 5094 (class 0 OID 0)
-- Dependencies: 237
-- Name: users_user_id_seq; Type: SEQUENCE OWNED BY; Schema: academic; Owner: postgres
--

ALTER SEQUENCE academic.users_user_id_seq OWNED BY academic.users.user_id;


--
-- TOC entry 4858 (class 2604 OID 16418)
-- Name: enrollments enrollment_id; Type: DEFAULT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.enrollments ALTER COLUMN enrollment_id SET DEFAULT nextval('academic.enrollments_enrollment_id_seq'::regclass);


--
-- TOC entry 4864 (class 2604 OID 16536)
-- Name: fee_payments payment_id; Type: DEFAULT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.fee_payments ALTER COLUMN payment_id SET DEFAULT nextval('academic.fee_payments_payment_id_seq'::regclass);


--
-- TOC entry 4863 (class 2604 OID 16522)
-- Name: fee_structure fee_id; Type: DEFAULT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.fee_structure ALTER COLUMN fee_id SET DEFAULT nextval('academic.fee_structure_fee_id_seq'::regclass);


--
-- TOC entry 4860 (class 2604 OID 16454)
-- Name: lecturer_courses id; Type: DEFAULT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_courses ALTER COLUMN id SET DEFAULT nextval('academic.lecturer_courses_id_seq'::regclass);


--
-- TOC entry 4862 (class 2604 OID 16493)
-- Name: lecturer_tas id; Type: DEFAULT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_tas ALTER COLUMN id SET DEFAULT nextval('academic.lecturer_tas_id_seq'::regclass);


--
-- TOC entry 4859 (class 2604 OID 16441)
-- Name: lecturers lecturer_id; Type: DEFAULT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturers ALTER COLUMN lecturer_id SET DEFAULT nextval('academic.lecturers_lecturer_id_seq'::regclass);


--
-- TOC entry 4856 (class 2604 OID 16390)
-- Name: students student_id; Type: DEFAULT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.students ALTER COLUMN student_id SET DEFAULT nextval('academic.students_student_id_seq'::regclass);


--
-- TOC entry 4861 (class 2604 OID 16477)
-- Name: teaching_assistants ta_id; Type: DEFAULT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.teaching_assistants ALTER COLUMN ta_id SET DEFAULT nextval('academic.teaching_assistants_ta_id_seq'::regclass);


--
-- TOC entry 4866 (class 2604 OID 16557)
-- Name: users user_id; Type: DEFAULT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.users ALTER COLUMN user_id SET DEFAULT nextval('academic.users_user_id_seq'::regclass);


--
-- TOC entry 5064 (class 0 OID 16406)
-- Dependencies: 222
-- Data for Name: courses; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.courses (course_code, title, credits) FROM stdin;
CPEN 208	Introduction to Software Engineering	3
CPEN 206	Linear Circuits	3
CPEN 204	Data Structures and Algorithms	3
CPEN 212	Data Communications	3
\.


--
-- TOC entry 5066 (class 0 OID 16415)
-- Dependencies: 224
-- Data for Name: enrollments; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.enrollments (enrollment_id, student_id, course_code, semester, grade) FROM stdin;
1	1	CPEN 208	First Semester 2025/2026	\N
2	2	CPEN 208	First Semester 2025/2026	\N
3	3	CPEN 208	First Semester 2025/2026	\N
4	4	CPEN 208	First Semester 2025/2026	\N
5	5	CPEN 208	First Semester 2025/2026	\N
6	6	CPEN 208	First Semester 2025/2026	\N
7	7	CPEN 208	First Semester 2025/2026	\N
8	8	CPEN 208	First Semester 2025/2026	\N
9	1	CPEN 206	First Semester 2025/2026	\N
10	2	CPEN 206	First Semester 2025/2026	\N
11	3	CPEN 206	First Semester 2025/2026	\N
12	4	CPEN 206	First Semester 2025/2026	\N
13	5	CPEN 206	First Semester 2025/2026	\N
14	6	CPEN 206	First Semester 2025/2026	\N
15	7	CPEN 206	First Semester 2025/2026	\N
16	8	CPEN 206	First Semester 2025/2026	\N
17	1	CPEN 204	First Semester 2025/2026	\N
18	2	CPEN 204	First Semester 2025/2026	\N
19	3	CPEN 204	First Semester 2025/2026	\N
20	4	CPEN 204	First Semester 2025/2026	\N
21	5	CPEN 204	First Semester 2025/2026	\N
22	6	CPEN 204	First Semester 2025/2026	\N
23	7	CPEN 204	First Semester 2025/2026	\N
24	8	CPEN 204	First Semester 2025/2026	\N
25	1	CPEN 212	First Semester 2025/2026	\N
26	2	CPEN 212	First Semester 2025/2026	\N
27	3	CPEN 212	First Semester 2025/2026	\N
28	4	CPEN 212	First Semester 2025/2026	\N
29	5	CPEN 212	First Semester 2025/2026	\N
30	6	CPEN 212	First Semester 2025/2026	\N
31	7	CPEN 212	First Semester 2025/2026	\N
32	8	CPEN 212	First Semester 2025/2026	\N
\.


--
-- TOC entry 5078 (class 0 OID 16533)
-- Dependencies: 236
-- Data for Name: fee_payments; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.fee_payments (payment_id, student_id, amount_paid, payment_date, semester) FROM stdin;
1	1	3500.00	2026-08-10	First Semester 2025/2026
2	2	2000.00	2026-08-10	First Semester 2025/2026
3	3	1000.00	2026-08-10	First Semester 2025/2026
4	4	3500.00	2026-08-10	First Semester 2025/2026
5	5	500.00	2026-08-10	First Semester 2025/2026
\.


--
-- TOC entry 5076 (class 0 OID 16519)
-- Dependencies: 234
-- Data for Name: fee_structure; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.fee_structure (fee_id, program, level, semester, amount_due) FROM stdin;
1	BSc. Computer Engineering	200	First Semester 2025/2026	3500.00
\.


--
-- TOC entry 5070 (class 0 OID 16451)
-- Dependencies: 228
-- Data for Name: lecturer_courses; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.lecturer_courses (id, lecturer_id, course_code, semester) FROM stdin;
1	2	CPEN 208	First Semester 2025/2026
2	3	CPEN 206	First Semester 2025/2026
3	4	CPEN 204	First Semester 2025/2026
4	1	CPEN 212	First Semester 2025/2026
\.


--
-- TOC entry 5074 (class 0 OID 16490)
-- Dependencies: 232
-- Data for Name: lecturer_tas; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.lecturer_tas (id, lecturer_id, ta_id, course_code, semester) FROM stdin;
1	2	1	CPEN 208	First Semester 2025/2026
2	4	2	CPEN 204	First Semester 2025/2026
\.


--
-- TOC entry 5068 (class 0 OID 16438)
-- Dependencies: 226
-- Data for Name: lecturers; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.lecturers (lecturer_id, first_name, last_name, email, office) FROM stdin;
1	Peace	Amoatey	p.amoatey@ug.edu.gh	Engineering Block A, Room 12
2	Samuel	Nortey	s.nortey@ug.edu.gh	Engineering Block B, Room 5
3	Grace	Tetteh	g.tetteh@ug.edu.gh	Engineering Block A, Room 8
4	Michael	Quaye	m.quaye@ug.edu.gh	Engineering Block C, Room 3
\.


--
-- TOC entry 5063 (class 0 OID 16387)
-- Dependencies: 221
-- Data for Name: students; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.students (student_id, index_number, first_name, last_name, email, program, level, date_enrolled) FROM stdin;
1	10912345	Jude	Mensah	jude.mensah001@st.ug.edu.gh	BSc. Computer Engineering	200	2026-08-10
2	10912346	Ama	Boateng	ama.boateng002@st.ug.edu.gh	BSc. Computer Engineering	200	2026-08-10
3	10912347	Kofi	Owusu	kofi.owusu003@st.ug.edu.gh	BSc. Computer Engineering	200	2026-08-10
4	10912348	Efua	Asante	efua.asante004@st.ug.edu.gh	BSc. Computer Engineering	200	2026-08-10
5	10912349	Yaw	Darko	yaw.darko005@st.ug.edu.gh	BSc. Computer Engineering	200	2026-08-10
6	10912350	Abena	Osei	abena.osei006@st.ug.edu.gh	BSc. Computer Engineering	200	2026-08-10
7	10912351	Kwame	Adjei	kwame.adjei007@st.ug.edu.gh	BSc. Computer Engineering	200	2026-08-10
8	10912352	Akosua	Frimpong	akosua.frimpong008@st.ug.edu.gh	BSc. Computer Engineering	200	2026-08-10
\.


--
-- TOC entry 5072 (class 0 OID 16474)
-- Dependencies: 230
-- Data for Name: teaching_assistants; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.teaching_assistants (ta_id, student_id) FROM stdin;
1	2
2	7
\.


--
-- TOC entry 5080 (class 0 OID 16554)
-- Dependencies: 238
-- Data for Name: users; Type: TABLE DATA; Schema: academic; Owner: postgres
--

COPY academic.users (user_id, full_name, email, password_hash, created_at) FROM stdin;
1	Jude Addo	judegyampoh@gmail.com	$2b$10$zDBdjnnLRfasG4CXpDj.w.6MI6PsprnKTXe7fhnvG/k6K2G2J8uDm	2026-08-10 23:50:46.250894
\.


--
-- TOC entry 5095 (class 0 OID 0)
-- Dependencies: 223
-- Name: enrollments_enrollment_id_seq; Type: SEQUENCE SET; Schema: academic; Owner: postgres
--

SELECT pg_catalog.setval('academic.enrollments_enrollment_id_seq', 32, true);


--
-- TOC entry 5096 (class 0 OID 0)
-- Dependencies: 235
-- Name: fee_payments_payment_id_seq; Type: SEQUENCE SET; Schema: academic; Owner: postgres
--

SELECT pg_catalog.setval('academic.fee_payments_payment_id_seq', 5, true);


--
-- TOC entry 5097 (class 0 OID 0)
-- Dependencies: 233
-- Name: fee_structure_fee_id_seq; Type: SEQUENCE SET; Schema: academic; Owner: postgres
--

SELECT pg_catalog.setval('academic.fee_structure_fee_id_seq', 1, true);


--
-- TOC entry 5098 (class 0 OID 0)
-- Dependencies: 227
-- Name: lecturer_courses_id_seq; Type: SEQUENCE SET; Schema: academic; Owner: postgres
--

SELECT pg_catalog.setval('academic.lecturer_courses_id_seq', 4, true);


--
-- TOC entry 5099 (class 0 OID 0)
-- Dependencies: 231
-- Name: lecturer_tas_id_seq; Type: SEQUENCE SET; Schema: academic; Owner: postgres
--

SELECT pg_catalog.setval('academic.lecturer_tas_id_seq', 2, true);


--
-- TOC entry 5100 (class 0 OID 0)
-- Dependencies: 225
-- Name: lecturers_lecturer_id_seq; Type: SEQUENCE SET; Schema: academic; Owner: postgres
--

SELECT pg_catalog.setval('academic.lecturers_lecturer_id_seq', 4, true);


--
-- TOC entry 5101 (class 0 OID 0)
-- Dependencies: 220
-- Name: students_student_id_seq; Type: SEQUENCE SET; Schema: academic; Owner: postgres
--

SELECT pg_catalog.setval('academic.students_student_id_seq', 8, true);


--
-- TOC entry 5102 (class 0 OID 0)
-- Dependencies: 229
-- Name: teaching_assistants_ta_id_seq; Type: SEQUENCE SET; Schema: academic; Owner: postgres
--

SELECT pg_catalog.setval('academic.teaching_assistants_ta_id_seq', 2, true);


--
-- TOC entry 5103 (class 0 OID 0)
-- Dependencies: 237
-- Name: users_user_id_seq; Type: SEQUENCE SET; Schema: academic; Owner: postgres
--

SELECT pg_catalog.setval('academic.users_user_id_seq', 1, true);


--
-- TOC entry 4875 (class 2606 OID 16413)
-- Name: courses courses_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.courses
    ADD CONSTRAINT courses_pkey PRIMARY KEY (course_code);


--
-- TOC entry 4877 (class 2606 OID 16424)
-- Name: enrollments enrollments_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.enrollments
    ADD CONSTRAINT enrollments_pkey PRIMARY KEY (enrollment_id);


--
-- TOC entry 4879 (class 2606 OID 16426)
-- Name: enrollments enrollments_student_id_course_code_semester_key; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.enrollments
    ADD CONSTRAINT enrollments_student_id_course_code_semester_key UNIQUE (student_id, course_code, semester);


--
-- TOC entry 4901 (class 2606 OID 16544)
-- Name: fee_payments fee_payments_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.fee_payments
    ADD CONSTRAINT fee_payments_pkey PRIMARY KEY (payment_id);


--
-- TOC entry 4897 (class 2606 OID 16529)
-- Name: fee_structure fee_structure_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.fee_structure
    ADD CONSTRAINT fee_structure_pkey PRIMARY KEY (fee_id);


--
-- TOC entry 4899 (class 2606 OID 16531)
-- Name: fee_structure fee_structure_program_level_semester_key; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.fee_structure
    ADD CONSTRAINT fee_structure_program_level_semester_key UNIQUE (program, level, semester);


--
-- TOC entry 4885 (class 2606 OID 16462)
-- Name: lecturer_courses lecturer_courses_lecturer_id_course_code_semester_key; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_courses
    ADD CONSTRAINT lecturer_courses_lecturer_id_course_code_semester_key UNIQUE (lecturer_id, course_code, semester);


--
-- TOC entry 4887 (class 2606 OID 16460)
-- Name: lecturer_courses lecturer_courses_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_courses
    ADD CONSTRAINT lecturer_courses_pkey PRIMARY KEY (id);


--
-- TOC entry 4893 (class 2606 OID 16502)
-- Name: lecturer_tas lecturer_tas_lecturer_id_ta_id_course_code_semester_key; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_tas
    ADD CONSTRAINT lecturer_tas_lecturer_id_ta_id_course_code_semester_key UNIQUE (lecturer_id, ta_id, course_code, semester);


--
-- TOC entry 4895 (class 2606 OID 16500)
-- Name: lecturer_tas lecturer_tas_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_tas
    ADD CONSTRAINT lecturer_tas_pkey PRIMARY KEY (id);


--
-- TOC entry 4881 (class 2606 OID 16449)
-- Name: lecturers lecturers_email_key; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturers
    ADD CONSTRAINT lecturers_email_key UNIQUE (email);


--
-- TOC entry 4883 (class 2606 OID 16447)
-- Name: lecturers lecturers_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturers
    ADD CONSTRAINT lecturers_pkey PRIMARY KEY (lecturer_id);


--
-- TOC entry 4869 (class 2606 OID 16405)
-- Name: students students_email_key; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.students
    ADD CONSTRAINT students_email_key UNIQUE (email);


--
-- TOC entry 4871 (class 2606 OID 16403)
-- Name: students students_index_number_key; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.students
    ADD CONSTRAINT students_index_number_key UNIQUE (index_number);


--
-- TOC entry 4873 (class 2606 OID 16401)
-- Name: students students_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.students
    ADD CONSTRAINT students_pkey PRIMARY KEY (student_id);


--
-- TOC entry 4889 (class 2606 OID 16481)
-- Name: teaching_assistants teaching_assistants_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.teaching_assistants
    ADD CONSTRAINT teaching_assistants_pkey PRIMARY KEY (ta_id);


--
-- TOC entry 4891 (class 2606 OID 16483)
-- Name: teaching_assistants teaching_assistants_student_id_key; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.teaching_assistants
    ADD CONSTRAINT teaching_assistants_student_id_key UNIQUE (student_id);


--
-- TOC entry 4903 (class 2606 OID 16569)
-- Name: users users_email_key; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.users
    ADD CONSTRAINT users_email_key UNIQUE (email);


--
-- TOC entry 4905 (class 2606 OID 16567)
-- Name: users users_pkey; Type: CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (user_id);


--
-- TOC entry 4906 (class 2606 OID 16432)
-- Name: enrollments enrollments_course_code_fkey; Type: FK CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.enrollments
    ADD CONSTRAINT enrollments_course_code_fkey FOREIGN KEY (course_code) REFERENCES academic.courses(course_code);


--
-- TOC entry 4907 (class 2606 OID 16427)
-- Name: enrollments enrollments_student_id_fkey; Type: FK CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.enrollments
    ADD CONSTRAINT enrollments_student_id_fkey FOREIGN KEY (student_id) REFERENCES academic.students(student_id);


--
-- TOC entry 4914 (class 2606 OID 16545)
-- Name: fee_payments fee_payments_student_id_fkey; Type: FK CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.fee_payments
    ADD CONSTRAINT fee_payments_student_id_fkey FOREIGN KEY (student_id) REFERENCES academic.students(student_id);


--
-- TOC entry 4908 (class 2606 OID 16468)
-- Name: lecturer_courses lecturer_courses_course_code_fkey; Type: FK CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_courses
    ADD CONSTRAINT lecturer_courses_course_code_fkey FOREIGN KEY (course_code) REFERENCES academic.courses(course_code);


--
-- TOC entry 4909 (class 2606 OID 16463)
-- Name: lecturer_courses lecturer_courses_lecturer_id_fkey; Type: FK CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_courses
    ADD CONSTRAINT lecturer_courses_lecturer_id_fkey FOREIGN KEY (lecturer_id) REFERENCES academic.lecturers(lecturer_id);


--
-- TOC entry 4911 (class 2606 OID 16513)
-- Name: lecturer_tas lecturer_tas_course_code_fkey; Type: FK CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_tas
    ADD CONSTRAINT lecturer_tas_course_code_fkey FOREIGN KEY (course_code) REFERENCES academic.courses(course_code);


--
-- TOC entry 4912 (class 2606 OID 16503)
-- Name: lecturer_tas lecturer_tas_lecturer_id_fkey; Type: FK CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_tas
    ADD CONSTRAINT lecturer_tas_lecturer_id_fkey FOREIGN KEY (lecturer_id) REFERENCES academic.lecturers(lecturer_id);


--
-- TOC entry 4913 (class 2606 OID 16508)
-- Name: lecturer_tas lecturer_tas_ta_id_fkey; Type: FK CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.lecturer_tas
    ADD CONSTRAINT lecturer_tas_ta_id_fkey FOREIGN KEY (ta_id) REFERENCES academic.teaching_assistants(ta_id);


--
-- TOC entry 4910 (class 2606 OID 16484)
-- Name: teaching_assistants teaching_assistants_student_id_fkey; Type: FK CONSTRAINT; Schema: academic; Owner: postgres
--

ALTER TABLE ONLY academic.teaching_assistants
    ADD CONSTRAINT teaching_assistants_student_id_fkey FOREIGN KEY (student_id) REFERENCES academic.students(student_id);


-- Completed on 2026-08-14 00:04:43

--
-- PostgreSQL database dump complete
--

\unrestrict D2RKNSPgWP9cM68cIYh0lD24kLhCAsSBhtfYaV76AYlVn71uoj8p4ElOiqS62uC

