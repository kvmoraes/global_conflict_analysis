-- Quantidade de eventos por ano
SELECT
    a.ano,
    COUNT(*) FILTER (
        WHERE f.is_candidate = FALSE
    ) AS eventos_estaveis,
    COUNT(*) FILTER (
        WHERE f.is_candidate = TRUE
    ) AS eventos_candidatos,
    COUNT(*) AS total_eventos
FROM fato_evento_conflito f
JOIN dim_ano a
    ON a.ano_sk = f.ano_sk
GROUP BY a.ano
ORDER BY a.ano;

-- Mortes estimadas por ano
SELECT
    a.ano,
    SUM(f.deaths_best) FILTER (
        WHERE f.is_candidate = FALSE
    ) AS mortes_estaveis,
    SUM(f.deaths_best) FILTER (
        WHERE f.is_candidate = TRUE
    ) AS mortes_candidatas,
    SUM(f.deaths_best) AS total_mortes_estimadas
FROM fato_evento_conflito f
JOIN dim_ano a
    ON a.ano_sk = f.ano_sk
GROUP BY a.ano
ORDER BY a.ano;

-- Mortes de civis por ano
SELECT
    a.ano,
    SUM(f.deaths_civilians) FILTER (
        WHERE f.is_candidate = FALSE
    ) AS mortes_civis_estaveis,
    SUM(f.deaths_civilians) FILTER (
        WHERE f.is_candidate = TRUE
    ) AS mortes_civis_candidatas,
    SUM(f.deaths_civilians) AS total_mortes_civis
FROM fato_evento_conflito f
JOIN dim_ano a
    ON a.ano_sk = f.ano_sk
GROUP BY a.ano
ORDER BY a.ano;