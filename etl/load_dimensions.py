from pathlib import Path
from sqlalchemy import text

from etl.database import engine

ROOT = Path(__file__).resolve().parent.parent
DIMENSIONS_SQL_PATH = ROOT / "sql" / "dimensions"

def execute_sql_file(filename: str, conn):
    sql_path = DIMENSIONS_SQL_PATH / filename
    sql = sql_path.read_text()

    for statement in sql.split(";"):
        if statement.strip():
            conn.execute(text(statement))

def create_dimensions():
    with engine.begin() as conn:
        execute_sql_file("create_dimensions.sql", conn)

def populate_dimensions():
    with engine.begin() as conn:
        conn.execute(text("""
            TRUNCATE TABLE
                dim_data,
                dim_ano,
                dim_pais,
                dim_tipo_violencia,
                dim_local_evento,
                dim_conflito
            RESTART IDENTITY CASCADE
        """))

        execute_sql_file("populate_dimensions.sql", conn)