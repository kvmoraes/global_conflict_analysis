# Global Conflict Analytics

Construção de um Data Warehouse para análise histórica e geográfica de conflitos armados.

## Sobre o projeto

O **Global Conflict Analytics** é um projeto acadêmico que utiliza conceitos de Engenharia de Dados com o objetivo de construir um processo de integração, transformação e armazenamento de dados sobre conflitos armados e eventos de violência organizada.

A partir de dados históricos, o pipeline busca estruturar informações que permitam analisar a evolução temporal dos conflitos, sua distribuição geográfica, os tipos de violência registrados e seus impactos humanitários, especialmente em relação ao número de mortes.

A solução utiliza um processo de **ETL (Extract, Transform, Load)** e um **Data Warehouse dimensional**, permitindo consultas analíticas por diferentes perspectivas.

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

- **Python:** desenvolvimento do processo ETL.
- **Pandas:** leitura, manipulação e transformação dos dados.
- **PostgreSQL:** armazenamento dos dados em staging e no Data Warehouse.
- **SQL:** criação das estruturas relacionais e realização das consultas analíticas.
- **Git e GitHub:** versionamento do código e documentação.

## Arquitetura da solução

O projeto está organizado em etapas:

1. **Extração:** leitura dos arquivos CSV e disponibilização dos dados em DataFrames.
2. **Validação:** análise da estrutura, tipos de dados, valores nulos, duplicidades e consistência dos registros.
3. **Transformação:** tratamento e padronização dos dados para adequação ao modelo dimensional.
4. **Carga:** armazenamento dos dados tratados no PostgreSQL.
5. **Análise:** execução de consultas SQL para responder às perguntas de negócio.

## Modelagem dimensional

O Data Warehouse utiliza um **Star Schema**, composto por três tabelas fato que compartilham dimensões.

### Tabelas fato

- `FATO_EVENTO_CONFLITO`: registra os eventos individuais de violência e suas respectivas estimativas de mortes.
- `FATO_PAIS_ANO`: reúne indicadores anuais de conflitos por país e tipo de violência.
- `FATO_CONFLITO`: apresenta informações consolidadas sobre cada conflito.

### Dimensões

- `DIM_DATA`
- `DIM_ANO`
- `DIM_PAIS`
- `DIM_LOCAL_EVENTO`
- `DIM_TIPO_VIOLENCIA`
- `DIM_CONFLITO`

A modelagem completa, incluindo atributos, granularidades, relacionamentos e decisões de projeto, está documentada em [docs/modelagem_dimensional.md](docs/modelagem_dimensional.md).

# Global Conflict Analytics

**Construção de um Data Warehouse para análise histórica e geográfica de conflitos armados.**

## Sobre o projeto

O **Global Conflict Analytics** é um projeto acadêmico de Engenharia de Dados que tem como objetivo construir um processo de integração, transformação e armazenamento de dados sobre conflitos armados e eventos de violência organizada.

A partir de dados históricos, o projeto busca estruturar informações que permitam analisar a evolução temporal dos conflitos, sua distribuição geográfica, os tipos de violência registrados e seus impactos humanitários, especialmente em relação ao número de mortes.

A solução utiliza um processo de **ETL (Extract, Transform, Load)** e um **Data Warehouse dimensional**, permitindo consultas analíticas por diferentes perspectivas.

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

- **Python:** desenvolvimento do processo ETL.
- **Pandas:** leitura, manipulação e transformação dos dados.
- **PostgreSQL:** armazenamento dos dados em staging e no Data Warehouse.
- **SQL:** criação das estruturas relacionais e realização das consultas analíticas.
- **Git e GitHub:** versionamento do código e documentação.

## Arquitetura da solução

O projeto está organizado em etapas:

1. **Extração:** leitura dos arquivos CSV e disponibilização dos dados em DataFrames.
2. **Validação:** análise da estrutura, tipos de dados, valores nulos, duplicidades e consistência dos registros.
3. **Transformação:** tratamento e padronização dos dados para adequação ao modelo dimensional.
4. **Carga:** armazenamento dos dados tratados no PostgreSQL.
5. **Análise:** execução de consultas SQL para responder às perguntas de negócio.

A estratégia de carga definida é *Full Load*, na qual os dados são integralmente processados e recarregados a cada execução.

## Modelagem dimensional

O Data Warehouse utiliza uma **constelação de fatos (Fact Constellation)**, composta por três tabelas fato que compartilham dimensões.

### Tabelas fato

- `FATO_EVENTO_CONFLITO`: registra os eventos individuais de violência e suas respectivas estimativas de mortes.
- `FATO_PAIS_ANO`: reúne indicadores anuais de conflitos por país e tipo de violência.
- `FATO_CONFLITO`: apresenta informações consolidadas sobre cada conflito.

### Dimensões

- `DIM_DATA`
- `DIM_ANO`
- `DIM_PAIS`
- `DIM_LOCAL_EVENTO`
- `DIM_TIPO_VIOLENCIA`
- `DIM_CONFLITO`

A modelagem completa, incluindo atributos, granularidades, relacionamentos e decisões de projeto, está documentada em [`docs/modelagem_dimensional.md`](docs/modelagem_dimensional.md).