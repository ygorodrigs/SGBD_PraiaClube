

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

CREATE SCHEMA IF NOT EXISTS "public";

ALTER SCHEMA "public" OWNER TO "pg_database_owner";

COMMENT ON SCHEMA "public" IS 'standard public schema';

CREATE OR REPLACE FUNCTION "public"."atualiza_timestamp"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
BEGIN
    NEW.atualizado_em = NOW();
    RETURN NEW;
END;
$$;

ALTER FUNCTION "public"."atualiza_timestamp"() OWNER TO "postgres";

CREATE OR REPLACE FUNCTION "public"."auto_preencher_partida"() RETURNS "trigger"
    LANGUAGE "plpgsql"
    AS $$
DECLARE
    adv_cidade VARCHAR;
    adv_ginasio VARCHAR;
BEGIN
    IF NEW.mando = 'casa' THEN
        IF NEW.cidade IS NULL OR NEW.cidade = '' THEN
            NEW.cidade := 'Uberlândia';
        END IF;
        IF NEW.ginasio IS NULL OR NEW.ginasio = '' THEN
            NEW.ginasio := 'Arena Dentil';
        END IF;
    ELSIF NEW.mando = 'fora' THEN
        SELECT cidade, ginasio INTO adv_cidade, adv_ginasio
        FROM public.adversarios
        WHERE id = NEW.id_adversario;

        IF NEW.cidade IS NULL OR NEW.cidade = '' THEN
            NEW.cidade := adv_cidade;
        END IF;

        IF NEW.ginasio IS NULL OR NEW.ginasio = '' THEN
            NEW.ginasio := adv_ginasio;
        END IF;
    END IF;

    RETURN NEW;
END;
$$;

ALTER FUNCTION "public"."auto_preencher_partida"() OWNER TO "postgres";

SET default_tablespace = '';

SET default_table_access_method = "heap";

CREATE TABLE IF NOT EXISTS "public"."adversarios" (
    "id" integer NOT NULL,
    "time" character varying(50) NOT NULL,
    "nivel" character varying(20) NOT NULL,
    "estado" character varying(2),
    "ginasio" character varying(100),
    "cidade" character varying(50),
    CONSTRAINT "adversarios_nivel_check" CHECK (("nivel")::"text" = ANY (ARRAY['desafiante'::character varying, 'competitiva'::character varying, 'favorita'::character varying]::"text"[]))
);

ALTER TABLE "public"."adversarios" OWNER TO "postgres";

CREATE SEQUENCE IF NOT EXISTS "public"."adversarios_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "public"."adversarios_id_seq" OWNER TO "postgres";

ALTER SEQUENCE "public"."adversarios_id_seq" OWNED BY "public"."adversarios"."id";

CREATE TABLE IF NOT EXISTS "public"."competicoes" (
    "id" integer NOT NULL,
    "nome" character varying(50) NOT NULL
);

ALTER TABLE "public"."competicoes" OWNER TO "postgres";

CREATE SEQUENCE IF NOT EXISTS "public"."competicoes_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "public"."competicoes_id_seq" OWNER TO "postgres";

ALTER SEQUENCE "public"."competicoes_id_seq" OWNED BY "public"."competicoes"."id";

CREATE TABLE IF NOT EXISTS "public"."jogadoras" (
    "id" integer NOT NULL,
    "nome" character varying(40) NOT NULL,
    "data_nasc" "date" NOT NULL,
    "nacionalidade" character varying(20) NOT NULL,
    "numero_camisa" integer NOT NULL,
    "posicao" character varying(20) NOT NULL,
    "altura" double precision NOT NULL,
    CONSTRAINT "check_posicao" CHECK ((("posicao")::"text" = ANY ((ARRAY['levantadora'::character varying, 'ponteira'::character varying, 'oposta'::character varying, 'líbero'::character varying, 'central'::character varying])::"text"[]))),
    CONSTRAINT "jogadoras_altura_check" CHECK (("altura" > 0) AND ("altura" < 3)),
    CONSTRAINT "jogadoras_numero_camisa_check" CHECK (("numero_camisa" >= 1) AND ("numero_camisa" <= 99))
);

ALTER TABLE "public"."jogadoras" OWNER TO "postgres";

CREATE SEQUENCE IF NOT EXISTS "public"."jogadoras_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "public"."jogadoras_id_seq" OWNER TO "postgres";

ALTER SEQUENCE "public"."jogadoras_id_seq" OWNED BY "public"."jogadoras"."id";

