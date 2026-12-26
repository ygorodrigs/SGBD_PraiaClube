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
