CREATE TABLE IF NOT EXISTS fato_evento_conflito (
    evento_sk BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    event_id BIGINT NOT NULL UNIQUE,

    -- Chaves estrangeiras
    data_inicio_sk INTEGER NOT NULL,
    data_fim_sk INTEGER NOT NULL,
    ano_sk INTEGER NOT NULL,
    pais_sk INTEGER NOT NULL,
    local_evento_sk INTEGER NOT NULL,
    conflito_sk INTEGER NOT NULL,
    tipo_violencia_sk INTEGER NOT NULL,

    -- id original do conflito
    conflict_id_origem BIGINT,

    -- Atributos do evento
    date_precision SMALLINT,
    event_clarity SMALLINT,
    active_year BOOLEAN,
    is_candidate BOOLEAN NOT NULL,
    code_status TEXT,

    -- Participantes
    dyad_id BIGINT,
    dyad_name TEXT,
    side_a_id BIGINT,
    side_a TEXT,
    side_b_id BIGINT,
    side_b TEXT,

    -- Medidas de mortes
    deaths_best INTEGER,
    deaths_low INTEGER,
    deaths_high INTEGER,
    deaths_side_a INTEGER,
    deaths_side_b INTEGER,
    deaths_civilians INTEGER,
    deaths_unknown INTEGER,
    number_of_sources INTEGER,

    -- Relacionamentos
    CONSTRAINT fk_evento_data_inicio
        FOREIGN KEY (data_inicio_sk) REFERENCES dim_data(data_sk),

    CONSTRAINT fk_evento_data_fim
        FOREIGN KEY (data_fim_sk) REFERENCES dim_data(data_sk),

    CONSTRAINT fk_evento_ano
        FOREIGN KEY (ano_sk) REFERENCES dim_ano(ano_sk),

    CONSTRAINT fk_evento_pais
        FOREIGN KEY (pais_sk) REFERENCES dim_pais(pais_sk),

    CONSTRAINT fk_evento_local
        FOREIGN KEY (local_evento_sk)
        REFERENCES dim_local_evento(local_evento_sk),

    CONSTRAINT fk_evento_conflito
        FOREIGN KEY (conflito_sk) REFERENCES dim_conflito(conflito_sk),

    CONSTRAINT fk_evento_tipo_violencia
        FOREIGN KEY (tipo_violencia_sk)
        REFERENCES dim_tipo_violencia(tipo_violencia_sk)
);


CREATE TABLE IF NOT EXISTS fato_pais_ano (
    pais_ano_sk BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    -- Chaves estrangeiras
    pais_sk INTEGER NOT NULL,
    ano_sk INTEGER NOT NULL,
    tipo_violencia_sk INTEGER NOT NULL,

    -- id do registro
    is_candidate BOOLEAN NOT NULL,

    -- Medidas
    events INTEGER,
    deaths_best INTEGER,
    deaths_low INTEGER,
    deaths_high INTEGER,
    deaths_civilians INTEGER,
    population BIGINT,
    deaths_best_per_100k NUMERIC(12, 4),

    -- Relacionamentos
    CONSTRAINT fk_pais_ano_pais
        FOREIGN KEY (pais_sk) REFERENCES dim_pais(pais_sk),

    CONSTRAINT fk_pais_ano_ano
        FOREIGN KEY (ano_sk) REFERENCES dim_ano(ano_sk),

    CONSTRAINT fk_pais_ano_tipo_violencia
        FOREIGN KEY (tipo_violencia_sk)
        REFERENCES dim_tipo_violencia(tipo_violencia_sk),

    -- Impede duplicidade na granularidade da fato
    CONSTRAINT uq_pais_ano_granularidade
        UNIQUE (pais_sk, ano_sk, tipo_violencia_sk, is_candidate)
);


CREATE TABLE IF NOT EXISTS fato_conflito (
    -- A chave do conflito também identifica a linha na fato
    conflito_sk INTEGER PRIMARY KEY,

    -- Chaves estrangeiras
    tipo_violencia_sk INTEGER NOT NULL,
    pais_principal_sk INTEGER NOT NULL,
    ano_pico_sk INTEGER NOT NULL,

    -- Indicadores e medidas
    dyads INTEGER,
    years_with_events INTEGER,
    events INTEGER,
    deaths_best INTEGER,
    deaths_low INTEGER,
    deaths_high INTEGER,
    deaths_civilians INTEGER,
    civilian_share_pct NUMERIC(8, 4),
    peak_year_deaths_best INTEGER,

    -- Indicadores separados dos eventos candidatos
    candidate_events INTEGER,
    candidate_deaths_best INTEGER,

    -- Relacionamentos
    CONSTRAINT fk_fato_conflito_dim
        FOREIGN KEY (conflito_sk)
        REFERENCES dim_conflito(conflito_sk),

    CONSTRAINT fk_fato_conflito_tipo
        FOREIGN KEY (tipo_violencia_sk)
        REFERENCES dim_tipo_violencia(tipo_violencia_sk),

    CONSTRAINT fk_fato_conflito_pais
        FOREIGN KEY (pais_principal_sk)
        REFERENCES dim_pais(pais_sk),

    CONSTRAINT fk_fato_conflito_ano_pico
        FOREIGN KEY (ano_pico_sk)
        REFERENCES dim_ano(ano_sk)
);
