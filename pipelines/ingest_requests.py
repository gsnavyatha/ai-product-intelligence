import csv
import time
from decimal import InvalidOperation
from pathlib import Path

from pipelines.db_connection import get_connection
from pipelines.validation import validate_record


PROJECT_ROOT = Path(__file__).resolve().parents[1]

SOURCE_FILE = PROJECT_ROOT / "data/raw/ai_requests.csv"
REJECTED_FILE = PROJECT_ROOT / "data/raw/rejected_requests.csv"

BATCH_SIZE = 1000

INSERT_QUERY = """
INSERT INTO staging.ai_requests (
    request_id,
    user_id,
    session_id,
    model_name,
    provider,
    request_timestamp,
    subscription_tier,
    input_tokens,
    output_tokens,
    cost_usd,
    latency_ms,
    success,
    error_category
)
VALUES (
    %s, %s, %s, %s, %s, %s, %s,
    %s, %s, %s, %s, %s, %s
)
ON CONFLICT (request_id) DO NOTHING;
"""


def ingest_requests():
    start_time = time.perf_counter()

    total_records = 0
    valid_records = 0
    rejected_records = 0
    inserted_records = 0

    batch = []

    with (
        get_connection() as conn,
        SOURCE_FILE.open(newline="", encoding="utf-8") as source,
        REJECTED_FILE.open("w", newline="", encoding="utf-8") as rejected
    ):
        reader = csv.DictReader(source)

        rejected_writer = csv.writer(rejected)
        rejected_writer.writerow([
            "row_number",
            "request_id",
            "reason"
        ])

        with conn.cursor() as cursor:

            for record in reader:
                total_records += 1

                try:
                    if None in record or any(
                        value is None for value in record.values()
                    ):
                        raise ValueError("Malformed CSV row")

                    validated = validate_record(record)

                except (ValueError, TypeError, InvalidOperation) as error:
                    rejected_records += 1

                    rejected_writer.writerow([
                        reader.line_num,
                        record.get("request_id"),
                        str(error)
                    ])

                    continue

                valid_records += 1
                batch.append(validated)

                if len(batch) >= BATCH_SIZE:
                    cursor.executemany(INSERT_QUERY, batch)

                    inserted_records += cursor.rowcount
                    batch.clear()

                if total_records % 10000 == 0:
                    print(f"Processed {total_records:,} records")

            if batch:
                cursor.executemany(INSERT_QUERY, batch)
                inserted_records += cursor.rowcount

        conn.commit()

    elapsed = time.perf_counter() - start_time
    duplicates = valid_records - inserted_records

    print("\nINGESTION COMPLETED")
    print("-" * 40)
    print(f"Total records: {total_records:,}")
    print(f"Valid records: {valid_records:,}")
    print(f"Rejected records: {rejected_records:,}")
    print(f"Inserted records: {inserted_records:,}")
    print(f"Duplicates skipped: {duplicates:,}")
    print(f"Execution time: {elapsed:.2f} seconds")
    print(f"Throughput: {total_records / elapsed:,.2f} records/sec")


if __name__ == "__main__":
    ingest_requests()
