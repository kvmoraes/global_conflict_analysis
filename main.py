from etl.extract import extract_all
from etl.validate import validate_all
from etl.transform import transform_events

datasets = extract_all()

events = transform_events(datasets["events"])

text_columns = events.select_dtypes(include="object").columns

for column in text_columns:
    spaces = (
        events[column].dropna()
        .astype(str)
        .ne(events[column].dropna().astype(str).str.strip())
    ).sum()

    print(f"{column}: {spaces} valores com espaços extras")
