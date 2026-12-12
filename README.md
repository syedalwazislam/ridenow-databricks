# RideNow: an end-to-end lakehouse on Databricks Free Edition

A hands-on project that covers the Databricks platform from ingestion to machine learning, built on a synthetic ride-hailing dataset. The goal was to learn every major feature by building something real, then break it on purpose to see how each feature behaves.

> **Note on data:** all data in this project is synthetic. It is produced by a Python generator in this repo, with deliberately bad records mixed in so the data quality rules have something to catch. Model metrics show that the workflow works, not real-world performance.

## Architecture

```mermaid
flowchart LR
  G[Python generator notebook] --> V[(Unity Catalog Volume)]
  V --> B[Bronze: Auto Loader streaming tables]
  B --> S[Silver: expectations + SCD Type 2 drivers]
  S --> A[Gold: materialized views]
  A --> D[Dashboard + Genie space]
  S --> M[MLflow cancellation model in Unity Catalog]
  J[Lakeflow Job] -.-> B
```

## What I built

- **Unity Catalog foundation:** catalog `ride` with `landing`, `bronze`, `silver`, `gold` and `ml` schemas and a Volume for raw files.
- **Ingestion:** a generator that drops JSON trip and driver files into a Volume, ingested with Auto Loader (`cloudFiles`) and, for comparison, `COPY INTO`.
- **Declarative pipeline (Lakeflow):** bronze streaming tables, a cleaned silver layer with data quality expectations (drop, fail and warn behaviors), SCD Type 2 driver history using `AUTO CDC`, and gold materialized views for city and driver KPIs.
- **Delta Lake:** time travel, `RESTORE`, `MERGE`, constraints, change data feed, liquid clustering, `OPTIMIZE` and `VACUUM`.
- **Orchestration:** a Lakeflow Job that generates data, runs the pipeline and validates the output, with retries and repair runs.
- **Analytics:** a dashboard on the gold layer and a Genie space for natural-language questions.
- **Governance:** grants, a column mask and a row filter, tags and lineage in Unity Catalog.
- **Machine learning:** an MLflow-tracked model that predicts trip cancellation, registered in Unity Catalog with a `champion` alias and used for batch scoring.

## Repository structure

```
01_setup/                 catalog, schemas and Volume setup
02_ingestion/
  generator               synthetic data generator
  autoloader              Auto Loader demo
03_pipeline/
  transformations/        bronze, silver, SCD2 and gold SQL files
04_delta/
  delta_features          time travel, restore, merge, CDF, clustering
05_ml/
  train_cancel_model      training, MLflow tracking and registration
```

## Results

| Item | Value |
|---|---|
| Synthetic trips generated | `<number>` |
| Rows dropped by data quality rules | `<number>` |
| Model ROC-AUC on held-out data | `<value>` |
| Registered model | `ride.ml.cancel_model` (alias: `champion`) |

The model learns the cancellation patterns I coded into the generator, so these numbers only show that the training, tracking and registration workflow works end to end.

## How to run it

1. Sign up for [Databricks Free Edition](https://www.databricks.com/learn/free-edition).
2. Create a Git folder from this repo (**Workspace > Create > Git folder**).
3. Create the catalog `ride` in Catalog Explorer, then run `01_setup/setup` to create the schemas and Volume.
4. Run `02_ingestion/generator` a few times to produce files in the Volume.
5. Create an ETL pipeline using the SQL files in `03_pipeline/transformations`, with default catalog `ride`, and run it.
6. Run the notebooks in `04_delta` and `05_ml`.
7. Optionally create a job with tasks for the generator, the pipeline and a validation step.

Free Edition limits compute and quotas, so stop pipelines and jobs when you are not using them.

## What I learned

- Breaking things on purpose teaches more than building them: sending bad data through the pipeline, deleting rows and restoring them with time travel, and repairing a failed job run.
- Data quality expectations are most useful when you decide per rule whether a violation should warn, drop the row or fail the update.
- SCD Type 2 history is easy to get with declarative CDC, but you need to join on the current version (`__END_AT IS NULL`) in downstream tables.
- Training on synthetic data only proves the workflow. Making the data learnable means the model finds the rules you wrote.

## Limitations and future work

- Free Edition is serverless-only with quotas, so there is no cluster tuning or custom networking.
- The data is synthetic and the model is a simple baseline.
- Not built yet: GenAI features (AI Functions and a RAG assistant), a Databricks App, Lakebase, and Databricks Asset Bundles with CI/CD.

## License and attribution

Code in this repository is released under the MIT License. Built on Databricks Free Edition for learning purposes.
