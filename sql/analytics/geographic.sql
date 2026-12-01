-- Mortes estimadas por região
SELECT
    p.region,
    SUM(f.deaths_best) FILTER (
        WHERE f.is_candidate = FALSE
    ) AS mortes_estaveis,
    SUM(f.deaths_best) FILTER (
        WHERE f.is_candidate = TRUE
    ) AS mortes_candidatas,
    SUM(f.deaths_best) AS total_mortes_estimadas
FROM fato_pais_ano f
JOIN dim_pais p
    ON p.pais_sk = f.pais_sk
GROUP BY p.region
ORDER BY total_mortes_estimadas DESC;

-- Países com maiores taxas de mortalidade por 100 mil habitantes
SELECT
    p.country,
    a.ano,
    tv.type_of_violence,
    f.deaths_best_per_100k,
    f.is_candidate
FROM fato_pais_ano f
JOIN dim_pais p
    ON p.pais_sk = f.pais_sk
JOIN dim_ano a
    ON a.ano_sk = f.ano_sk
JOIN dim_tipo_violencia tv
    ON tv.tipo_violencia_sk = f.tipo_violencia_sk
WHERE f.deaths_best_per_100k IS NOT NULL
ORDER BY f.deaths_best_per_100k DESC
LIMIT 20;

-- Mortes estimadas por país ao longo dos anos
SELECT
    p.country,
    a.ano,
    SUM(f.deaths_best) FILTER (
        WHERE f.is_candidate = FALSE
    ) AS mortes_estaveis,
    SUM(f.deaths_best) FILTER (
        WHERE f.is_candidate = TRUE
    ) AS mortes_candidatas,
    SUM(f.deaths_best) AS total_mortes_estimadas
FROM fato_pais_ano f
JOIN dim_pais p
    ON p.pais_sk = f.pais_sk
JOIN dim_ano a
    ON a.ano_sk = f.ano_sk
GROUP BY p.country, a.ano
ORDER BY p.country, a.ano;