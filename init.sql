
CREATE TABLE IF NOT EXISTS analysis_tasks (
    id UUID PRIMARY KEY,

    status VARCHAR(20) NOT NULL
        CHECK (status IN (
            'PENDING',
            'PROCESSING',
            'COMPLETED',
            'FAILED'
        )),

    geo_json TEXT NOT NULL,

    date_start DATE NOT NULL,
    date_end DATE NOT NULL,

    cloud_max DOUBLE PRECISION NOT NULL
        CHECK (cloud_max >= 0 AND cloud_max <= 100),

    error_message TEXT,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_analysis_dates
        CHECK (date_start <= date_end)
);


CREATE TABLE IF NOT EXISTS analysis_results (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    task_id UUID NOT NULL,

    index_name VARCHAR(20) NOT NULL
        CHECK (index_name IN (
            'NDVI',
            'NDMI',
            'PRI',
            'CIrededge'
        )),

    file_name VARCHAR(255) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_analysis_results_task
        FOREIGN KEY (task_id)
        REFERENCES analysis_tasks(id)
        ON DELETE CASCADE,

    CONSTRAINT uq_task_index
        UNIQUE (task_id, index_name),

    CONSTRAINT uq_result_file
        UNIQUE (file_name)
);


CREATE INDEX IF NOT EXISTS idx_analysis_tasks_status
    ON analysis_tasks(status);

CREATE INDEX IF NOT EXISTS idx_analysis_results_task_id
    ON analysis_results(task_id);
