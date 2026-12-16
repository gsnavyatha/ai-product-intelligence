CREATE SCHEMA IF NOT EXISTS staging;
CREATE SCHEMA IF NOT EXISTS analytics;

-- Legacy SQLite migration table
CREATE TABLE IF NOT EXISTS staging.ai_interactions (
    interaction_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    accepted INTEGER CHECK (accepted IN (0, 1)),
    regenerated INTEGER CHECK (regenerated IN (0, 1)),
    tokens_used INTEGER CHECK (tokens_used >= 0),
    cost_usd NUMERIC(12, 6) CHECK (cost_usd >= 0),
    ingested_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);

-- Expanded AI product usage table
CREATE TABLE IF NOT EXISTS staging.ai_requests (
    request_id BIGINT PRIMARY KEY,
    user_id INTEGER NOT NULL,
    session_id VARCHAR(100) NOT NULL,
    model_name VARCHAR(100) NOT NULL,
    provider VARCHAR(100) NOT NULL,
    request_timestamp TIMESTAMPTZ NOT NULL,
    subscription_tier VARCHAR(30) NOT NULL,
    input_tokens INTEGER CHECK (input_tokens >= 0),
    output_tokens INTEGER CHECK (output_tokens >= 0),
    cost_usd NUMERIC(12, 6) CHECK (cost_usd >= 0),
    latency_ms NUMERIC(12, 3) CHECK (latency_ms >= 0),
    success BOOLEAN NOT NULL,
    error_category VARCHAR(100),
    ingested_at TIMESTAMPTZ DEFAULT CURRENT_TIMESTAMP
);
-- User dimension
CREATE TABLE IF NOT EXISTS analytics.dim_users (
    user_id INTEGER PRIMARY KEY,
    subscription_tier VARCHAR(30) NOT NULL
);

-- AI model dimension
CREATE TABLE IF NOT EXISTS analytics.dim_models (
    model_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    model_name VARCHAR(100) NOT NULL,
    provider VARCHAR(100) NOT NULL,
    UNIQUE (model_name, provider)
);

-- Date dimension
CREATE TABLE IF NOT EXISTS analytics.dim_date (
    date_id DATE PRIMARY KEY,
    year INTEGER NOT NULL,
    month INTEGER NOT NULL,
    day INTEGER NOT NULL,
    weekday VARCHAR(15) NOT NULL
);
-- AI request fact table
CREATE TABLE IF NOT EXISTS analytics.fact_requests (
    request_id BIGINT PRIMARY KEY,
    user_id INTEGER NOT NULL
        REFERENCES analytics.dim_users(user_id),
    model_id INTEGER NOT NULL
        REFERENCES analytics.dim_models(model_id),
    date_id DATE NOT NULL
        REFERENCES analytics.dim_date(date_id),
    session_id VARCHAR(100) NOT NULL,
    request_timestamp TIMESTAMPTZ NOT NULL,
    input_tokens INTEGER NOT NULL CHECK (input_tokens >= 0),
    output_tokens INTEGER NOT NULL CHECK (output_tokens >= 0),
    cost_usd NUMERIC(12, 6) NOT NULL CHECK (cost_usd >= 0),
    latency_ms NUMERIC(12, 3) NOT NULL CHECK (latency_ms >= 0),
    success BOOLEAN NOT NULL,
    error_category VARCHAR(100)
);


-- Analytical indexes
CREATE INDEX IF NOT EXISTS idx_fact_user
ON analytics.fact_requests(user_id);

CREATE INDEX IF NOT EXISTS idx_fact_model
ON analytics.fact_requests(model_id);

CREATE INDEX IF NOT EXISTS idx_fact_date
ON analytics.fact_requests(date_id);

CREATE INDEX IF NOT EXISTS idx_fact_timestamp
ON analytics.fact_requests(request_timestamp);

CREATE INDEX IF NOT EXISTS idx_staging_timestamp
ON staging.ai_requests(request_timestamp);

