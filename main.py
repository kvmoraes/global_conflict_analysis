from etl.extract import extract_all
from etl.validate import validate_all
from etl.transform import transform_all

from etl.load_staging import create_staging_tables, load_staging
from etl.load_dimensions import create_dimensions, populate_dimensions
from etl.load_facts import (
    create_facts,
    populate_eventos,
    populate_pais_ano,
    populate_conflitos
)

def main():
    # Extração
    print("\n=== EXTRAÇÃO ===")
    datasets = extract_all()

    # Validação
    print("\n=== VALIDAÇÃO ===")
    validate_all(datasets)

    # Transformação
    print("\n=== TRANSFORMAÇÃO ===")
    transformed = transform_all(datasets)

    for name, df in transformed.items():
        print(f"{name}: {len(df)} registros")

    # Staging
    print("\n=== STAGING ===")
    create_staging_tables()
    load_staging(transformed)

    # Dimensões
    print("\n=== DIMENSÕES ===")
    create_dimensions()
    populate_dimensions()

    # Fatos
    print("\n=== FATOS ===")
    create_facts()
    populate_eventos()
    populate_pais_ano()
    populate_conflitos()

    print("\n=== ETL CONCLUÍDO ===")


if __name__ == "__main__":
    main()