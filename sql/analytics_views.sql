BEGIN;

-- 1. Overall platform KPIs
CREATE OR REPLACE VIEW analytics.v_overview AS
SELECT
    COUNT(*) AS total_requests,
    COUNT(DISTINCT user_id) AS active_users,
    COUNT(DISTINCT session_id) AS total_sessions,
    SUM(input_tokens) AS total_input_tokens,
    SUM(output_tokens) AS total_output_tokens,
    SUM(input_tokens::bigint + output_tokens) AS total_tokens,
    ROUND(SUM(cost_usd), 2) AS total_cost_usd,
    ROUND(AVG(latency_ms), 2) AS avg_latency_ms,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE success)
        / NULLIF(COUNT(*), 0), 2
    ) AS success_rate_pct
FROM analytics.fact_requests;


-- 2. Daily usage trends
CREATE OR REPLACE VIEW analytics.v_daily_usage AS
SELECT
    date_id,
    COUNT(*) AS total_requests,
    COUNT(DISTINCT user_id) AS active_users,
    COUNT(DISTINCT session_id) AS total_sessions,
    SUM(input_tokens::bigint + output_tokens) AS total_tokens,
    ROUND(SUM(cost_usd), 2) AS total_cost_usd,
    ROUND(AVG(latency_ms), 2) AS avg_latency_ms,
    COUNT(*) FILTER (WHERE NOT success) AS failed_requests
FROM analytics.fact_requests
GROUP BY date_id;


-- 3. AI model performance
CREATE OR REPLACE VIEW analytics.v_model_performance AS
SELECT
    m.model_name,
    m.provider,
    COUNT(*) AS total_requests,
    SUM(f.input_tokens::bigint + f.output_tokens) AS total_tokens,
    ROUND(SUM(f.cost_usd), 2) AS total_cost_usd,
    ROUND(AVG(f.cost_usd), 6) AS avg_cost_per_request,
    ROUND(AVG(f.latency_ms), 2) AS avg_latency_ms,
    ROUND(
        (PERCENTILE_CONT(0.95) WITHIN GROUP
        (ORDER BY f.latency_ms))::numeric, 2
    ) AS p95_latency_ms,
    ROUND(
        100.0 * COUNT(*) FILTER (WHERE f.success)
        / NULLIF(COUNT(*), 0), 2
    ) AS success_rate_pct
FROM analytics.fact_requests f
JOIN analytics.dim_models m
    ON f.model_id = m.model_id
GROUP BY m.model_name, m.provider;


-- 4. Subscription tier analytics
CREATE OR REPLACE VIEW analytics.v_subscription_analytics AS
SELECT
    u.subscription_tier,
    COUNT(DISTINCT f.user_id) AS active_users,
    COUNT(*) AS total_requests,
    COUNT(DISTINCT f.session_id) AS total_sessions,
    SUM(f.input_tokens::bigint + f.output_tokens) AS total_tokens,
    ROUND(SUM(f.cost_usd), 2) AS total_cost_usd,
    ROUND(
        COUNT(*)::numeric
        / NULLIF(COUNT(DISTINCT f.user_id), 0), 2
    ) AS requests_per_user
FROM analytics.fact_requests f
JOIN analytics.dim_users u
    ON f.user_id = u.user_id
GROUP BY u.subscription_tier;


-- 5. Error analysis
CREATE OR REPLACE VIEW analytics.v_error_analysis AS
SELECT
    m.model_name,
    m.provider,
    f.error_category,
    COUNT(*) AS error_count,
    ROUND(AVG(f.latency_ms), 2) AS avg_latency_ms,
    ROUND(SUM(f.cost_usd), 2) AS total_failed_cost_usd
FROM analytics.fact_requests f
JOIN analytics.dim_models m
    ON f.model_id = m.model_id
WHERE NOT f.success
GROUP BY m.model_name, m.provider, f.error_category;


-- 6. Individual user engagement
CREATE OR REPLACE VIEW analytics.v_user_engagement AS
SELECT
    f.user_id,
    u.subscription_tier,
    COUNT(*) AS total_requests,
    COUNT(DISTINCT f.session_id) AS total_sessions,
    COUNT(DISTINCT f.date_id) AS active_days,
    MIN(f.request_timestamp) AS first_request,
    MAX(f.request_timestamp) AS last_request,
    SUM(f.input_tokens::bigint + f.output_tokens) AS total_tokens,
    ROUND(SUM(f.cost_usd), 2) AS total_cost_usd
FROM analytics.fact_requests f
JOIN analytics.dim_users u
    ON f.user_id = u.user_id
GROUP BY f.user_id, u.subscription_tier;

COMMIT;
