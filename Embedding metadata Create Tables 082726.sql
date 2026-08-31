# Create Embedding Table #

CREATE TABLE embedding_models (
	model_id INT PRIMARY KEY AUTO_INCREMENT,
    model_name VARCHAR(100) NOT NULL,
    provider VARCHAR(50),
    dimension INT,
    version VARCHAR(20)
    );
    
    # Correct spelling #
    
    ALTER TABLE embedding_models
    CHANGE COLUMN model_nane model_name VARCHAR(100);
    

# Added Pipeline_id Link from embedding_job to pipelines #

    
    CREATE TABLE embedding_jobs (
		job_id INT PRIMARY KEY AUTO_INCREMENT,
        model_id INT,
        source_dataset VARCHAR(100),
        status VARCHAR(20),
        started_at DATETIME,
        completed_at DATETIME,
        FOREIGN KEY (model_id) REFERENCES embedding_models(model_id)
        );
        
        
        ALTER TABLE embedding_jobs
        ADD COLUMN pipeline_id INT,
        ADD FOREIGN KEY (pipeline_id) REFERENCES pipelines(pipeline_id);
        
        
        CREATE TABLE embedding_metadata (
        embedding_id INT PRIMARY KEY AUTO_INCREMENT,
        job_id INT,
        source_record_id VARCHAR(100),
        vector_store_location VARCHAR(255),
        created_at DATETIME,
        FOREIGN KEY (job_id) REFERENCES embedding_jobs(job_id)
        );
        
        
        # Create Pipelines Table #
        
        CREATE TABLE pipelines (
			pipeline_id INT PRIMARY KEY AUTO_INCREMENT,
            pipeline_name VARCHAR(100) NOT NULL,
            description TEXT
            );
            
		CREATE TABLE pipeline_runs (
			run_id INT PRIMARY KEY AUTO_INCREMENT,
            pipeline_id INT,
            status VARCHAR(20),
            triggered_by VARCHAR(50),
            start_time DATETIME,
            end_time DATETIME,
            FOREIGN KEY (pipeline_id) REFERENCES pipelines(pipeline_id)
            );
            
		CREATE TABLE pipeline_steps (
			step_id INT PRIMARY KEY AUTO_INCREMENT,
			run_id INT,
			step_name VARCHAR(100),
			step_order INT,
			status VARCHAR(20),
			duration_seconds INT,
			error_message TEXT,
			FOREIGN KEY (run_id) REFERENCES pipeline_runs(run_id)
                );
                
        
      