CREATE TABLE IF NOT EXISTS "public"."participacoes" (
    "id" integer NOT NULL,
    "id_partida" integer NOT NULL,
    "id_jogadora" integer NOT NULL,
    "ataques" integer DEFAULT 0,
    "bloqueios" integer DEFAULT 0,
    "aces" integer DEFAULT 0,
    "passes_total" integer DEFAULT 0,
    "passes_positivos" numeric(5,2) DEFAULT 0.00,
    "passes_perfeitos" numeric(5,2) DEFAULT 0.00,
    "defesas" integer DEFAULT 0,
    "erros" integer DEFAULT 0,
    "atualizado_em" timestamp with time zone DEFAULT "now"(),
    "pontos" integer GENERATED ALWAYS AS (((COALESCE("ataques", 0) + COALESCE("bloqueios", 0)) + COALESCE("aces", 0))) STORED,
    CONSTRAINT "participacoes_ataques_check" CHECK (("ataques" IS NULL) OR ("ataques" >= 0)),
    CONSTRAINT "participacoes_bloqueios_check" CHECK (("bloqueios" IS NULL) OR ("bloqueios" >= 0)),
    CONSTRAINT "participacoes_aces_check" CHECK (("aces" IS NULL) OR ("aces" >= 0)),
    CONSTRAINT "participacoes_passes_total_check" CHECK (("passes_total" IS NULL) OR ("passes_total" >= 0)),
    CONSTRAINT "participacoes_passes_positivos_check" CHECK (("passes_positivos" IS NULL) OR (("passes_positivos" >= 0) AND ("passes_positivos" <= 100))),
    CONSTRAINT "participacoes_passes_perfeitos_check" CHECK (("passes_perfeitos" IS NULL) OR (("passes_perfeitos" >= 0) AND ("passes_perfeitos" <= 100))),
    CONSTRAINT "participacoes_passes_perfeitos_positivos_check" CHECK (("passes_perfeitos" IS NULL) OR ("passes_positivos" IS NULL) OR ("passes_perfeitos" <= "passes_positivos")),
    CONSTRAINT "participacoes_defesas_check" CHECK (("defesas" IS NULL) OR ("defesas" >= 0)),
    CONSTRAINT "participacoes_erros_check" CHECK (("erros" IS NULL) OR ("erros" >= 0))
);

ALTER TABLE "public"."participacoes" OWNER TO "postgres";

CREATE SEQUENCE IF NOT EXISTS "public"."participacoes_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "public"."participacoes_id_seq" OWNER TO "postgres";

ALTER SEQUENCE "public"."participacoes_id_seq" OWNED BY "public"."participacoes"."id";

CREATE TABLE IF NOT EXISTS "public"."partidas" (
    "id" integer NOT NULL,
    "data_partida" "date" NOT NULL,
    "sets_time" integer DEFAULT 0 NOT NULL,
    "sets_adversario" integer DEFAULT 0 NOT NULL,
    "id_adversario" integer NOT NULL,
    "id_competicao" integer NOT NULL,
    "mando" character varying(10) NOT NULL,
    "id_mvp" integer,
    "cidade" character varying(50),
    "ginasio" character varying(100),
    "mvp_externo" character varying(100),
    "atualizado_em" timestamp with time zone DEFAULT "now"(),
    CONSTRAINT "partidas_mando_check" CHECK ((("mando")::"text" = ANY ((ARRAY['casa'::character varying, 'fora'::character varying, 'neutro'::character varying])::"text"[]))),
    CONSTRAINT "valida_placar_volei" CHECK (((("sets_time" = 0) AND ("sets_adversario" = 0)) OR (("sets_time" = 3) AND ("sets_adversario" = ANY (ARRAY[0, 1, 2]))) OR (("sets_adversario" = 3) AND ("sets_time" = ANY (ARRAY[0, 1, 2]))))),
    CONSTRAINT "partidas_mvp_check" CHECK ((("id_mvp" IS NULL) <> ("mvp_externo" IS NULL)))
);

ALTER TABLE "public"."partidas" OWNER TO "postgres";

CREATE SEQUENCE IF NOT EXISTS "public"."partidas_id_seq"
    AS integer
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;

ALTER SEQUENCE "public"."partidas_id_seq" OWNER TO "postgres";

ALTER SEQUENCE "public"."partidas_id_seq" OWNED BY "public"."partidas"."id";

ALTER TABLE ONLY "public"."adversarios" ALTER COLUMN "id" SET DEFAULT "nextval"('"public"."adversarios_id_seq"'::"regclass");

ALTER TABLE ONLY "public"."competicoes" ALTER COLUMN "id" SET DEFAULT "nextval"('"public"."competicoes_id_seq"'::"regclass");

ALTER TABLE ONLY "public"."jogadoras" ALTER COLUMN "id" SET DEFAULT "nextval"('"public"."jogadoras_id_seq"'::"regclass");

ALTER TABLE ONLY "public"."participacoes" ALTER COLUMN "id" SET DEFAULT "nextval"('"public"."participacoes_id_seq"'::"regclass");

ALTER TABLE ONLY "public"."partidas" ALTER COLUMN "id" SET DEFAULT "nextval"('"public"."partidas_id_seq"'::"regclass");

ALTER TABLE ONLY "public"."adversarios"
    ADD CONSTRAINT "adversarios_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."competicoes"
    ADD CONSTRAINT "competicoes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."jogadoras"
    ADD CONSTRAINT "jogadoras_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."participacoes"
    ADD CONSTRAINT "participacoes_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."partidas"
    ADD CONSTRAINT "partidas_pkey" PRIMARY KEY ("id");

