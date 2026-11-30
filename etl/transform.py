import pandas as pd

def transform_events(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()

    df["date_start"] = pd.to_datetime(df["date_start"])
    df["date_end"] = pd.to_datetime(df["date_end"])
    df["is_candidate"] = df["is_candidate"].astype(bool)

    return df

def transform_country_year(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()

    df["is_candidate"] = df["is_candidate"].astype(bool)

    return df

def transform_conflicts(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()

    return df

def transform_all(datasets: dict[str, pd.DataFrame]) -> dict[str, pd.DataFrame]:
    transformed = {
        "events": transform_events(datasets["events"]),
        "country_year": transform_country_year(datasets["country_year"]),
        "conflicts": transform_conflicts(datasets["conflicts"]),
    }

    return transformed