from sqlalchemy import text

from etl.load_facts import populate_eventos
from etl.database import engine

populate_eventos()

with engine.connect() as conn:
    result = conn.execute(text("""
        SELECT COUNT(*)
        FROM fato_evento_conflito
    """))

    print("fato_evento_conflito:", result.scalar(), "registros")

    result = conn.execute(text("""
        SELECT COUNT(*)
        FROM fato_evento_conflito
        WHERE conflito_sk = 0
    """))

    print("Eventos sem correspondência de conflito:", result.scalar())

    result = conn.execute(text("""
        SELECT *
        FROM fato_evento_conflito
        LIMIT 5
    """))

    for row in result:
        print(row)
