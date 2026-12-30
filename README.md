# SGBD Praia Clube

Banco de dados PostgreSQL (Supabase) para registrar partidas e estatísticas do
time de vôlei feminino Dentil Praia Clube nas competições nacionais: Supercopa,
Superliga e Copa Brasil.

É um projeto de estudo, sem vínculo oficial com o clube, feito por um estudante
de Sistemas para Internet do IFTM (Campus Uberlândia Centro), com apoio de IA
(Claude e Copilot).

## Objetivo

Analisar dados e estatísticas da equipe e praticar SQL e banco de dados.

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

| Arquivo | Conteúdo |
| --- | --- |
| `01_criacao.sql` | Criação das tabelas iniciais |
| `02_gatilhos.sql` | Funções e gatilhos |
| `03_insercoes.sql` | Inserção dos dados iniciais |
| `04_atualizacoes.sql` | Evolução do banco: estatísticas de ataque, escalações e substituições |
| `05_seguranca.sql` | Row Level Security (somente Supabase) |
| `06_consultas.sql` | Exemplos de consultas |

Em PostgreSQL puro (versão 14 ou superior), pule o `05_seguranca.sql`.

**Atenção:** todo usuário autenticado pode ler, alterar e apagar os dados.
Desative o cadastro aberto de usuários no Supabase.

## Resultados (12 partidas, até 21/12/2026)

Consultas em `06_consultas.sql`.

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
