#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Created on Mon Nov 23 13:51:45 2026

@author: gsnavyatha
"""


import sqlite3
from pathlib import Path

# Locate your project folder
project_folder = Path(__file__).resolve().parent

# Create the data folder if needed
data_folder = project_folder / "data"
data_folder.mkdir(exist_ok=True)

# Create the database
connection = sqlite3.connect(data_folder / "ai_product.db")
cursor = connection.cursor()

# Create the AI interactions table
cursor.execute("""
CREATE TABLE IF NOT EXISTS ai_interactions (
    interaction_id INTEGER PRIMARY KEY,
    user_id INTEGER,
    accepted INTEGER,
    regenerated INTEGER,
    tokens_used INTEGER,
    cost_usd REAL
)
""")

connection.commit()
connection.close()

print("AI Product Intelligence database created!")



print("Project folder:", project_folder)
print("Database location:", data_folder / "ai_product.db")
print("Database exists:", (data_folder / "ai_product.db").exists())