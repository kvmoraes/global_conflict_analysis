from etl.extract import extract_all
from etl.transform import transform_all
from etl.load_staging import create_staging_tables, load_staging

# Extração
datasets = extract_all()

# Transformação
transformed = transform_all(datasets)

# Criação das tabelas
create_staging_tables()

# Carga no PostgreSQL
load_staging(transformed)

print("\nCarga de staging realizada")