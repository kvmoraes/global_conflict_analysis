from sqlalchemy import text

from etl.load_facts import create_facts, populate_facts
from etl.database import engine

# Criação das tabelas fato
create_facts()

# Preenchimento dos dados
populate_facts()

with engine.connect() as conn:
    # for table in [
    #     "fato_evento_conflito"
    # ]:
    #     result = conn.execute(text(f"SELECT COUNT(*) FROM {table}"))

    #     print(f"{table}: {result.scalar()} registros")


    result = conn.execute(text("""
        SELECT COUNT(*)
        FROM fato_evento_conflito
    """))

    print(
        "fato_evento_conflito:",
        result.scalar(),
        "registros"
    )

    result = conn.execute(text("""
        SELECT COUNT(*)
        FROM fato_evento_conflito
        WHERE conflito_sk = 0
    """))

    print(
        "Eventos sem correspondência de conflito:",
        result.scalar()
    )
