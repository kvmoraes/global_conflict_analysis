# Requisitos e Modelagem Dimensional

## 1. Contextualização

O projeto **Global Conflict Analytics** propõe um Data Warehouse (DW) para análises históricas, geográficas, por tipo de violência e de impacto humanitário. São utilizados dados sobre eventos de violência organizada e conflitos armados, abrangendo registros históricos e eventos preliminares.

A análise dessas informações permite acompanhar a evolução temporal e geográfica da violência, comparar os tipos de violência e observar seus impactos humanitários. Para isso, é proposta a construção de um processo de **ETL (Extract, Transform, Load)** e de um **Data Warehouse dimensional**, utilizando Python com Pandas para o tratamento dos dados e PostgreSQL para armazenamento e consultas analíticas.

O conjunto de dados é composto por três arquivos com granularidades diferentes:

| Arquivo | Registros informados | Granularidade |
|---|---:|---|
| `conflict_events.csv` | 434.601 | Um registro por evento |
| `conflict_country_year.csv` | 4.169 | País × ano × tipo de violência |
| `conflicts.csv` | 1.581 | Um registro por conflito |

**Fonte:** [Global Armed Conflict Events 1989-2026](https://www.kaggle.com/datasets/dhananjayk2609/global-armed-conflict-events-1989-2026), geocoded (UCDP GED)

É importante distinguir **evento** de **conflito**. Um conflito pode reunir diversos eventos ocorridos ao longo de vários anos. Portanto, a quantidade de eventos não representa a quantidade de conflitos. O terceiro arquivo apresenta uma visão agregada por país, ano e tipo de violência, não correspondendo a uma lista de eventos individuais nem a uma lista de conflitos.

Também é importante distinguir registros estáveis de registros candidatos. Os candidatos são registros preliminares que podem ser revisados, reatribuídos ou removidos. Por isso, são mantidos nas análises, mas identificados separadamente dos registros estáveis.

## 2. Perguntas de Negócio

As perguntas a seguir orientam as consultas analíticas que serão desenvolvidas sobre o Data Warehouse. Elas foram organizadas em quatro processos de análise, com o objetivo de explorar diferentes perspectivas temporais, geográficas e humanitárias dos dados.

### A) Evolução temporal dos eventos

- **Q1** — Como evoluiu a quantidade de eventos registrados ao longo dos anos?
- **Q2** — Como evoluiu a quantidade estimada de mortes ao longo dos anos?
- **Q3** — Como evoluíram as mortes de civis ao longo dos anos?

### B) Distribuição geográfica

- **Q4** — Quais regiões concentram a maior quantidade estimada de mortes?
- **Q5** — Quais países e anos apresentaram as maiores taxas de mortes por 100 mil habitantes?
- **Q6** — Como as estimativas de mortes se distribuem entre os países?

### C) Tipos de violência

- **Q7** — Como os diferentes tipos de violência se comparam em quantidade de eventos e estimativa de mortes?
- **Q8** — Qual é a média estimada de mortes por evento para cada tipo de violência?

### D) Caracterização e impacto dos conflitos

- **Q9** — Quais conflitos apresentam os maiores totais estimados de mortes?
- **Q10** — Qual é a participação percentual das mortes de civis no total estimado de mortes de cada conflito?
- **Q11** — Quais conflitos tiveram maior duração, considerando o intervalo entre o primeiro e o último ano com eventos?
- **Q12** — Qual é a participação dos registros candidatos em relação aos registros estáveis, em quantidade de eventos e estimativa de mortes?

As consultas que utilizarem registros candidatos deverão identificá-los explicitamente. Os dados preliminares não devem ser interpretados automaticamente como equivalentes aos registros estáveis.

## 3. Modelagem Dimensional

A modelagem foi organizada em três tabelas fato, cada uma preservando a granularidade de uma das fontes. Essa separação permite analisar eventos individuais, agregações por país/ano e informações consolidadas por conflito sem misturar níveis diferentes de informação.

O modelo segue uma **constelação de fatos (Fact Constellation ou Galaxy Schema)**, formada por três estruturas dimensionais que compartilham dimensões conformadas, como país, ano e tipo de violência.

| Nome | Processo de negócio | Grão | Métricas principais |
|---|---|---|---|
| `FATO_EVENTO_CONFLITO` | Eventos de violência | Cada registro representa um evento individual, identificado por `event_id`. | Quantidade de eventos; mortes estimadas; limites inferior e superior; mortes de civis, dos lados A/B e desconhecidas; quantidade de fontes (não deve ser somada sem avaliar seu significado). |
| `FATO_PAIS_ANO` | Indicadores por país e ano | Cada registro representa um país, um ano e um tipo de violência, preservando a distinção de candidato quando ela resultar em linhas separadas. | Quantidade de eventos; estimativas de mortes; população; mortes por 100 mil habitantes. |
| `FATO_CONFLITO` | Caracterização e impacto dos conflitos | Cada registro representa um conflito estável, identificado por `conflict_id`. | Quantidade de eventos e estimativas de mortes estáveis; totais candidatos em medidas separadas; duração em anos, participação de mortes civis e ano de pico. |

### 3.1 `FATO_EVENTO_CONFLITO`

**Fonte:** `conflict_events.csv`  
**Grão:** uma linha por evento.

Principais chaves e referências:

- `evento_sk`: chave substituta da tabela fato.
- `event_id`: identificador original do evento.
- `data_inicio_sk` e `data_fim_sk`: referências à dimensão de data.
- `ano_sk`: referência à dimensão de ano.
- `pais_sk`: referência à dimensão de país.
- `local_evento_sk`: referência à dimensão de localização do evento.
- `conflito_sk`: referência à dimensão de conflito.
- `tipo_violencia_sk`: referência à dimensão de tipo de violência.
- `conflict_id_origem`: identificador original do conflito, preservado para rastreabilidade.

Atributos do evento que serão mantidos na fato:

- `date_precision`, `event_clarity`, `active_year`, `is_candidate` e `code_status`;
- `dyad_id` e `dyad_name`;
- `side_a_id`, `side_a`, `side_b_id` e `side_b`.

Medidas:

- `deaths_best`, `deaths_low` e `deaths_high`;
- `deaths_side_a` e `deaths_side_b`;
- `deaths_civilians` e `deaths_unknown`;
- `number_of_sources`.

A quantidade de fontes pode apresentar valores nulos na origem, que são preservados na tabela fato.

### 3.2 `FATO_PAIS_ANO`

**Fonte:** `conflict_country_year.csv`  
**Grão:** país × ano × tipo de violência, preservando a distinção de candidato quando aplicável.

Principais chaves e referências:

- `pais_ano_sk`: chave substituta da tabela fato.
- `pais_sk`: referência à dimensão de país.
- `ano_sk`: referência à dimensão de ano.
- `tipo_violencia_sk`: referência à dimensão de tipo de violência.

Medidas e atributos:

- `events`;
- `deaths_best`, `deaths_low` e `deaths_high`;
- `deaths_civilians`;
- `population`;
- `deaths_best_per_100k`;
- `is_candidate`.

### 3.3 `FATO_CONFLITO`

**Fonte:** `conflicts.csv`  
**Grão:** uma linha por conflito estável.

Principais chaves e referências:

- `conflito_sk`: chave primária da fato e referência à dimensão de conflito.
- `tipo_violencia_sk`: referência à dimensão de tipo de violência.
- `pais_principal_sk`: referência à dimensão de país.
- `ano_pico_sk`: referência à dimensão de ano.

Medidas e atributos:

- `dyads` e `years_with_events`;
- `events`;
- `deaths_best`, `deaths_low`, `deaths_high` e `deaths_civilians`;
- `civilian_share_pct`;
- `peak_year_deaths_best`;
- `candidate_events` e `candidate_deaths_best`.

## 4. Dimensões

As dimensões armazenam os atributos descritivos que permitem filtrar e agrupar os dados das tabelas fato.

| Dimensão | Atributos principais | Hierarquia/organização | Tabelas fato |
|---|---|---|---|
| `DIM_DATA` | data, dia, mês, nome do mês, trimestre, ano, década, dia da semana | Dia > Mês > Trimestre > Ano | `FATO_EVENTO_CONFLITO` |
| `DIM_ANO` | ano, década | Ano > Década | Todas as três fatos |
| `DIM_PAIS` | ISO3, nome do país, código Gleditsch-Ward, região | País > Região | Todas as três fatos |
| `DIM_LOCAL_EVENTO` | divisão administrativa 1 e 2, localidade, latitude, longitude, precisão da localização | País/Região > Divisões administrativas > Localidade, conforme disponibilidade | `FATO_EVENTO_CONFLITO` |
| `DIM_TIPO_VIOLENCIA` | tipo de violência | Tipo de violência | Todas as três fatos |
| `DIM_CONFLITO` | identificador, nome, atores principais, primeiro e último ano, país principal e países associados | Conflito | `FATO_EVENTO_CONFLITO` e `FATO_CONFLITO` |

### 4.1 Observações sobre as dimensões

- **`DIM_DATA` e `DIM_ANO`:** a decisão de separar a dimensão padrão "DIM_TEMPO" em duas distintas teve como objetivo preservar a granularidade das diferentes fontes (`conflicts_event.csv` lida com análise por data completa, enquanto `conflict_country_year` possui apenas o campo ano).
    
    - `DIM_DATA` representa uma data completa e é utilizada para as datas de início e fim dos eventos.
    
    - `DIM_ANO` representa o ano como unidade de análise, inclusive nas fontes que não possuem granularidade diária.

- **`DIM_PAIS`:** utiliza o código ISO3 como identificador natural dos países, com restrição de unicidade.

- **`DIM_LOCAL_EVENTO`:** armazena combinações distintas dos atributos geográficos dos eventos. A precisão da localização é mantida para indicar o nível de exatidão disponível na fonte.

- **`DIM_CONFLITO`:** eventos cujo `conflict_id` não esteja presente no arquivo estável `conflicts.csv` receberão uma chave especial (`conflito_sk = 0`). Esse membro representa ausência de correspondência na fonte utilizada, não necessariamente ausência de conflito.

## 5. Diagrama

A proposta utiliza dimensões compartilhadas por diferentes tabelas fato. Essa organização foi escolhida porque o projeto possui três processos analíticos com granularidades diferentes: eventos individuais, indicadores por país/ano e informações consolidadas por conflito.

As dimensões compartilhadas permitem analisar os fatos por atributos comuns, como país, ano e tipo de violência.

### 5.1 Relacionamentos

```text
                         DIM_DATA
                            |
                            |
                     FATO_EVENTO_CONFLITO
                      /    |    |     \
                     /     |    |      \
              DIM_PAIS  DIM_ANO |  DIM_LOCAL_EVENTO
                     \          | 
                      \   DIM_TIPO_VIOLENCIA
                       \        |
                        DIM_CONFLITO
                            |
                            |
                      FATO_CONFLITO
                       /    |    \
                      /     |     \
               DIM_PAIS  DIM_ANO  DIM_TIPO_VIOLENCIA


               DIM_PAIS
                  |
                  |
             FATO_PAIS_ANO
              /    |    \
             /     |     \
        DIM_ANO  DIM_TIPO_VIOLENCIA
```

## 6. Rastreabilidade

A tabela apresenta a relação entre as perguntas de negócio e os componentes do modelo dimensional necessários para respondê-las. Essa rastreabilidade permite verificar se as perguntas definidas estão contempladas pela modelagem.

| Processo | Pergunta | Tabela fato | Dimensões principais |
|---|---|---|---|
| Evolução temporal | Q1 — Quantidade de eventos por ano | `FATO_EVENTO_CONFLITO` | `DIM_ANO` |
| Evolução temporal | Q2 — Estimativa de mortes por ano | `FATO_EVENTO_CONFLITO` | `DIM_ANO` |
| Evolução temporal | Q3 — Mortes de civis por ano | `FATO_EVENTO_CONFLITO` | `DIM_ANO` |
| Distribuição geográfica | Q4 — Mortes estimadas por região | `FATO_EVENTO_CONFLITO` | `DIM_PAIS` |
| Distribuição geográfica | Q5 — Taxas de mortes por 100 mil habitantes | `FATO_PAIS_ANO` | `DIM_PAIS`, `DIM_ANO`, `DIM_TIPO_VIOLENCIA` |
| Distribuição geográfica | Q6 — Mortes por país | `FATO_EVENTO_CONFLITO` | `DIM_PAIS` |
| Tipos de violência | Q7 — Comparação por tipo de violência | `FATO_EVENTO_CONFLITO` | `DIM_TIPO_VIOLENCIA` |
| Tipos de violência | Q8 — Média de mortes por evento e tipo | `FATO_EVENTO_CONFLITO` | `DIM_TIPO_VIOLENCIA` |
| Conflitos | Q9 — Conflitos com maior mortalidade | `FATO_CONFLITO` | `DIM_CONFLITO` |
| Conflitos | Q10 — Participação de mortes civis | `FATO_CONFLITO` | `DIM_CONFLITO` |
| Conflitos | Q11 — Duração dos conflitos | `FATO_CONFLITO` | `DIM_CONFLITO` |
| Conflitos | Q12 — Participação de registros candidatos | `FATO_EVENTO_CONFLITO` e/ou `FATO_CONFLITO` | `DIM_ANO`, `DIM_CONFLITO`, conforme a análise |