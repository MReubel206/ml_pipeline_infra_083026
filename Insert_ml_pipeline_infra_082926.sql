# 1. Insert Data Pipelines (no dependencies) #

INSERT INTO pipelines (pipeline_id, pipeline_name, description) VALUES
(1, 'Embedding Refresh Pipeline', 'Nightly pipeline to refresh embedding for the product catalog'),
(2, 'Customer Support KB Ingestion', 'Ingests support docs and generates embedding for RAGS'),
(3, 'Model Evaluation Pipeline', 'Runs batch evaluation jobs against new embedding models');


#2 Embedding models (no dependencies) #

INSERT INTO embedding_models (model_id, model_name, provider, dimension, version) VALUES
(1, 'text-embedding-3-small','OpenAI',1536,'v1'),
(2,'text-embedding-3-large','OpenAI',3072,'v1'),
(3,'all-MiniLM-L6-v2','HuggingFace',384,'v2'),
(4,'titan-embed-text','AWS',1536,'v1');


# 3. Pipeline_runs (depends on pipelines) #

INSERT INTO pipeline_runs (run_id, pipeline_id, status, triggered_by, start_time, end_time) VALUES
(1,1, 'completed','cron_scheduler','2026-08-20 02:00:00','2026-08-20 02:45:00'),
(2,1, 'failed','cron_schduler','2026-08-21 2:00:00','2026-08-21 02:10:00'),
(3, 2, 'completed', 'manual', '2026-08-22 09:15:00', '2026-08-22 09:50:00'),
(4, 3, 'completed', 'cron_scheduler', '2026-08-23 04:00:00', '2026-08-23 05:30:00'),
(5, 1, 'completed', 'cron_scheduler', '2026-08-24 02:00:00', '2026-08-24 02:40:00');


# 4. embedding_jobs (depends on embedding_models, pipelines) #

INSERT INTO embedding_jobs (job_id, model_id, source_dataset, status, started_at, completed_at, pipeline_id) VALUES
(1,1,'product_catalog_2026_08','completed','2026-08-20 02:05:00','2026-08-20 2:40:00', 1),
(2, 2, 'product_catalog_2026_08', 'failed', '2026-08-21 02:05:00', NULL, 1),
(3, 3, 'support_docs_v2', 'completed', '2026-08-22 09:20:00', '2026-08-22 09:45:00', 2),
(4, 4, 'eval_benchmark_set', 'completed', '2026-08-23 04:10:00', '2026-08-23 05:20:00', 3),
(5, 1, 'product_catalog_2026_08', 'completed', '2026-08-24 02:05:00', '2026-08-24 02:35:00', 1);

DESCRIBE embedding_jobs;

ALTER TABLE embedding_jobs
ADD COLUMN pipeline_id INT,
ADD FOREIGN KEY (pipeline_id) REFERENCES pipelines(pipeline_id);


# 5. embedding_metadata (depends on embedding_jobs) Adding vector storage. #
-- --this gives the the ability to veiw the difference between metadata and vector storage --

INSERT INTO embedding_metadata (embedding_jobs, job_id, source_record_id,vector_store_location, created_at) VALUES
(1, 1, 'prod_10245', 's3://embeddings-bucket/product/10245.vec', '2026-08-20 02:10:00'),
(2, 3, 'doc_88213', 's3://embeddings-bucket/support/88213.vec', '2026-08-22 09:25:00'),
(3, 4, 'eval_00391', 's3://embeddings-bucket/eval/00391.vec', '2026-08-23 04:15:00'),
(4, 5, 'prod_10391', 's3://embeddings-bucket/product/10391.vec', '2026-08-24 02:10:00'),
(5, 5, 'prod_10402', 's3://embeddings-bucket/product/10402.vec', '2026-08-24 02:12:00');

DESCRIBE embedding_metadata;

ALTER TABLE embedding_metadata
ADD COLUMN vector_store_uri VARCHAR(255);

DESCRIBE embedding_metadata;

UPDATE embedding_metadata
SET vector_store_uri = CONCAT('s3://ml-pipeline-infra/embedding_job_', job_id, '/vectors.parquet')
WHERE job_id IS NOT NULL;

-- # didn't go thorugh because you already have job_id --

ALTER TABLE embedding_metadata
ADD COLUMN job_id INT,
ADD FOREIGN KEY (job_id) REFERENCES embedding_jobs(job_id);

# Just alter foreign key #

ALTER TABLE embedding_metadata
ADD FOREIGN KEY (job_id) REFERENCES embedding_jobs(job_id);


# 6. Pipeline_steps (depends on pipeline_runs) #

DESCRIBE pipeline_steps;

INSERT INTO pipeline_steps (step_id, run_id, step_name, step_order, status, duration_seconds, error_message) VALUES
(1, 1, 'extract_data', 1, 'completed', 120, NULL),
(2, 1, 'generate_embeddings', 2, 'completed', 1800, NULL),
(3, 1, 'load_to_vector_store', 3, 'completed', 300, NULL),
(4, 2, 'extract_data', 1, 'completed', 115, NULL),
(5, 2, 'generate_embeddings', 2, 'failed', 60, 'API rate limit exceeded'),
(6, 3, 'extract_data', 1, 'completed', 200, NULL),
(7, 3, 'generate_embeddings', 2, 'completed', 1500, NULL),
(8, 3, 'load_to_vector_store', 3, 'completed', 250, NULL),
(9, 4, 'extract_data', 1, 'completed', 400, NULL),
(10, 4, 'generate_embeddings', 2, 'completed', 4200, NULL),
(11, 4, 'load_to_vector_store', 3, 'completed', 600, NULL),
(12, 5, 'extract_data', 1, 'completed', 110, NULL),
(13, 5, 'generate_embeddings', 2, 'completed', 1750, NULL),
(14, 5, 'load_to_vector_store', 3, 'completed', 290, NULL);


