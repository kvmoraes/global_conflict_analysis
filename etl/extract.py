from pathlib import Path
import pandas as pd

ROOT = Path(__file__).resolve().parent.parent
RAW_DATA_PATH = ROOT / "data" / "raw"

def extract_events() -> pd.DataFrame:
    path = RAW_DATA_PATH / "conflict_events.csv"
    return pd.read_csv(path, low_memory=False)

def extract_country_year() -> pd.DataFrame:
    path = RAW_DATA_PATH / "conflict_country_year.csv"
    return pd.read_csv(path, low_memory=False)

def extract_conflicts() -> pd.DataFrame:
    path = RAW_DATA_PATH / "conflicts.csv"
    return pd.read_csv(path, low_memory=False)

def extract_all() -> dict[str, pd.DataFrame]:
    datasets = {
        "events": extract_events(),
        "country_year": extract_country_year(),
        "conflicts": extract_conflicts()
    }
    return datasets