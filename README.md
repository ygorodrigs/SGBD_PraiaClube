# SGBD Praia Clube

Banco de dados PostgreSQL para registro das partidas, jogadoras, adversários,
competições e estatísticas de desempenho do Praia Clube.

## Estrutura do projeto

| Arquivo | Finalidade |
| --- | --- |
| `01_schema.sql` | Cria o schema, tabelas, sequências, relacionamentos, constraints, funções, gatilhos, permissões e ativação de RLS |
| `02_triggers.sql` | Recria os gatilhos de preenchimento automático e atualização de timestamps, além de apresentar uma consulta de pontuação |
| `03_seed.sql` | Insere dados iniciais de adversários, competições, jogadoras, partidas e participações |

## Modelo de dados

O banco utiliza o schema `public` e contém cinco tabelas principais:

- `jogadoras`: cadastro das atletas, incluindo posição, altura, nacionalidade e número da camisa.
- `adversarios`: times adversários, nível, estado, cidade e ginásio.
- `competicoes`: competições disputadas.
- `partidas`: data, placar, mando, adversário, competição, local e MVP.
- `participacoes`: estatísticas individuais de uma jogadora em uma partida.

Relacionamentos principais:

- Uma partida pertence a um adversário e a uma competição.
- Uma partida pode ter uma jogadora como MVP.
- Uma participação pertence a uma partida e a uma jogadora.
- A combinação `id_partida` + `id_jogadora` é única.
- A exclusão de uma partida ou jogadora remove suas participações.

## Regras e automatizações

O arquivo `01_schema.sql` cria duas funções e seus gatilhos:

- `auto_preencher_partida`: antes de inserir ou atualizar uma partida, preenche `cidade` e `ginásio` quando estiverem vazios.
  - Para partidas em casa, usa `Uberlândia` e `Arena Dentil`.
  - Para partidas fora de casa, busca os dados do adversário.
- `atualiza_timestamp`: antes de atualizar uma partida ou participação, atualiza o campo `atualizado_em`.

Também são aplicadas regras de integridade:

- A posição da jogadora deve ser `levantadora`, `ponteira`, `oposta`, `líbero` ou `central`.
- O mando deve ser `casa`, `fora` ou `neutro`.
- O placar permite partida sem sets ou vitória por 3 sets, com o adversário marcando entre 0 e 2 sets.
- `pontos` é uma coluna gerada pela soma de ataques, bloqueios e aces.

## Como executar

### Pré-requisitos

- PostgreSQL
- Permissão para criar o schema `public`, tabelas, funções, gatilhos e sequências
- Acesso ao banco com o usuário `postgres` ou com privilégios equivalentes

O schema foi exportado de PostgreSQL 17. Os scripts podem funcionar em versões
anteriores, mas a compatibilidade não foi testada.

### Instalação

Execute os arquivos na ordem indicada:

```bash
psql -U postgres -d nome_do_banco -f 01_schema.sql
psql -U postgres -d nome_do_banco -f 02_triggers.sql
psql -U postgres -d nome_do_banco -f 03_seed.sql
```

O `02_triggers.sql` remove e recria os gatilhos, portanto pode ser executado
novamente sem duplicá-los. O `03_seed.sql` contém dados de exemplo e utiliza IDs
fixos; execute-o em um banco vazio ou ajuste os IDs antes de reutilizar os dados.

## Dados iniciais

O arquivo `03_seed.sql` inclui dados de exemplo para:

- 11 adversários;
- 3 competições;
- 15 jogadoras;
- 12 partidas;
- registros de participação e estatísticas das partidas.

Também restaura as sequências para continuar os IDs após os registros inseridos.

## Segurança e acesso

O schema ativa Row Level Security nas cinco tabelas. O papel `anon` não recebe
acesso ao schema, às tabelas, às sequências ou às funções.

O papel `authenticated` recebe acesso às tabelas e sequências somente quando
`auth.uid()` identifica uma sessão com login. Cada tabela possui uma política
RLS para permitir operações de leitura e escrita nesse caso. O papel
`service_role` mantém acesso administrativo.

Qualquer usuário que consiga autenticar no Supabase terá acesso aos dados.
Se o acesso deve ser limitado a pessoas específicas, adicione uma tabela de
autorização ou uma regra baseada em `auth.uid()` antes de publicar o projeto.

## Consulta disponível

O `02_triggers.sql` contém, comentada, uma consulta que lista as maiores
pontuadoras do time. Ela soma ataques, bloqueios e aces registrados nas
participações e ordena as jogadoras pelo total de pontos.
