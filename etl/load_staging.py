from pathlib import Path
from sqlalchemy import text

from etl.database import engine

ROOT = Path(__file__).resolve().parent.parent
STAGING_SQL_PATH = ROOT / "sql" / "staging" / "create_tables.sql"


def create_staging_tables():
    sql = STAGING_SQL_PATH.read_text()

    with engine.begin() as conn:
        for statement in sql.split(";"):
            if statement.strip():
                conn.execute(text(statement))

def load_staging(datasets: dict):
    tables = {
        "events": "stg_conflict_events",
        "country_year": "stg_conflict_country_year",
        "conflicts": "stg_conflicts"
    }

    with engine.begin() as conn:
        for table in tables.values():
            conn.execute(text(f"TRUNCATE TABLE {table}"))

        for dataset_name, table_name in tables.items():
            datasets[dataset_name].to_sql(
                name=table_name,
                con=conn,
                if_exists="append",
                index=False,
                chunksize=10000
            )

            print(f"{table_name}: {len(datasets[dataset_name])} registros carregados")