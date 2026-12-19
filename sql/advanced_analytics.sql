
CREATE OR REPLACE VIEW analytics.v_daily_trends AS
WITH daily_metrics AS (
    SELECT
        date_id,
        COUNT(*) AS total_requests,
        COUNT(DISTINCT user_id) AS active_users,
        SUM(cost_usd) AS total_cost_usd,
        SUM(input_tokens + output_tokens) AS total_tokens,
        AVG(latency_ms) AS avg_latency_ms
    FROM analytics.fact_requests
    GROUP BY date_id
),
daily_comparison AS (
    SELECT *,
        LAG(total_requests) OVER (
            ORDER BY date_id
        ) AS previous_day_requests
    FROM daily_metrics
)
SELECT *,
    ROUND(
        AVG(total_requests) OVER (
            ORDER BY date_id
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 2
    ) AS rolling_7day_requests,
    ROUND(
        100.0 * (total_requests - previous_day_requests)
        / NULLIF(previous_day_requests, 0), 2
    ) AS daily_growth_pct
FROM daily_comparison;
CREATE OR REPLACE VIEW analytics.v_model_rankings AS
WITH model_metrics AS (
    SELECT
        m.model_name,
        m.provider,
        COUNT(*) AS total_requests,
        ROUND(AVG(f.latency_ms), 2) AS avg_latency_ms,
        ROUND(AVG(f.cost_usd), 6) AS avg_cost_usd,
        ROUND(SUM(f.cost_usd), 2) AS total_cost_usd,
        ROUND(
            100.0 * COUNT(*) FILTER (WHERE f.success)
            / COUNT(*), 2
        ) AS success_rate_pct
    FROM analytics.fact_requests f
    JOIN analytics.dim_models m
        ON f.model_id = m.model_id
    GROUP BY m.model_name, m.provider
)
SELECT *,
    RANK() OVER (
        ORDER BY total_requests DESC
    ) AS popularity_rank,
    DENSE_RANK() OVER (
        ORDER BY avg_latency_ms ASC
    ) AS speed_rank,
    DENSE_RANK() OVER (
        ORDER BY avg_cost_usd ASC
    ) AS cost_efficiency_rank,
    RANK() OVER (
        ORDER BY success_rate_pct DESC
    ) AS reliability_rank,
    RANK() OVER (
        PARTITION BY provider
        ORDER BY total_requests DESC
    ) AS provider_popularity_rank
FROM model_metrics;
CREATE OR REPLACE VIEW analytics.v_monthly_growth AS
WITH monthly_metrics AS (
    SELECT
        DATE_TRUNC('month', date_id)::date AS month,
        COUNT(*) AS total_requests,
        COUNT(DISTINCT user_id) AS active_users,
        COUNT(DISTINCT date_id) AS observed_days,
        SUM(input_tokens + output_tokens) AS total_tokens,
        ROUND(SUM(cost_usd), 2) AS total_cost_usd,
        ROUND(AVG(latency_ms), 2) AS avg_latency_ms
    FROM analytics.fact_requests
    GROUP BY DATE_TRUNC('month', date_id)::date
),
monthly_comparison AS (
    SELECT *,
        LAG(total_requests) OVER (
            ORDER BY month
        ) AS previous_month_requests,
        LAG(active_users) OVER (
            ORDER BY month
        ) AS previous_month_users,
        LAG(total_cost_usd) OVER (
            ORDER BY month
        ) AS previous_month_cost
    FROM monthly_metrics
)
SELECT *,
    ROUND(
        100.0 * (total_requests - previous_month_requests)
        / NULLIF(previous_month_requests, 0), 2
    ) AS request_growth_pct,
    ROUND(
        100.0 * (active_users - previous_month_users)
        / NULLIF(previous_month_users, 0), 2
    ) AS user_growth_pct,
    ROUND(
        100.0 * (total_cost_usd - previous_month_cost)
        / NULLIF(previous_month_cost, 0), 2
    ) AS cost_growth_pct,
    ROUND(
        total_requests::numeric / observed_days, 2
    ) AS avg_daily_requests
FROM monthly_comparison;
CREATE OR REPLACE VIEW analytics.v_monthly_retention AS
WITH monthly_activity AS (
    SELECT DISTINCT
        user_id,
        DATE_TRUNC('month', date_id)::date AS month
    FROM analytics.fact_requests
),
first_activity AS (
    SELECT
        user_id,
        MIN(month) AS first_month
    FROM monthly_activity
    GROUP BY user_id
),
monthly_metrics AS (
    SELECT
        a.month,
        COUNT(*) AS active_users,
        COUNT(*) FILTER (
            WHERE a.month = f.first_month
        ) AS new_observed_users,
        COUNT(*) FILTER (
            WHERE a.month > f.first_month
        ) AS returning_users,
        COUNT(p.user_id) AS retained_users
    FROM monthly_activity a
    JOIN first_activity f
        ON a.user_id = f.user_id
    LEFT JOIN monthly_activity p
        ON a.user_id = p.user_id
        AND p.month = (a.month - INTERVAL '1 month')::date
    GROUP BY a.month
)
SELECT
    m.*,
    p.active_users AS previous_month_users,
    ROUND(
        100.0 * m.retained_users
        / NULLIF(p.active_users, 0), 2
    ) AS retention_rate_pct
FROM monthly_metrics m
LEFT JOIN monthly_metrics p
    ON p.month = (m.month - INTERVAL '1 month')::date;
CREATE OR REPLACE VIEW analytics.v_cohort_retention AS
WITH monthly_activity AS (
    SELECT DISTINCT
        user_id,
        DATE_TRUNC('month', date_id)::date AS activity_month
    FROM analytics.fact_requests
),
user_cohorts AS (
    SELECT
        user_id,
        MIN(activity_month) AS cohort_month
    FROM monthly_activity
    GROUP BY user_id
),
cohort_sizes AS (
    SELECT
        cohort_month,
        COUNT(*) AS cohort_size
    FROM user_cohorts
    GROUP BY cohort_month
),
cohort_activity AS (
    SELECT
        c.cohort_month,
        a.activity_month,
        (
            EXTRACT(YEAR FROM AGE(a.activity_month, c.cohort_month)) * 12
            + EXTRACT(MONTH FROM AGE(a.activity_month, c.cohort_month))
        )::integer AS month_number,
        COUNT(*) AS active_users
    FROM monthly_activity a
    JOIN user_cohorts c
        ON a.user_id = c.user_id
    GROUP BY c.cohort_month, a.activity_month
)
SELECT
    a.cohort_month,
    a.activity_month,
    a.month_number,
    s.cohort_size,
    a.active_users,
    ROUND(
        100.0 * a.active_users
        / NULLIF(s.cohort_size, 0), 2
    ) AS retention_rate_pct
FROM cohort_activity a
JOIN cohort_sizes s
    ON a.cohort_month = s.cohort_month;
CREATE OR REPLACE VIEW analytics.v_model_cost_analysis AS
WITH model_costs AS (
    SELECT
        m.model_id,
        m.model_name,
        m.provider,
        COUNT(*) AS total_requests,
        SUM(f.input_tokens) AS total_input_tokens,
        SUM(f.output_tokens) AS total_output_tokens,
        SUM(f.input_tokens::bigint + f.output_tokens)
            AS total_tokens,
        SUM(f.cost_usd) AS total_cost_usd
    FROM analytics.fact_requests f
    JOIN analytics.dim_models m
        ON f.model_id = m.model_id
    GROUP BY m.model_id, m.model_name, m.provider
)
SELECT
    *,
    ROUND(
        total_cost_usd / NULLIF(total_requests, 0), 6
    ) AS avg_cost_per_request,
    ROUND(
        total_cost_usd * 1000000
        / NULLIF(total_tokens, 0), 4
    ) AS cost_per_million_tokens,
    ROUND(
        100.0 * total_cost_usd
        / NULLIF(SUM(total_cost_usd) OVER (), 0), 2
    ) AS cost_share_pct
FROM model_costs;


CREATE OR REPLACE VIEW analytics.v_daily_cost_trends AS
WITH daily_costs AS (
    SELECT
        date_id,
        COUNT(*) AS total_requests,
        SUM(input_tokens) AS total_input_tokens,
        SUM(output_tokens) AS total_output_tokens,
        SUM(input_tokens::bigint + output_tokens)
            AS total_tokens,
        SUM(cost_usd) AS daily_cost_usd
    FROM analytics.fact_requests
    GROUP BY date_id
)
SELECT
    *,
    ROUND(
        SUM(daily_cost_usd) OVER (
            ORDER BY date_id
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ), 2
    ) AS cumulative_cost_usd,
    ROUND(
        AVG(daily_cost_usd) OVER (
            ORDER BY date_id
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ), 4
    ) AS rolling_7day_cost_usd
FROM daily_costs;
