import pandas as pd

def transform_events(df: pd.DataFrame) -> pd.DataFrame:
    df = df.copy()

    df["date_start"] = pd.to_datetime(df["date_start"])
    df["date_end"] = pd.to_datetime(df["date_end"])

    df["is_candidate"] = df["is_candidate"].astype(bool)



    return df