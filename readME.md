# Global Conflict Analytics

Construção de um Data Warehouse para análise histórica e geográfica de conflitos armados.

**Modalidade:** Projeto acadêmico desenvolvido individualmente.

## Sobre o projeto

O **Global Conflict Analytics** é um projeto acadêmico que utiliza conceitos de Engenharia de Dados com o objetivo de construir um processo de integração, transformação e armazenamento de dados sobre conflitos armados e eventos de violência organizada.

A partir de dados históricos, o pipeline busca estruturar informações que permitam analisar a evolução temporal dos conflitos, sua distribuição geográfica, os tipos de violência registrados e seus impactos humanitários, especialmente em relação ao número de mortes.

A solução utiliza um processo de **ETL (Extract, Transform, Load)** e um **Data Warehouse dimensional**, permitindo consultas analíticas por diferentes perspectivas.

## Escolha das Áreas

Em atendimento à proposta da atividade, que solicita a escolha de duas entre cinco áreas (Data Warehouse/Mart, ETL, Bancos de Dados NoSQL e Apache Spark), foi optado por desenvolver a solução com foco em **ETL e Data Warehouse**.

A escolha dessas duas áreas está relacionada à natureza do problema e aos objetivos do projeto. O conjunto de dados utilizado reúne informações sobre eventos de violência e conflitos armados, provenientes de diferentes arquivos e com granularidades distintas. Para que essas informações possam ser analisadas de forma consistente, é necessário realizar etapas de extração, validação, transformação e carga, além de organizá-las em uma estrutura adequada para consultas analíticas.

O **ETL** foi escolhido por permitir a integração e o tratamento dos dados de origem, incluindo a verificação de sua qualidade, a padronização de atributos e a preparação das informações para armazenamento.

Já o **Data Warehouse** foi escolhido para estruturar os dados de maneira dimensional, preservando as diferentes granularidades das fontes e facilitando análises históricas, geográficas e relacionadas aos impactos dos conflitos.

A combinação dessas áreas permite construir uma solução completa, desde a preparação dos dados brutos até sua organização em um repositório analítico.

## Objetivos

- Integrar diferentes conjuntos de dados relacionados a conflitos armados.
- Realizar o tratamento e a validação dos dados.
- Construir um Data Warehouse utilizando modelagem dimensional.
- Permitir análises históricas, geográficas e humanitárias por meio de consultas SQL.
- Preservar a distinção entre eventos consolidados e eventos candidatos, que ainda podem passar por revisão.

## Fontes de dados

O projeto utiliza três conjuntos de dados em formato CSV:

| Arquivo | Descrição | Granularidade |
|---|---|---|
| `conflict_events.csv` | Registros individuais de eventos de violência. | Um registro por evento |
| `conflict_country_year.csv` | Indicadores de conflitos agrupados por país, ano e tipo de violência. | País × ano × tipo de violência |
| `conflicts.csv` | Informações consolidadas sobre os conflitos. | Um registro por conflito |

Os dados incluem informações temporais, geográficas, participantes dos conflitos, estimativas de mortes e indicadores relacionados à confiabilidade dos registros.

Os eventos candidatos são preservados e identificados separadamente dos eventos consolidados.

## Tecnologias utilizadas

- **Python:** desenvolvimento e orquestração do processo ETL.
- **Pandas:** leitura, manipulação e transformação dos dados.
- **PostgreSQL:** armazenamento dos dados em staging e no Data Warehouse.
- **SQL:** criação das estruturas relacionais, carga das dimensões e fatos e realização das consultas analíticas.
- **SQLAlchemy e Psycopg:** conexão e comunicação entre Python e PostgreSQL.
- **Docker:** execução do ambiente PostgreSQL em contêiner.
- **Git e GitHub:** versionamento do código e documentação.

## Arquitetura da solução

O projeto está organizado em etapas:

1. **Extração:** leitura dos arquivos CSV e disponibilização dos dados em DataFrames.
2. **Validação:** análise da estrutura, tipos de dados, valores nulos, duplicidades e consistência dos registros.
3. **Transformação:** tratamento e padronização dos dados para adequação ao modelo dimensional.
4. **Carga:** armazenamento dos dados tratados no PostgreSQL.
5. **Análise:** execução de consultas SQL para responder às perguntas de negócio.

## Modelagem dimensional

O Data Warehouse utiliza uma **Constelação de Fatos (Fact Constellation ou Galaxy Schema)**, composta por três tabelas fato que compartilham dimensões.

### Tabelas fato

| Tabela | Granularidade | Descrição |
|---|---|---|
| `fato_evento_conflito` | Um registro por evento | Registra eventos individuais de violência, suas características geográficas e temporais e respectivas estimativas de mortes. |
| `fato_pais_ano` | País × ano × tipo de violência × situação do registro | Reúne indicadores anuais de conflitos, incluindo quantidade de eventos, estimativas de mortes, população e taxa de mortalidade. |
| `fato_conflito` | Um registro por conflito estável | Apresenta informações consolidadas sobre cada conflito, incluindo duração, eventos, mortes e indicadores de registros candidatos. |

### Dimensões

