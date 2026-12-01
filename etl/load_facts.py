from pathlib import Path
from sqlalchemy import text

from etl.database import engine

ROOT = Path(__file__).resolve().parent.parent
FACTS_SQL_PATH = ROOT / "sql" / "facts"

def execute_sql_file(filename: str, conn):
    sql_path = FACTS_SQL_PATH / filename
    sql = sql_path.read_text()

    for statement in sql.split(";"):
        if statement.strip():
            conn.execute(text(statement))

def create_facts():
    with engine.begin() as conn:
        execute_sql_file("create_facts.sql", conn)

def populate_eventos():
    with engine.begin() as conn:
        conn.execute(text("""
            TRUNCATE TABLE fato_evento_conflito
            RESTART IDENTITY
        """))

        execute_sql_file("populate_eventos.sql", conn)

def populate_pais_ano():
    with engine.begin() as conn:
        conn.execute(text("""
            TRUNCATE TABLE fato_pais_ano
            RESTART IDENTITY
        """))

        execute_sql_file("populate_pais_ano.sql", conn)

def populate_conflitos():
    with engine.begin() as conn:
        conn.execute(text("""
            TRUNCATE TABLE fato_conflito
        """))

        execute_sql_file("populate_conflitos.sql", conn)