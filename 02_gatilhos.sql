-- Preenche cidade e ginásio conforme o mando
CREATE OR REPLACE FUNCTION public.auto_preencher_partida()
RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
    -- Se o mando ou o adversário mudou, descarta o local antigo
    IF TG_OP = 'UPDATE' THEN
        IF NEW.mando <> OLD.mando OR NEW.id_adversario <> OLD.id_adversario THEN
            IF NEW.cidade IS NOT DISTINCT FROM OLD.cidade THEN NEW.cidade := NULL; END IF;
            IF NEW.ginasio IS NOT DISTINCT FROM OLD.ginasio THEN NEW.ginasio := NULL; END IF;
        END IF;
    END IF;

    IF NEW.mando = 'casa' THEN
        NEW.cidade  := COALESCE(NULLIF(NEW.cidade, ''), 'Uberlândia');
        NEW.ginasio := COALESCE(NULLIF(NEW.ginasio, ''), 'Arena Dentil');
    ELSIF NEW.mando = 'fora' THEN
        SELECT COALESCE(NULLIF(NEW.cidade, ''), a.cidade),
               COALESCE(NULLIF(NEW.ginasio, ''), a.ginasio)
          INTO NEW.cidade, NEW.ginasio
          FROM public.adversarios a
         WHERE a.id = NEW.id_adversario;
    END IF;

    RETURN NEW;
END;
$$;

-- Atualiza a data da última alteração
CREATE OR REPLACE FUNCTION public.atualiza_timestamp()
RETURNS trigger LANGUAGE plpgsql SET search_path = '' AS $$
BEGIN
    NEW.atualizado_em := now();
    RETURN NEW;
END;
$$;

CREATE OR REPLACE TRIGGER trg_auto_preencher_partida
BEFORE INSERT OR UPDATE ON public.partidas
FOR EACH ROW EXECUTE FUNCTION public.auto_preencher_partida();

CREATE OR REPLACE TRIGGER trg_timestamp_partidas
BEFORE UPDATE ON public.partidas
FOR EACH ROW EXECUTE FUNCTION public.atualiza_timestamp();

CREATE OR REPLACE TRIGGER trg_timestamp_participacoes
BEFORE UPDATE ON public.participacoes
FOR EACH ROW EXECUTE FUNCTION public.atualiza_timestamp();
