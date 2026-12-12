# ML Pipeline Infrastructure (ml_pipeline_infra)

A MySQL schema modeling the orchestration and metadata layer behind an AI/ML pipeline system — tracking pipeline runs, step-by-step execution logs, embedding jobs, and where the resulting vectors are stored.

This project is part of a SQL portfolio progressing from relational fundamentals toward data infrastructure for ML systems, building on the schema patterns from the ML Metadata Store project.

## Why this project

Modern ML systems rely on infrastructure to track *what ran, when, and what it produced* — not just the models themselves. This schema demonstrates that layer: a relational store for pipeline execution history and embedding generation metadata, similar to what sits behind orchestration tools like Airflow or MLflow in production.

## Schema Overview

Six tables, split into two connected halves:

**Pipeline Orchestration**
- `pipelines` — defines a named pipeline (e.g., "Embedding Refresh Pipeline")
- `pipeline_runs` — one row per execution of a pipeline, with status and timing
- `pipeline_steps` — the individual steps within a run (extract → generate embeddings → load to vector store), each with its own status, duration, and error message

**Embedding Generation**
- `embedding_models` — the models available for generating embeddings (name, provider, dimension, version)
- `embedding_jobs` — a job that generates embeddings for a dataset, linked to both the model used and the pipeline run that triggered it
- `embedding_metadata` — one row per embedded record, pointing to where the actual vector lives via `vector_store_uri`

The two halves connect through `embedding_jobs.pipeline_id`, enabling queries like "show every embedding produced by a specific pipeline run."

## Seed Data

The sample data models three real pipelines running over a five-day window:

- **Embedding Refresh Pipeline** — a nightly job refreshing product catalog embeddings (3 runs)
- **Customer Support KB Ingestion** — generates embeddings from support docs for RAG (1 run)
- **Model Evaluation Pipeline** — batch evaluation against a benchmark set (1 run)

Four embedding models are represented across three providers (OpenAI, HuggingFace, AWS), showing the schema isn't tied to a single vendor.

**The data intentionally includes a failure case**, not just success paths: on 2026-08-21, the Embedding Refresh Pipeline's `generate_embeddings` step failed with an API rate limit error. That failure cascades correctly through the schema — the pipeline step is marked `failed`, the corresponding embedding job is marked `failed` with a `NULL` completion time, and the pipeline run itself is marked `failed`. This demonstrates the schema can represent partial/failed executions, not just the happy path — useful for queries like failure-rate-by-pipeline or time-to-failure analysis.

## Sample Queries

- **2-table JOIN** — pairs each embedding job with the model that generated it (`embedding_jobs` ⋈ `embedding_models`).
- **3-table JOIN (full lineage)** — traces a job back through its model *and* the pipeline that triggered it, giving the complete lineage: job → model → pipeline.
- **LEFT JOIN** — lists every embedding job, including ones with no corresponding vector storage record yet (`embedding_jobs` ⟕ `embedding_metadata`), useful for spotting jobs that finished without producing metadata.
- **JOIN + aggregation** — completion rate per model, using a `CASE`-based conditional `SUM` grouped by model name to compare reliability across providers.
- **Correlated subquery** — flags embedding jobs that took longer than average *for their specific pipeline* (not the global average), by comparing each job's duration against an average scoped to `pipeline_id` in the subquery.

## Design Note: Why No Vectors in MySQL

This schema intentionally does **not** store vector embeddings themselves. MySQL has no native vector similarity search (no ANN indexing), so it's the wrong tool for that job. Instead, `embedding_metadata.vector_store_uri` stores a *pointer* to where the vector actually lives (e.g., an S3 path in the seed data).

This reflects a real architectural decision: relational databases are well-suited for tracking orchestration metadata (jobs, runs, status, lineage), while vector storage and similarity search belong in a purpose-built vector database or object store. This schema models the metadata/orchestration layer of that split, not the vector store itself.

## Entity-Relationship Diagram

![ER Diagram](er_diagram_ml_infra.png)

*(Generated via MySQL Workbench's Reverse Engineer feature)*

## Tech Stack

- MySQL 8.0
- MySQL Workbench (schema design, ER diagram generation)

## Status

Schema and seed data complete, including a deliberate failure scenario to demonstrate error tracking. Query set includes JOINs (2-table, 3-table, LEFT JOIN), aggregation, and a correlated subquery.
