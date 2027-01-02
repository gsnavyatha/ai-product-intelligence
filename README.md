
# AI Telemetry & Analytics Platform

![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-7C3AED?style=for-the-badge)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Tableau](https://img.shields.io/badge/Tableau-E97627?style=for-the-badge&logo=tableau&logoColor=white)

An end-to-end data engineering and analytics platform designed to transform AI product usage data into actionable business intelligence.

[**Explore the Interactive Tableau Dashboards →**](https://public.tableau.com/app/profile/navyatha.gobinath/viz/AIProductIntelligence/ExecutiveOverview)

## Overview

As AI products scale, understanding user adoption, model performance, operational reliability, and infrastructure costs becomes increasingly important.

This project simulates the data infrastructure behind an AI-powered SaaS product, combining automated data processing, relational data warehousing, SQL-based analytics, and interactive business intelligence dashboards.

All data is synthetically generated for demonstration and analytical purposes.

## Project Scale

| Metric | Value |
|---|---:|
| Simulated AI Requests | 100,000 |
| Simulated Users | 5,000 |
| Simulated Sessions | 89,616 |
| AI Models | 5 |
| AI Providers | 4 |
| Days of Usage Data | 90 |
| SQL Analytical Views | 13 |
| Interactive Tableau Dashboards | 5 |

## System Architecture

```mermaid
flowchart TD
    A[Simulated AI Product Data] --> B[Python Data Pipeline]
    B --> C[PostgreSQL Data Warehouse]
    C --> D[SQL Analytical Views]
    D --> E[Automated Python Export]
    E --> F[Tableau Dashboards]

    style A fill:#EDE9FE,stroke:#8B5CF6,color:#312E81
    style B fill:#DDD6FE,stroke:#8B5CF6,color:#312E81
    style C fill:#C4B5FD,stroke:#8B5CF6,color:#312E81
    style D fill:#DDD6FE,stroke:#8B5CF6,color:#312E81
    style E fill:#EDE9FE,stroke:#8B5CF6,color:#312E81
    style F fill:#C4B5FD,stroke:#8B5CF6,color:#312E81
```

## Key Features

### Data Engineering

- Designed a relational PostgreSQL data warehouse for AI product usage and performance data.
- Developed Python-based workflows to process and export analytical datasets.
- Containerized the database environment using Docker and Docker Compose.
- Implemented 13 reusable SQL analytical views to support downstream analytics and reporting.
- Connected Python applications to PostgreSQL using Psycopg.

### Product Analytics

- User adoption and engagement
- Active user trends
- AI model utilization
- Subscription and retention trends
- Cohort retention analysis
- Request volume and usage patterns

### Operational Analytics

- Model response latency
- Request success and failure rates
- Token consumption
- Estimated AI model costs
- Model performance comparisons
- Cost per request and million tokens

### Business Intelligence

- Developed five interactive Tableau dashboards.
- Designed executive-level visualizations covering nine key performance indicators.
- Automated analytical data exports to support dashboard development.
- Organized metrics around product growth, operational reliability, user retention, and cost efficiency.
- Published dashboards through Tableau Public.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data processing and automation |
| SQL | Data transformation and analytical queries |
| PostgreSQL | Relational data warehouse |
| SQLite | Initial database prototyping |
| Docker | Containerized infrastructure |
| Docker Compose | Environment configuration |
| Psycopg | Python-to-PostgreSQL connectivity |
| Tableau | Business intelligence and visualization |
| CSV | Analytical data exports |
| Git & GitHub | Version control |

## Engineering Workflow

1. Generate simulated AI product usage data.
2. Store structured datasets in PostgreSQL.
3. Transform raw data into reusable analytical views using SQL.
4. Calculate product, operational, and financial metrics.
5. Export analytical datasets through Python automation.
6. Visualize business performance using Tableau.
7. Publish interactive dashboards through Tableau Public.

## Business Questions

The platform is designed to answer questions such as:

- Which AI models receive the highest request volume?
- How does model latency vary across different AI models?
- Which models contribute the most to infrastructure costs?
- How do user engagement and retention change over time?
- How reliable is the AI product across different models?
- What relationships exist between subscription behavior and product usage?

## Dashboard Gallery

[View all five interactive dashboards on Tableau Public](https://public.tableau.com/app/profile/navyatha.gobinath/viz/AIProductIntelligence/ExecutiveOverview)

### 01 — Executive Overview

A centralized view of nine key performance indicators, including request volume, active users, sessions, success rate, average latency, estimated costs, and token consumption.

![Executive Overview](docs/dashboards/executive-overview.png)

### 02 — Usage Analytics

Daily request volume, active users, session activity, and token consumption across 90 days of simulated product usage.

![Usage Analytics](docs/dashboards/usage-analytics.png)

### 03 — Model Performance Analytics

Comparative analysis of request volume, response latency, success rates, and estimated costs across five AI models.

![Model Performance Analytics](docs/dashboards/model-performance.png)

### 04 — Cost and Financial Analytics

Analysis of daily infrastructure costs, provider-level spending, average cost per request, and cost per million tokens.

![Cost and Financial Analytics](docs/dashboards/cost-analytics.png)

### 05 — User Engagement and Retention

Analysis of monthly user retention, daily active users, subscription distribution, and cohort retention patterns.

![User Engagement and Retention](docs/dashboards/user-engagement.png)

## Engineering Highlights

- Separation of raw data storage, analytical transformations, and visualization layers.
- Reusable SQL views that centralize business metric definitions.
- Containerized database infrastructure for reproducibility.
- Automated data exports that reduce manual reporting workflows.
- Relational data modeling for multidimensional product analysis.
- Verification of all 13 analytical views against the running PostgreSQL database.
- Publicly accessible business intelligence dashboards.

## Future Improvements

- Incremental ETL pipelines
- Apache Airflow for workflow orchestration
- dbt for modular SQL transformations
- Automated data quality validation
- Cloud-based data warehouse deployment
- Scheduled dashboard refreshes
- Real-time event ingestion

## Author

**Navyatha Gobinath**

Data Engineering | Texas A&M University

Interested in data infrastructure, software engineering, cloud computing, and artificial intelligence.

[GitHub](https://github.com/gsnavyatha) · [Tableau Public](https://public.tableau.com/app/profile/navyatha.gobinath)
