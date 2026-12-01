from sqlalchemy import text

from etl.load_facts import populate_conflitos
from etl.database import engine

populate_conflitos()

with engine.connect() as conn:
    result = conn.execute(text("""
        SELECT COUNT(*)
        FROM fato_conflito
    """))

    print("fato_conflito:", result.scalar(), "registros")

    result = conn.execute(text("""
        SELECT
            COUNT(*) AS total_conflitos,
            SUM(candidate_events) AS total_eventos_candidatos,
            SUM(candidate_deaths_best) AS total_mortes_candidatas
        FROM fato_conflito
    """))

    print("Resumo dos conflitos:")
    for row in result:
        print(row)
