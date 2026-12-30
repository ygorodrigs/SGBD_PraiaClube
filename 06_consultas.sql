-- 1. Maiores pontuadoras
SELECT j.nome, j.posicao, SUM(p.pontos) AS pontos, COUNT(*) AS jogos,
       ROUND(AVG(p.pontos), 1) AS media
FROM jogadoras j
JOIN participacoes p ON p.id_jogadora = j.id
GROUP BY j.id
ORDER BY pontos DESC
LIMIT 5;

-- 2. Campanha por mando de quadra
SELECT mando,
       COUNT(*) FILTER (WHERE sets_time = 3)       AS vitorias,
       COUNT(*) FILTER (WHERE sets_adversario = 3) AS derrotas
FROM partidas
GROUP BY mando
ORDER BY mando;

-- 3. Maiores bloqueadoras
SELECT j.nome, SUM(p.bloqueios) AS bloqueios
FROM jogadoras j
JOIN participacoes p ON p.id_jogadora = j.id
GROUP BY j.id
ORDER BY bloqueios DESC
LIMIT 5;

-- 4. Passe positivo, ponderado pelo total de passes
SELECT j.nome, SUM(p.passes_total) AS passes,
       ROUND(SUM(p.passes_positivos * p.passes_total) / SUM(p.passes_total), 1) AS positivo_pct
FROM jogadoras j
JOIN participacoes p ON p.id_jogadora = j.id
GROUP BY j.id
HAVING SUM(p.passes_total) >= 50
ORDER BY positivo_pct DESC;

-- 5. Melhor jogo por soma dos pontos das jogadoras.
WITH pontuacao_por_partida AS (
    SELECT
        id_partida,
        SUM(pontos) AS pontos_time,
        SUM(defesas) AS defesas_time,
        SUM(erros) AS erros_time
    FROM participacoes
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
JOIN partidas AS pa ON pa.id = pp.id_partida
JOIN adversarios AS a ON a.id = pa.id_adversario
ORDER BY pp.pontos_time DESC, pa.data_partida
LIMIT 1;

-- 6. Pior jogo por soma dos pontos das jogadoras.
WITH pontuacao_por_partida AS (
    SELECT
        id_partida,
        SUM(pontos) AS pontos_time,
        SUM(defesas) AS defesas_time,
        SUM(erros) AS erros_time
    FROM participacoes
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
JOIN partidas AS pa ON pa.id = pp.id_partida
JOIN adversarios AS a ON a.id = pa.id_adversario
ORDER BY pp.pontos_time ASC, pa.data_partida
LIMIT 1;

-- 7. Jogadoras com mais MVPs oficiais.
SELECT
    j.nome AS jogadora,
    COUNT(*) AS mvps
FROM partidas AS pa
JOIN jogadoras AS j ON j.id = pa.id_mvp
GROUP BY j.id, j.nome
ORDER BY mvps DESC, jogadora;

-- 8. Jogadoras que mais saíram do banco (entradas por substituição)
SELECT j.nome, COUNT(*) AS entradas, COUNT(DISTINCT s.id_partida) AS partidas
FROM substituicoes s
JOIN jogadoras j ON j.id = s.id_entra
GROUP BY j.id
ORDER BY entradas DESC, j.nome
LIMIT 5;
