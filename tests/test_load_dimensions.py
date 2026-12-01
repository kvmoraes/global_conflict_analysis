from sqlalchemy import text

from etl.load_dimensions import create_dimensions, populate_dimensions
from etl.database import engine

# Criação das dimensões
create_dimensions()

# Preenchimento das dimensões
populate_dimensions()

# Conferência da dimensão de data
with engine.connect() as conn:
    for table in [
        "dim_data",
        "dim_ano",
        "dim_pais",
        "dim_tipo_violencia",
        "dim_local_evento",
        "dim_conflito"
    ]:
        result = conn.execute(text(f"SELECT COUNT(*) FROM {table}"))

        print(f"{table}: {result.scalar()} registros")