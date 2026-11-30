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

def check_event_dates(df: pd.DataFrame) -> None:
    print("\nVALIDAÇÃO DE DATAS: events")

    start_dates = pd.to_datetime(df["date_start"], errors="coerce")
    end_dates = pd.to_datetime(df["date_end"], errors="coerce")

    invalid_start = start_dates.isna()
    invalid_end = end_dates.isna()

    reversed_dates = (
        start_dates.notna()
        & end_dates.notna()
        & (start_dates > end_dates)
    )

    print(f"Datas iniciais inválidas: {invalid_start.sum()}")
    print(f"Datas finais inválidas: {invalid_end.sum()}")
    print(f"Data inicial posterior à final: {reversed_dates.sum()}")

def check_deaths(df: pd.DataFrame) -> None:
    print("\nVALIDAÇÃO DE MORTES: events")

    negative_deaths = (
        (df["deaths_low"] < 0)
        | (df["deaths_best"] < 0)
        | (df["deaths_high"] < 0)
    )

    inconsistent_deaths = (
        (df["deaths_best"] > df["deaths_high"])
        | (df["deaths_low"] > df["deaths_best"])
    )

    print(f"Registros com mortes negativas: {negative_deaths.sum()}")
    print(f"Registros com estimativas inconsistentes: {inconsistent_deaths.sum()}")

def check_coordinates(df: pd.DataFrame) -> None:
    print("\nVALIDAÇÃO DE COORDENADAS: events")

    missing_coordinates = (
        df["latitude"].isna()
        | df["longitude"].isna()
    )

    invalid_coordinates = (
        (df["latitude"] < -90)
        | (df["latitude"] > 90)
        | (df["longitude"] < -180)
        | (df["longitude"] > 180)
    )

    print(f"Registros com coordenadas ausentes: {missing_coordinates.sum()}")
    print(f"Registros com coordenadas fora dos limites: {invalid_coordinates.sum()}")

def check_death_rate(df: pd.DataFrame) -> None:
    valid = df["population"].notna() & (df["population"] > 0)

    calculated_rate = (
        df.loc[valid, "deaths_best"]
        / df.loc[valid, "population"]
        * 100_000
    )

    difference = (
        calculated_rate - df.loc[valid, "deaths_best_per_100k"]
    ).abs()

    inconsistent = difference > 0.01

    print("\nVALIDAÇÃO DA TAXA DE MORTALIDADE:")
    print(f"Registros válidos para comparação: {valid.sum()}")
    print(f"Taxas inconsistentes: {inconsistent.sum()}")

def validate_all(datasets: dict[str, pd.DataFrame]) -> None:
    for name, df in datasets.items():
        check_structure(df, name)
        check_nulls(df, name)
        check_duplicates(df, name)
        check_numeric_statistics(df, name)

    # Verificações específicas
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

    check_event_dates(datasets["events"])
    check_deaths(datasets["events"])
    check_coordinates(datasets["events"])

    check_death_rate(datasets["country_year"])
