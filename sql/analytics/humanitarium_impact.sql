-- COnflitos com maior número de mortes estimadas
SELECT
    dc.conflict_id,
    dc.conflict_name,
    p.country AS pais_principal,
    SUM(f.deaths_best) AS mortes_estimadas,
    SUM(f.deaths_civilians) AS mortes_civis,
    f.candidate_deaths_best AS mortes_candidatas
FROM fato_conflito f
JOIN dim_conflito dc
    ON dc.conflito_sk = f.conflito_sk
JOIN dim_pais p
    ON p.pais_sk = f.pais_principal_sk
GROUP BY
    dc.conflict_id,
    dc.conflict_name,
    p.country,
    f.deaths_best,
    f.deaths_civilians,
    f.candidate_deaths_best
ORDER BY mortes_estimadas DESC
LIMIT 20;

-- Percentual de mortes civis no total de mortes por conflito
SELECT
    dc.conflict_id,
    dc.conflict_name,
    f.deaths_best AS mortes_totais,
    f.deaths_civilians AS mortes_civis,
    f.civilian_share_pct AS percentual_mortes_civis,
    f.candidate_deaths_best AS mortes_candidatas
FROM fato_conflito f
JOIN dim_conflito dc
    ON dc.conflito_sk = f.conflito_sk
ORDER BY percentual_mortes_civis DESC NULLS LAST
LIMIT 20;

-- Conflitos com maior duração
SELECT
    dc.conflict_id,
    dc.conflict_name,
    dc.first_year,
    dc.last_year,
    (dc.last_year - dc.first_year + 1) AS intervalo_anos,
    f.years_with_events AS anos_com_eventos,
    f.events AS eventos_estaveis,
    f.candidate_events AS eventos_candidatos
FROM fato_conflito f
JOIN dim_conflito dc
    ON dc.conflito_sk = f.conflito_sk
ORDER BY intervalo_anos DESC, anos_com_eventos DESC
LIMIT 20;

-- Comparação entre registros candidatos e registros estáveis
SELECT
    dc.conflict_id,
    dc.conflict_name,
    f.events AS eventos_estaveis,
    f.candidate_events AS eventos_candidatos,
    f.deaths_best AS mortes_estaveis,
    f.candidate_deaths_best AS mortes_candidatas,
    (f.events + COALESCE(f.candidate_events, 0)) AS total_eventos,
    (f.deaths_best + COALESCE(f.candidate_deaths_best, 0)) AS total_mortes_estimadas
FROM fato_conflito f
JOIN dim_conflito dc
    ON dc.conflito_sk = f.conflito_sk
ORDER BY total_mortes_estimadas DESC;