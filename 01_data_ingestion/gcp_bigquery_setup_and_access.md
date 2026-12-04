# GCP BigQuery Setup & Access Control Guide

**GCP Project ID:** `my-project-9260-1724235797186`  
**Datasets:** `raw_instacart` (Landing/Staging) & `analytics_instacart` (Star Schema Warehouse)

## Step 1: Enable BigQuery & Provision Datasets
Run the following commands in **Google Cloud Shell** inside project `my-project-9260-1724235797186`:

```bash
gcloud config set project my-project-9260-1724235797186
gcloud services enable bigquery.googleapis.com
bq mk --dataset --location=US my-project-9260-1724235797186:raw_instacart
bq mk --dataset --location=US my-project-9260-1724235797186:analytics_instacart
```

## Step 2: Grant Access to Team Members & Evaluators (IAM)
1. Open the **Google Cloud Console** and select project `my-project-9260-1724235797186`.
2. Navigate to **IAM & Admin > IAM** and click **Grant Access**.
3. Under **New principals**, enter the Google email address of each team member or evaluator.
4. Assign the following two least-privilege predefined roles:
   - **BigQuery Data Editor** (`roles/bigquery.dataEditor`): Allows creating, updating, and querying tables in `raw_instacart` and `analytics_instacart`.
   - **BigQuery Job User** (`roles/bigquery.jobUser`): Allows executing SQL queries and load jobs within the project.
5. Click **Save**.

## Step 3: Create Service Account for Python, SQLAlchemy & CI/CD
1. Go to **IAM & Admin > Service Accounts** and click **Create Service Account**.
2. Name it `instacart-elt-runner` and grant it **BigQuery Data Editor** and **BigQuery Job User**.
3. Open the created service account, go to **Keys > Add Key > Create new key > JSON**, and download the key file.
4. Set `export GOOGLE_APPLICATION_CREDENTIALS="/path/to/key.json"` locally (never commit the JSON key to Git).
