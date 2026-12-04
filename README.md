# Instacart Market Basket Data Warehouse & Analytics Pipeline

**GCP Project ID:** `my-project-9260-1724235797186`  
**Warehouse Datasets:** `raw_instacart` & `analytics_instacart`

---

## Repository Structure (`main` Branch)

```text
instacart-data-warehouse/
├── .gitignore
├── README.md
├── requirements.txt
├── .github/workflows/elt_pipeline.yml
├── 01_data_ingestion/
│   ├── gcp_bigquery_setup_and_access.md
│   └── ingest_to_bq.py
├── 02_data_warehouse_design/
│   └── star_schema_ddl.sql
├── 03_elt_pipeline/
│   ├── transform_star_schema.sql
│   └── run_elt.py
├── 04_data_quality_testing/
│   └── data_quality_checks.sql
├── 05_data_analysis_python/
│   └── instacart_analysis.ipynb
├── 06_pipeline_orchestration/
│   └── elt_pipeline.yml
├── 07_documentation/
│   ├── Technical_Documentation.docx
│   ├── architecture_diagram.png
│   └── star_schema_diagram.png
└── 08_executive_presentation/
    └── Executive_Presentation.pptx
```

## Quickstart
1. Follow `01_data_ingestion/gcp_bigquery_setup_and_access.md` to configure IAM roles and create datasets.
2. Run `python 01_data_ingestion/ingest_to_bq.py` to load Kaggle CSVs into `raw_instacart`.
3. Run `python 03_elt_pipeline/run_elt.py` to populate the Star Schema and execute Data Quality tests.
4. Open `05_data_analysis_python/instacart_analysis.ipynb` to run the SQLAlchemy + Pandas analysis.