ALTER TABLE ONLY "public"."participacoes"
    ADD CONSTRAINT "unique_jogadora_partida" UNIQUE ("id_partida", "id_jogadora");

CREATE OR REPLACE TRIGGER "trg_auto_preencher_partida" BEFORE INSERT OR UPDATE ON "public"."partidas" FOR EACH ROW EXECUTE FUNCTION "public"."auto_preencher_partida"();

CREATE OR REPLACE TRIGGER "trg_timestamp_participacoes" BEFORE UPDATE ON "public"."participacoes" FOR EACH ROW EXECUTE FUNCTION "public"."atualiza_timestamp"();

CREATE OR REPLACE TRIGGER "trg_timestamp_partidas" BEFORE UPDATE ON "public"."partidas" FOR EACH ROW EXECUTE FUNCTION "public"."atualiza_timestamp"();

ALTER TABLE ONLY "public"."participacoes"
    ADD CONSTRAINT "participacoes_id_jogadora_fkey" FOREIGN KEY ("id_jogadora") REFERENCES "public"."jogadoras"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."participacoes"
    ADD CONSTRAINT "participacoes_id_partida_fkey" FOREIGN KEY ("id_partida") REFERENCES "public"."partidas"("id") ON DELETE CASCADE;

ALTER TABLE ONLY "public"."partidas"
    ADD CONSTRAINT "partidas_id_adversario_fkey" FOREIGN KEY ("id_adversario") REFERENCES "public"."adversarios"("id");

ALTER TABLE ONLY "public"."partidas"
    ADD CONSTRAINT "partidas_id_competicao_fkey" FOREIGN KEY ("id_competicao") REFERENCES "public"."competicoes"("id");

ALTER TABLE ONLY "public"."partidas"
    ADD CONSTRAINT "partidas_id_mvp_fkey" FOREIGN KEY ("id_mvp") REFERENCES "public"."jogadoras"("id");

ALTER TABLE "public"."adversarios" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."competicoes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."jogadoras" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."participacoes" ENABLE ROW LEVEL SECURITY;

ALTER TABLE "public"."partidas" ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "adversarios_authenticated_all" ON "public"."adversarios";
CREATE POLICY "adversarios_authenticated_all" ON "public"."adversarios"
    FOR ALL TO "authenticated"
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

DROP POLICY IF EXISTS "competicoes_authenticated_all" ON "public"."competicoes";
CREATE POLICY "competicoes_authenticated_all" ON "public"."competicoes"
    FOR ALL TO "authenticated"
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

DROP POLICY IF EXISTS "jogadoras_authenticated_all" ON "public"."jogadoras";
CREATE POLICY "jogadoras_authenticated_all" ON "public"."jogadoras"
    FOR ALL TO "authenticated"
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

DROP POLICY IF EXISTS "participacoes_authenticated_all" ON "public"."participacoes";
CREATE POLICY "participacoes_authenticated_all" ON "public"."participacoes"
    FOR ALL TO "authenticated"
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

DROP POLICY IF EXISTS "partidas_authenticated_all" ON "public"."partidas";
CREATE POLICY "partidas_authenticated_all" ON "public"."partidas"
    FOR ALL TO "authenticated"
    USING ((SELECT auth.uid()) IS NOT NULL)
    WITH CHECK ((SELECT auth.uid()) IS NOT NULL);

GRANT USAGE ON SCHEMA "public" TO "postgres";
GRANT USAGE ON SCHEMA "public" TO "authenticated";
GRANT USAGE ON SCHEMA "public" TO "service_role";

REVOKE ALL PRIVILEGES ON SCHEMA "public" FROM "anon";
REVOKE ALL PRIVILEGES ON ALL TABLES IN SCHEMA "public" FROM "anon";
REVOKE ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA "public" FROM "anon";
REVOKE ALL PRIVILEGES ON ALL FUNCTIONS IN SCHEMA "public" FROM "anon";

GRANT ALL ON TABLE
    "public"."adversarios",
    "public"."competicoes",
    "public"."jogadoras",
    "public"."participacoes",
    "public"."partidas"
TO "authenticated", "service_role";

GRANT ALL ON SEQUENCE
    "public"."adversarios_id_seq",
    "public"."competicoes_id_seq",
    "public"."jogadoras_id_seq",
    "public"."participacoes_id_seq",
    "public"."partidas_id_seq"
TO "authenticated", "service_role";

GRANT ALL ON FUNCTION
    "public"."atualiza_timestamp"(),
    "public"."auto_preencher_partida"()
TO "service_role";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON SEQUENCES TO "service_role";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON FUNCTIONS TO "service_role";

ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "postgres";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "authenticated";
ALTER DEFAULT PRIVILEGES FOR ROLE "postgres" IN SCHEMA "public" GRANT ALL ON TABLES TO "service_role";
