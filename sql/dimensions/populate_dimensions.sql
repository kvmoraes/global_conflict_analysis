INSERT INTO dim_data (
    data,
    dia,
    mes,
    nome_mes,
    trimestre,
    ano,
    decada,
    dia_semana
)
SELECT
    data_gerada::DATE,
    EXTRACT(DAY FROM data_gerada)::SMALLINT,
    EXTRACT(MONTH FROM data_gerada)::SMALLINT,
    TO_CHAR(data_gerada, 'TMMonth'),
    EXTRACT(QUARTER FROM data_gerada)::SMALLINT,
    EXTRACT(YEAR FROM data_gerada)::INTEGER,
    (EXTRACT(YEAR FROM data_gerada)::INTEGER / 10) * 10,
    TO_CHAR(data_gerada, 'TMDay')
FROM (
    SELECT GENERATE_SERIES(
        (SELECT MIN(date_start) FROM stg_conflict_events),
        (SELECT MAX(date_end) FROM stg_conflict_events),
        INTERVAL '1 day'
    ) AS data_gerada
) AS calendario;

INSERT INTO dim_ano (
    ano,
    decada
)
SELECT DISTINCT
    ano,
    (ano / 10) * 10 AS decada
FROM (
    SELECT year AS ano
    FROM stg_conflict_events

    UNION

    SELECT year AS ano
    FROM stg_conflict_country_year

    UNION

    SELECT first_year AS ano
    FROM stg_conflicts

    UNION

    SELECT last_year AS ano
    FROM stg_conflicts

    UNION

    SELECT peak_year AS ano
    FROM stg_conflicts
) AS anos
WHERE ano IS NOT NULL
ORDER BY ano;

INSERT INTO dim_pais (
    iso3,
    country,
    country_gw_code,
    region
)
SELECT
    iso3,
    MAX(country) AS country,
    MAX(country_gw_code) AS country_gw_code,
    MAX(region) AS region
FROM (
    SELECT iso3, country, country_gw_code, region
    FROM stg_conflict_events

    UNION ALL

    SELECT iso3, country, NULL AS country_gw_code, region
    FROM stg_conflict_country_year

    UNION ALL

    SELECT main_iso3 AS iso3, main_country AS country,
           NULL AS country_gw_code, region
    FROM stg_conflicts
) AS paises
WHERE iso3 IS NOT NULL
GROUP BY iso3
ORDER BY iso3;

INSERT INTO dim_tipo_violencia (
    type_of_violence
)
SELECT DISTINCT type_of_violence
FROM (
    SELECT type_of_violence FROM stg_conflict_events

    UNION

    SELECT type_of_violence FROM stg_conflict_country_year

    UNION

    SELECT type_of_violence FROM stg_conflicts
) AS tipos
WHERE type_of_violence IS NOT NULL
ORDER BY type_of_violence;

INSERT INTO dim_local_evento (
    admin1,
    admin2,
    location_name,
    latitude,
    longitude,
    location_precision
)
SELECT DISTINCT
    admin1,
    admin2,
    location_name,
    latitude,
    longitude,
    location_precision
FROM stg_conflict_events
ORDER BY
    admin1,
    admin2,
    location_name,
    latitude,
    longitude,
    location_precision;

-- Cria chave substituta 0 para eventos em que conflicts_id não encontra correspondência em stg_conflicts
INSERT INTO dim_conflito (
    conflito_sk, conflict_id, conflict_name, main_side_a, main_side_b,
    first_year, last_year, main_iso3, countries
)
VALUES (
    0, NULL, 'Sem correspondência no arquivo estável',
    NULL, NULL, NULL, NULL, NULL, NULL
);

-- Adiciona resto dos conflitos
INSERT INTO dim_conflito (
    conflict_id, conflict_name, main_side_a, main_side_b,
    first_year, last_year, main_iso3, countries
)
SELECT
    conflict_id, conflict_name, main_side_a, main_side_b,
    first_year, last_year, main_iso3, countries
FROM stg_conflicts
ORDER BY conflict_id;