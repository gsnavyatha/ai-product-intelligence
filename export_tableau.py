import csv
from pathlib import Path
from psycopg import sql
from pipelines.db_connection import get_connection

PROJECT_DIR = Path(__file__).resolve().parent
EXPORT_DIR = PROJECT_DIR / "tableau" / "exports"

VIEWS = [
    "v_overview",
    "v_daily_usage",
    "v_daily_trends",
    "v_model_performance",
    "v_subscription_analytics",
    "v_error_analysis",
    "v_user_engagement",
    "v_cohort_retention",
    "v_daily_cost_trends",
    "v_model_cost_analysis",
    "v_model_rankings",
    "v_monthly_growth",
    "v_monthly_retention",
]


def export_view(connection, view_name):
    filename = view_name.removeprefix("v_") + ".csv"
    output_path = EXPORT_DIR / filename
    temp_path = output_path.with_suffix(".tmp")

    with connection.cursor() as cursor:
        query = sql.SQL("SELECT * FROM {}.{}").format(
            sql.Identifier("analytics"),
            sql.Identifier(view_name)
        )

        cursor.execute(query)

        columns = [column.name for column in cursor.description]
        rows = cursor.fetchall()

        if output_path.exists():
            with output_path.open("r", encoding="utf-8-sig") as file:
                existing_columns = next(csv.reader(file), [])

            if existing_columns != columns:
                raise ValueError(f"Column mismatch: {filename}")

        with temp_path.open("w", newline="", encoding="utf-8") as file:
            writer = csv.writer(file)
            writer.writerow(columns)
            writer.writerows(rows)

        temp_path.replace(output_path)

    print(f"Exported {filename}: {len(rows):,} rows")


def main():
    EXPORT_DIR.mkdir(parents=True, exist_ok=True)

    print("Starting Tableau export pipeline...")

    with get_connection() as connection:
        for view_name in VIEWS:
            export_view(connection, view_name)

    print("\nAll 13 analytics views exported successfully!")


if __name__ == "__main__":
    main()
