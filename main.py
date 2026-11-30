from etl.extract import extract_all
from etl.validate import validate_all
from etl.transform import transform_all

datasets = extract_all()
transformed = transform_all(datasets)

for name, df in transformed.items():
    print(f"\n{name}:")
    print(f"Linhas: {len(df)}")
    print(f"Colunas: {len(df.columns)}")
    print(df.dtypes)