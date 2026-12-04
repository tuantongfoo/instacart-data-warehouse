"""
03_elt_pipeline/run_elt.py
Executes the SQL ELT pipeline in BigQuery and runs Data Quality assertions.
"""
from google.cloud import bigquery

PROJECT_ID = "my-project-9260-1724235797186"

def execute_sql_file(client: bigquery.Client, path: str) -> None:
    print(f"Executing {path}...")
    with open(path, "r", encoding="utf-8") as f:
        sql = f.read()
    job = client.query(sql)
    job.result()
    print(f"Successfully executed {path}.")

if __name__ == "__main__":
    client = bigquery.Client(project=PROJECT_ID)
    execute_sql_file(client, "03_elt_pipeline/transform_star_schema.sql")
    execute_sql_file(client, "04_data_quality_testing/data_quality_checks.sql")
