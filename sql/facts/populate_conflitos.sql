INSERT INTO fato_conflito (
    conflito_sk,
    tipo_violencia_sk,
    pais_principal_sk,
    ano_pico_sk,
    dyads,
    years_with_events,
    events,
    deaths_best,
    deaths_low,
    deaths_high,
    deaths_civilians,
    civilian_share_pct,
    peak_year_deaths_best,
    candidate_events,
    candidate_deaths_best
)
SELECT
    dc.conflito_sk,
    tv.tipo_violencia_sk,
    p.pais_sk,
    a.ano_sk,
    sc.dyads,
    sc.years_with_events,
    sc.events,
    sc.deaths_best,
    sc.deaths_low,
    sc.deaths_high,
    sc.deaths_civilians,
    sc.civilian_share_pct,
    sc.peak_year_deaths_best,
    sc.candidate_events,
    sc.candidate_deaths_best

FROM stg_conflicts sc

JOIN dim_conflito dc
    ON dc.conflict_id = sc.conflict_id

JOIN dim_tipo_violencia tv
    ON tv.type_of_violence = sc.type_of_violence

JOIN dim_pais p
    ON p.iso3 = sc.main_iso3

JOIN dim_ano a
    ON a.ano = sc.peak_year;