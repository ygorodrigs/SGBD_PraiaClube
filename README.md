# SGBD Praia Clube

Banco de dados PostgreSQL (Supabase) para registrar partidas e estatísticas do
time de vôlei do Praia Clube. Projeto de estudo, sem vínculo oficial com o clube,
feito por um estudante de Sistemas para Internet do IFTM, com apoio de IA.

## Modelo de dados

```mermaid
erDiagram
    adversarios ||--o{ partidas : enfrenta
    competicoes ||--o{ partidas : pertence
    jogadoras |o--o{ partidas : "é MVP"
    partidas ||--o{ participacoes : tem
    jogadoras ||--o{ participacoes : joga
    participacoes ||--o{ escalacoes : "começa o set"
    participacoes ||--o{ substituicoes : "sai ou entra"
```

## Recursos
- Validação de placar, posição, mando e número da camisa
- Coluna `pontos` calculada (ataques + bloqueios + aces)
- Gatilho que preenche cidade e ginásio conforme o mando
- Estatísticas de ataque (total, erros e bloqueados)
- Escalação por set e substituições com o placar do momento
- Row Level Security: visitantes anônimos não acessam os dados

## Como executar

Em um projeto Supabase vazio, execute no SQL Editor, nesta ordem:

1. `01_schema.sql`
2. `02_funcoes_gatilhos.sql`
3. `03_seguranca_supabase.sql`
4. `04_seed.sql`
5. `06_escalacoes.sql`
6. `07_dados_1turno_superliga.sql`
7. `08_dados_supercopa.sql`

Em PostgreSQL puro (versão 14 ou superior), pule o passo 3 e remova o trecho de segurança
(do primeiro `ENABLE ROW LEVEL SECURITY` até o fim) de `06_escalacoes.sql`.

**Atenção:** todo usuário autenticado pode ler, alterar e apagar os dados.
Desative o cadastro aberto de usuários no Supabase.

## Resultados (12 partidas, até 21/12/2026)

Consultas em `05_consultas.sql`.

| Jogadora | Pontos | Média por participação |
| --- | --- | --- |
| Sabrina | 210 | 17,5 |
| Andrea Mitrovic | 131 | 10,9 |
| Adenízia | 126 | 10,5 |

| Mando | Vitórias | Derrotas |
| --- | --- | --- |
| Casa | 4 | 1 |
| Fora | 3 | 3 |
| Neutro | 0 | 1 |

## Sobre os dados
As substituições das partidas 8 e 10 estão pendentes, por falta de súmula.
Estatísticas consultadas no site da [CBV](https://cbv.com.br). Os percentuais
de passe são registrados como publicados. Há participações sem estatísticas,
que contam como jogo no cálculo das médias.
