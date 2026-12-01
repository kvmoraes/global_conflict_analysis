-- Eventos por tipo de violência
SELECT
    tv.type_of_violence,
    COUNT(*) FILTER (
        WHERE f.is_candidate = FALSE
    ) AS eventos_estaveis,
    COUNT(*) FILTER (
        WHERE f.is_candidate = TRUE
    ) AS eventos_candidatos,
    COUNT(*) AS total_eventos
FROM fato_evento_conflito f
JOIN dim_tipo_violencia tv
    ON tv.tipo_violencia_sk = f.tipo_violencia_sk
GROUP BY tv.type_of_violence
ORDER BY total_eventos DESC;

-- Mortes estimadas por tipo de violência
SELECT
    tv.type_of_violence,
    SUM(f.deaths_best) FILTER (
        WHERE f.is_candidate = FALSE
    ) AS mortes_estaveis,
    SUM(f.deaths_best) FILTER (
        WHERE f.is_candidate = TRUE
    ) AS mortes_candidatas,
    SUM(f.deaths_best) AS total_mortes_estimadas
FROM fato_evento_conflito f
JOIN dim_tipo_violencia tv
    ON tv.tipo_violencia_sk = f.tipo_violencia_sk
GROUP BY tv.type_of_violence
ORDER BY total_mortes_estimadas DESC;

-- Média de mortes estimadas por tipo de violência
SELECT
    tv.type_of_violence,
    AVG(f.deaths_best) FILTER (
        WHERE f.is_candidate = FALSE
    ) AS media_mortes_estaveis,
    AVG(f.deaths_best) FILTER (
        WHERE f.is_candidate = TRUE
    ) AS media_mortes_candidatas,
    AVG(f.deaths_best) AS media_mortes_total
FROM fato_evento_conflito f
JOIN dim_tipo_violencia tv
    ON tv.tipo_violencia_sk = f.tipo_violencia_sk
GROUP BY tv.type_of_violence
ORDER BY media_mortes_total DESC;