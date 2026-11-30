import pandas as pd

def check_structure(df: pd.DataFrame, name: str) -> None:
    print(f"\n{'=' * 50}")
    print(f"ESTRUTURA: {name}")
    print(f"{'=' * 50}")

    print(f"Registros: {len(df)}")
    print(f"Colunas: {len(df.columns)}")

    print(f"\nTipos de dados:")
    print(df.dtypes)

def check_nulls(df: pd.DataFrame, name: str) -> None:
    print(f"\nVALORES NULOS: {name}")

    nulls = pd.DataFrame({
        "quantidade": df.isnull().sum(),
        "percentual": (df.isnull().mean() * 100).round(2)
    })

    print(nulls[nulls["quantidade"] > 0])

def check_duplicates(df: pd.DataFrame, name: str) -> None:
    print(f"\nDUPLICIDADES: {name}")

    print(f"Linhas completamente duplicadas: {df.duplicated().sum()}")


def check_key_duplicates(
    df: pd.DataFrame,
    columns: list[str],
    name: str
) -> None:
    duplicates = df.duplicated(subset=columns).sum()

    print(f"\nDUPLICIDADE DE CHAVE: {name}")
    print(f"Colunas analisadas: {columns}")
    print(f"Registros com chave duplicada: {duplicates}")


def check_numeric_statistics(df: pd.DataFrame, name: str) -> None:
    print(f"\nESTATÍSTICAS NUMÉRICAS: {name}")
    print(df.describe().round(2))


def validate_all(datasets: dict[str, pd.DataFrame]) -> None:
    for name, df in datasets.items():
        check_structure(df, name)
        check_nulls(df, name)
        check_duplicates(df, name)
        check_numeric_statistics(df, name)

    # Verificações específicas das chaves
    check_key_duplicates(
        datasets["events"],
        ["event_id"],
        "events"
    )

    check_key_duplicates(
        datasets["country_year"],
        ["iso3", "year", "type_of_violence", "is_candidate"],
        "country_year"
    )

    check_key_duplicates(
        datasets["conflicts"],
        ["conflict_id"],
        "conflicts"
    )
