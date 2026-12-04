"""
01_data_ingestion/ingest_to_bq.py
Loads raw Instacart Kaggle CSV files into GCP BigQuery raw_instacart dataset.
Project ID: my-project-9260-1724235797186
"""
import os
from google.cloud import bigquery

PROJECT_ID = "my-project-9260-1724235797186"
RAW_DATASET = "raw_instacart"
DATA_DIR = os.getenv("INSTACART_DATA_DIR", "data")

CSV_FILES = [
    "aisles.csv",
    "departments.csv",
    "products.csv",
    "orders.csv",
    "order_products__prior.csv",
    "order_products__train.csv",
]

def ensure_datasets(client: bigquery.Client) -> None:
    for ds_name in ["raw_instacart", "analytics_instacart"]:
        ds_id = f"{PROJECT_ID}.{ds_name}"
        dataset = bigquery.Dataset(ds_id)
        dataset.location = "US"
        client.create_dataset(dataset, exists_ok=True)
        print(f"Verified BigQuery dataset: {ds_id}")

def ingest_csv_files(client: bigquery.Client) -> None:
    for file_name in CSV_FILES:
        file_path = os.path.join(DATA_DIR, file_name)
        if not os.path.exists(file_path):
            raise FileNotFoundError(
                f"Expected CSV file not found at {file_path}. "
                "Download the Instacart Market Basket dataset from Kaggle into ./data/"
            )
        table_name = file_name.replace(".csv", "")
        table_id = f"{PROJECT_ID}.{RAW_DATASET}.{table_name}"

        job_config = bigquery.LoadJobConfig(
            source_format=bigquery.SourceFormat.CSV,
            skip_leading_rows=1,
            autodetect=True,
            write_disposition=bigquery.WriteDisposition.WRITE_TRUNCATE,
        )

        print(f"Ingesting {file_path} -> {table_id}...")
        with open(file_path, "rb") as source_file:
            job = client.load_table_from_file(source_file, table_id, job_config=job_config)
        job.result()

        table = client.get_table(table_id)
        print(f"  Completed: {table.num_rows:,} rows loaded into {table_id}")

if __name__ == "__main__":
    bq_client = bigquery.Client(project=PROJECT_ID)
    ensure_datasets(bq_client)
    ingest_csv_files(bq_client)
