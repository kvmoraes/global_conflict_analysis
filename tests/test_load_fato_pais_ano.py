from sqlalchemy import text

from etl.load_facts import populate_pais_ano
from etl.database import engine

populate_pais_ano()

with engine.connect() as conn:
    result = conn.execute(text("""
        SELECT COUNT(*)
        FROM fato_pais_ano
    """))

    print("fato_pais_ano:", result.scalar(), "registros")

    result = conn.execute(text("""
        SELECT COUNT(*)
        FROM fato_pais_ano
        WHERE population IS NULL
    """))

    print("Registros sem população:", result.scalar())

    result = conn.execute(text("""
        SELECT COUNT(*)
        FROM fato_pais_ano
        WHERE deaths_best_per_100k IS NULL
    """))

    print("Registros sem taxa de mortalidade:", result.scalar())