- `DIM_DATA`
- `DIM_ANO`
- `DIM_PAIS`
- `DIM_LOCAL_EVENTO`
- `DIM_TIPO_VIOLENCIA`
- `DIM_CONFLITO`

As dimensões são compartilhadas entre as tabelas fato conforme suas necessidades analíticas.

A modelagem completa, incluindo atributos, granularidades, relacionamentos e decisões de projeto, está documentada em [docs/modelagem_dimensional.md](docs/modelagem_dimensional.md).

## Processo ETL

O código está organizado em módulos, separando as responsabilidades de cada etapa:

| Módulo | Responsabilidade |
|---|---|
| `extract.py` | Extração dos arquivos CSV |
| `validate.py` | Validação da estrutura e consistência dos dados |
| `transform.py` | Transformação dos dados extraídos |
| `database.py` | Configuração da conexão com PostgreSQL |
| `load_staging.py` | Criação e carga das tabelas de staging |
| `load_dimensions.py` | Criação e população das dimensões |
| `load_facts.py` | Criação e população das tabelas fato |
| `main.py` | Orquestração das etapas do pipeline |

## Consultas analíticas

Foram desenvolvidas consultas SQL para responder a questões relacionadas a quatro perspectivas:

**1. Análises temporais (`temporal.sql`)**
- Evolução da quantidade de eventos por ano.
- Evolução das mortes estimadas por ano.
- Evolução das mortes de civis por ano.

**2. Análises geográficas (`geographic.sql`)**
- Distribuição das mortes estimadas por região.
- Países com maiores taxas de mortalidade por 100 mil habitantes.
- Evolução das mortes estimadas por país ao longo dos anos.

**3. Análises por tipo de violência (`violence_types.sql`)**
- Quantidade de eventos por tipo de violência.
- Mortes estimadas por tipo de violência.
- Média de mortes estimadas por evento em cada tipo.

**4. Análises de impacto humanitário (`humanitarian_impact.sql`)**
- Conflitos com maiores estimativas de mortes.
- Participação das mortes de civis no total de mortes por conflito.
- Duração dos conflitos e quantidade de anos com eventos registrados.
- Comparação entre eventos e mortes estáveis e candidatos por conflito.

As consultas preservam a distinção entre registros estáveis e candidatos e respeitam a granularidade de cada tabela fato.

## Resultados do processamento

O Data Warehouse foi estruturado e populado com os seguintes volumes:

| Tabela | Registros |
|---|---:|
| `stg_conflict_events` | 434.601 |
| `stg_conflict_country_year` | 4.169 |
| `stg_conflicts` | 1.581 |
| `dim_data` | 13.791 |
| `dim_ano` | 38 |
| `dim_pais` | 130 |
| `dim_tipo_violencia` | 3 |
| `dim_local_evento` | 78.240 |
| `dim_conflito` | 1.582 |
| `fato_evento_conflito` | 434.601 |
| `fato_pais_ano` | 4.169 |
| `fato_conflito` | 1.581 |

A dimensão de conflitos contém um registro especial para eventos sem correspondência no arquivo de conflitos estáveis. Dessa forma, os 4.534 eventos candidatos sem correspondência também são preservados na tabela `fato_evento_conflito`.

## Tratamento e limitações dos dados

Durante a validação, foram identificados valores nulos em atributos como localização administrativa, quantidade de fontes e população. Esses valores foram preservados quando representavam ausência de informação.

Também foram identificadas inconsistências pontuais nas estimativas de mortes (`deaths_low`, `deaths_best` e `deaths_high`). Como não foi identificada uma causa definida, os registros foram mantidos sem correção, evitando alterações arbitrárias nos dados de origem.

Os eventos candidatos são registros preliminares e podem sofrer alterações em futuras revisões da fonte. Além disso, eventos sem correspondência em `conflicts.csv` não possuem informações consolidadas de conflito na dimensão correspondente.

## Estrutura do projeto

```text
global-conflict-analytics/
├── etl/
│   ├── extract.py
│   ├── validate.py
│   ├── transform.py
│   ├── database.py
│   ├── load_staging.py
│   ├── load_dimensions.py
│   └── load_facts.py
├── sql/
│   ├── staging/
│   ├── dimensions/
│   ├── facts/
│   └── analytics/
├── tests/
├── main.py
├── docker-compose.yml
├── requirements.txt
├── .env.example
└── README.md
```

## Como executar o projeto

### Pré-requisitos

- Python instalado
- Docker e Docker Compose
- PostgreSQL executado pelo Docker Compose

### 1. Clonar o repositório

```bash
git clone <https://github.com/kvmoraes/global_conflict_analysis.git>
```

### 2. Instalar as dependências

```bash
pip install -r requirements.txt
```

### 3. Configurar as variáveis de ambiente

Crie um arquivo `.env` a partir do `.env.example` e configure as credenciais de acesso ao PostgreSQL.

### 4. Iniciar o banco de dados

```bash
docker compose up -d
```

### 5. Executar o pipeline

```bash
python main.py
```

O `main.py` orquestra as etapas de extração, validação, transformação e carga do Data Warehouse.