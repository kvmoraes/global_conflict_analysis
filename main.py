from etl.extract import extract_all
from etl.validate import validate_all

datasets = extract_all()
validate_all(datasets)