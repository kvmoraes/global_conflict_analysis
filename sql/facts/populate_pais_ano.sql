INSERT INTO fato_pais_ano (
    pais_sk,
    ano_sk,
    tipo_violencia_sk,
    is_candidate,
    events,
    deaths_best,
    deaths_low,
    deaths_high,
    deaths_civilians,
    population,
    deaths_best_per_100k
)
SELECT
    p.pais_sk,
    a.ano_sk,
    tv.tipo_violencia_sk,
    cy.is_candidate,
    cy.events,
    cy.deaths_best,
    cy.deaths_low,
    cy.deaths_high,
    cy.deaths_civilians,
    cy.population,
    cy.deaths_best_per_100k

FROM stg_conflict_country_year cy

JOIN dim_pais p
    ON p.iso3 = cy.iso3

JOIN dim_ano a
    ON a.ano = cy.year

JOIN dim_tipo_violencia tv
    ON tv.type_of_violence = cy.type_of_violence;