# 1. 2 table JOIN #

SELECT ej.job_id, ej.status, em.model_name
FROM embedding_jobs ej
JOIN embedding_models em ON ej.model_id = em.model_id;

-- Getting the actual column name to build off of subqueries --

DESCRIBE embedding_models;

DESCRIBE pipelines;

# 2. 3-table JOIN. Full lineage:job, model, and pipeline  #

SELECT ej.job_id, em.model_name, p.pipeline_name, ej.status, ej.started_at
FROM embedding_jobs ej
JOIN embedding_models em ON ej.model_id = em.model_id
JOIN pipelines p ON ej.pipeline_id = p.pipeline_id;


# 3. LEFT JOIN all jobs, even ones missing metadata/vector storage info #

SELECT ej.job_id, ej.status, emd.vector_store_uri
FROM embedding_jobs ej
LEFT JOIN embedding_metadata emd ON ej.job_id = emd.job_id;


# 4. JOIN + aggregate complettion rate per model #

SELECT em.model_name,
	COUNT(*) AS total_jobs,
    SUM(CASE WHEN ej.status = 'completed' THEN 1 ELSE 0 END) AS completed_jobs
FROM embedding_jobs ej
JOIN embedding_models em ON ej.model_id = em.model_id
GROUP BY em.model_name;


# Subqueires #


SELECT ej.job_id, ej.pipeline_id,
       TIMESTAMPDIFF(MINUTE, ej.started_at, ej.completed_at) AS duration_minutes
FROM embedding_jobs ej
WHERE TIMESTAMPDIFF(MINUTE, ej.started_at, ej.completed_at) > (
    SELECT AVG(TIMESTAMPDIFF(MINUTE, ej2.started_at, ej2.completed_at))
    FROM embedding_jobs ej2
    WHERE ej2.pipeline_id = ej.pipeline_id
);