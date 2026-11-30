from pathlib import Path

import kagglehub
import pandas as pd

ROOT = kagglehub.dataset_download("dhananjayk2609/global-armed-conflict-events-1989-2026")
ROOT_PATH = Path(ROOT).resolve()

def extract_events() -> pd.DataFrame:
    path = ROOT_PATH / "conflict_events.csv"
    return pd.read_csv(path, low_memory=False)

def extract_country_year() -> pd.DataFrame:
    path = ROOT_PATH / "conflict_country_year.csv"
    return pd.read_csv(path, low_memory=False)

def extract_conflicts() -> pd.DataFrame:
    path = ROOT_PATH / "conflicts.csv"
    return pd.read_csv(path, low_memory=False)

def extract_all() -> dict[str, pd.DataFrame]:
    datasets = {
        "events": extract_events(),
        "country_year": extract_country_year(),
        "conflicts": extract_conflicts()
    }
    return datasets