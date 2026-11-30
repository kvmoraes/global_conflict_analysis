
from etl.extract import extract_all

datasets = extract_all()

for name, df in datasets.items():
    print(f"\nDataset: {name}")
    print(f"Registros: {len(df)}")
    print(f"Colunas: {len(df.columns)}")
    print(df.head())
