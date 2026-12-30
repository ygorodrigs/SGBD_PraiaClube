-- Insights do desempenho do Praia Clube.
-- Os pontos individuais são ataques + bloqueios + aces.

-- 1) Melhor jogadora pelo total de pontos.
SELECT
    j.nome AS jogadora,
    SUM(p.pontos) AS pontos,
    COUNT(*) AS partidas,
    ROUND(SUM(p.pontos)::numeric / COUNT(*), 2) AS pontos_por_partida
FROM public.participacoes AS p
JOIN public.jogadoras AS j ON j.id = p.id_jogadora
GROUP BY j.id, j.nome
ORDER BY pontos DESC, jogadora
LIMIT 1;

-- Resultado esperado com os dados de 03_seed.sql:
-- Sabrina | 210 pontos | 12 partidas | 17.50 pontos por partida

-- 2) Melhor jogo por soma dos pontos das jogadoras.
WITH pontuacao_por_partida AS (
    SELECT
        id_partida,
        SUM(pontos) AS pontos_time,
        SUM(defesas) AS defesas_time,
        SUM(erros) AS erros_time
    FROM public.participacoes
    GROUP BY id_partida
)
SELECT
    pa.id AS partida,
    pa.data_partida,
    a.time AS adversario,
    pa.sets_time AS sets_praia,
    pa.sets_adversario AS sets_adversario,
    pp.pontos_time,
    pp.defesas_time,
    pp.erros_time
FROM pontuacao_por_partida AS pp
JOIN public.partidas AS pa ON pa.id = pp.id_partida
JOIN public.adversarios AS a ON a.id = pa.id_adversario
ORDER BY pp.pontos_time DESC, pa.data_partida
LIMIT 1;

-- Resultado esperado com os dados de 03_seed.sql:
-- Partida 8 | 24/11/2026 | Fluminense | 3 x 2 | 82 pontos | 77 defesas | 18 erros

-- 3) Pior jogo por soma dos pontos das jogadoras.
WITH pontuacao_por_partida AS (
    SELECT
        id_partida,
        SUM(pontos) AS pontos_time,
        SUM(defesas) AS defesas_time,
        SUM(erros) AS erros_time
    FROM public.participacoes
    GROUP BY id_partida
)
SELECT
    pa.id AS partida,
    pa.data_partida,
    a.time AS adversario,
    pa.sets_time AS sets_praia,
    pa.sets_adversario AS sets_adversario,
    pp.pontos_time,
    pp.defesas_time,
    pp.erros_time
FROM pontuacao_por_partida AS pp
JOIN public.partidas AS pa ON pa.id = pp.id_partida
JOIN public.adversarios AS a ON a.id = pa.id_adversario
ORDER BY pp.pontos_time ASC, pa.data_partida
LIMIT 1;

-- Resultado esperado com os dados de 03_seed.sql:
-- Partida 10 | 04/12/2026 | Sesi Vôlei Bauru | 0 x 3 | 42 pontos | 55 defesas | 19 erros

-- 4) Outro insight: jogadoras com mais MVPs oficiais.
SELECT
    j.nome AS jogadora,
    COUNT(*) AS mvps
FROM public.partidas AS pa
JOIN public.jogadoras AS j ON j.id = pa.id_mvp
GROUP BY j.id, j.nome
ORDER BY mvps DESC, jogadora;

-- Resultado esperado com os dados de 03_seed.sql:
-- Macris | 2 MVPs
-- Lanna  | 2 MVPs
-- Andrea Mitrovic | 1 MVP
-- Adenizia | 1 MVP
-- Fabiola | 1 MVP
