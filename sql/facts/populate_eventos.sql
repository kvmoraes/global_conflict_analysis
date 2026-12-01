INSERT INTO fato_evento_conflito (
    event_id,
    data_inicio_sk,
    data_fim_sk,
    ano_sk,
    pais_sk,
    local_evento_sk,
    conflito_sk,
    tipo_violencia_sk,
    conflict_id_origem,
    date_precision,
    event_clarity,
    active_year,
    is_candidate,
    code_status,
    dyad_id,
    dyad_name,
    side_a_id,
    side_a,
    side_b_id,
    side_b,
    deaths_best,
    deaths_low,
    deaths_high,
    deaths_side_a,
    deaths_side_b,
    deaths_civilians,
    deaths_unknown,
    number_of_sources
)
SELECT
    e.event_id,
    di.data_sk,
    df.data_sk,
    a.ano_sk,
    p.pais_sk,
    l.local_evento_sk,
    COALESCE(c.conflito_sk, 0),
    tv.tipo_violencia_sk,
    e.conflict_id,
    e.date_precision,
    e.event_clarity,
    (e.active_year = 1),
    e.is_candidate,
    e.code_status,
    e.dyad_id,
    e.dyad_name,
    e.side_a_id,
    e.side_a,
    e.side_b_id,
    e.side_b,
    e.deaths_best,
    e.deaths_low,
    e.deaths_high,
    e.deaths_side_a,
    e.deaths_side_b,
    e.deaths_civilians,
    e.deaths_unknown,
    e.number_of_sources

FROM stg_conflict_events e

JOIN dim_data di
    ON di.data = e.date_start::date

JOIN dim_data df
    ON df.data = e.date_end::date

JOIN dim_ano a
    ON a.ano = e.year

JOIN dim_pais p
    ON p.iso3 = e.iso3

JOIN dim_local_evento l
    ON l.admin1 IS NOT DISTINCT FROM e.admin1
    AND l.admin2 IS NOT DISTINCT FROM e.admin2
    AND l.location_name IS NOT DISTINCT FROM e.location_name
    AND l.latitude IS NOT DISTINCT FROM e.latitude
    AND l.longitude IS NOT DISTINCT FROM e.longitude
    AND l.location_precision IS NOT DISTINCT FROM e.location_precision

JOIN dim_tipo_violencia tv
    ON tv.type_of_violence = e.type_of_violence

LEFT JOIN dim_conflito c
    ON c.conflict_id = e.conflict_id;