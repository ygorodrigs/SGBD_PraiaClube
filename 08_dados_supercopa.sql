-- Dados da Supercopa (partida 1)

ALTER TABLE participacoes DROP CONSTRAINT valida_soma_ataques;

INSERT INTO participacoes (id_partida, id_jogadora) VALUES (1, 18)
ON CONFLICT (id_partida, id_jogadora) DO NOTHING;

UPDATE participacoes
SET ataques_total = 0, ataques_erros = 0, ataques_bloqueados = 0
WHERE id_partida = 1;

UPDATE participacoes p
SET ataques_total = v.total, ataques_erros = v.erros, ataques_bloqueados = v.bloq
FROM (VALUES
    (19, 32, 1, 6), (21, 22, 2, 2), (22, 18, 2, 0), (25, 10, 0, 2), (23, 8, 0, 1), (26, 6, 0, 0), (27, 2, 0, 0)
) AS v(id, total, erros, bloq)
WHERE p.id_partida = 1 AND p.id_jogadora = v.id;

UPDATE participacoes p
SET passes_total = v.total, passes_positivos = v.pos, passes_perfeitos = v.perf
FROM (VALUES
    (19, 1, 0, 0), (22, 19, 63, 26), (23, 20, 55, 25), (25, 3, 33, 33), (26, 1, 100, 0)
) AS v(id, total, pos, perf)
WHERE p.id_partida = 1 AND p.id_jogadora = v.id;

INSERT INTO escalacoes (id_partida, set_num, id_jogadora, posicao_saque) VALUES
    (1,1,26,1), (1,1,17,2), (1,1,23,3), (1,1,25,4), (1,1,19,5), (1,1,22,6), (1,1,29,NULL),
    (1,2,19,1), (1,2,22,2), (1,2,26,3), (1,2,16,4), (1,2,23,5), (1,2,25,6), (1,2,29,NULL),
    (1,3,22,1), (1,3,27,2), (1,3,16,3), (1,3,23,4), (1,3,25,5), (1,3,19,6), (1,3,29,NULL);

INSERT INTO substituicoes (id_partida, set_num, id_sai, id_entra, pontos_praia, pontos_adversario) VALUES
    (1, 1, 22, 21, 12, 16), (1, 1, 17, 16, 18, 21), (1, 1, 21, 22, 19, 22),
    (1, 2, 23, 21, 1, 5), (1, 2, 26, 18, 20, 22), (1, 2, 16, 27, 20, 22), (1, 2, 18, 26, 20, 23), (1, 2, 27, 16, 20, 23),
    (1, 3, 23, 24, 12, 15), (1, 3, 24, 23, 17, 19), (1, 3, 27, 18, 18, 21), (1, 3, 18, 27, 18, 22);

ALTER TABLE participacoes ADD CONSTRAINT participacoes_soma_ataques_check
    CHECK (ataques + ataques_erros + ataques_bloqueados <= ataques_total);
