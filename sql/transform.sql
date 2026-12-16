BEGIN;

-- 1. Populate user dimension
INSERT INTO analytics.dim_users (
    user_id,
    subscription_tier
)
SELECT DISTINCT ON (user_id)
    user_id,
    subscription_tier
FROM staging.ai_requests
ORDER BY user_id, request_timestamp DESC, request_id DESC
ON CONFLICT (user_id) DO UPDATE
SET subscription_tier = EXCLUDED.subscription_tier;

-- 2. Populate model dimension
INSERT INTO analytics.dim_models (
    model_name,
    provider
)
SELECT DISTINCT
    model_name,
    provider
FROM staging.ai_requests
ON CONFLICT (model_name, provider) DO NOTHING;

-- 3. Populate date dimension
INSERT INTO analytics.dim_date (
    date_id,
    year,
    month,
    day,
    weekday
)
SELECT DISTINCT
    (request_timestamp AT TIME ZONE 'UTC')::DATE,
    EXTRACT(YEAR FROM request_timestamp AT TIME ZONE 'UTC')::INTEGER,
    EXTRACT(MONTH FROM request_timestamp AT TIME ZONE 'UTC')::INTEGER,
    EXTRACT(DAY FROM request_timestamp AT TIME ZONE 'UTC')::INTEGER,
    TO_CHAR(request_timestamp AT TIME ZONE 'UTC', 'FMDay')
FROM staging.ai_requests
ON CONFLICT (date_id) DO NOTHING;

-- 4. Populate request fact table
INSERT INTO analytics.fact_requests (
    request_id,
    user_id,
    model_id,
    date_id,
    session_id,
    request_timestamp,
    input_tokens,
    output_tokens,
    cost_usd,
    latency_ms,
    success,
    error_category
)
SELECT
    s.request_id,
    s.user_id,
    m.model_id,
    (s.request_timestamp AT TIME ZONE 'UTC')::DATE,
    s.session_id,
    s.request_timestamp,
    s.input_tokens,
    s.output_tokens,
    s.cost_usd,
    s.latency_ms,
    s.success,
    s.error_category
FROM staging.ai_requests AS s
JOIN analytics.dim_models AS m
    ON s.model_name = m.model_name
    AND s.provider = m.provider
ON CONFLICT (request_id) DO NOTHING;

COMMIT;
