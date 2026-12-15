#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Mon Nov 23 15:49:35 2026

@author: gsnavyatha
"""

import sqlite3
from pathlib import Path

# Find the database
project_folder = Path(__file__).resolve().parent
db_path = project_folder / "data" / "ai_product.db"

connection = sqlite3.connect(db_path)
cursor = connection.cursor()

# Add sample AI interactions
sample_data = [
    (1, 101, 1, 0, 500, 0.010),
    (2, 102, 0, 1, 800, 0.016),
    (3, 101, 1, 0, 300, 0.006),
    (4, 103, 1, 0, 600, 0.012),
    (5, 102, 0, 1, 900, 0.018)
]

cursor.executemany("""
INSERT OR REPLACE INTO ai_interactions
(interaction_id, user_id, accepted, regenerated, tokens_used, cost_usd)
VALUES (?, ?, ?, ?, ?, ?)
""", sample_data)


connection.commit()

# Calculate business KPIs
cursor.execute("""
SELECT
    COUNT(*) AS total_interactions,
    COUNT(DISTINCT user_id) AS unique_users,
    SUM(accepted) AS accepted_responses,
    ROUND(AVG(accepted) * 100, 2) AS acceptance_rate,
    ROUND(AVG(regenerated) * 100, 2) AS regeneration_rate,
    SUM(tokens_used) AS total_tokens,
    ROUND(SUM(cost_usd), 4) AS total_cost,
    ROUND(AVG(cost_usd), 4) AS average_cost
FROM ai_interactions;
""")

results = cursor.fetchone()

print("\n--- AI Product Intelligence KPIs ---")
print("Total interactions:", results[0])
print("Unique users:", results[1])
print("Accepted responses:", results[2])
print("Acceptance rate:", results[3], "%")
print("Regeneration rate:", results[4], "%")
print("Total tokens:", results[5])
print("Total cost: $", results[6])
print("Average cost: $", results[7])

connection.close()