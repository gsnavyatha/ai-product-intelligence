
import csv
from pathlib import Path
from collections import Counter
from decimal import Decimal

DATA_FILE = (
    Path(__file__).resolve().parent
    / "data"
    / "raw"
    / "ai_requests.csv"
)

request_ids = set()
user_ids = set()
models = Counter()
tiers = Counter()
errors = Counter()

total_requests = 0
successful_requests = 0
total_tokens = 0
total_cost = Decimal("0")
invalid_records = 0
duplicate_records = 0

with DATA_FILE.open(newline="") as file:
    reader = csv.DictReader(file)

    for row in reader:
        total_requests += 1

        request_id = row["request_id"]
        user_id = row["user_id"]

        if request_id in request_ids:
            duplicate_records += 1

        request_ids.add(request_id)
        user_ids.add(user_id)

        models[row["model_name"]] += 1
        tiers[row["subscription_tier"]] += 1

        input_tokens = int(row["input_tokens"])
        output_tokens = int(row["output_tokens"])
        cost = Decimal(row["cost_usd"])
        latency = Decimal(row["latency_ms"])

        if (
            input_tokens < 0
            or output_tokens < 0
            or cost < 0
            or latency < 0
            or not request_id
            or not user_id
            or row["success"] not in ("true", "false")
            or (
                row["success"] == "true"
                and row["error_category"]
            )
            or (
                row["success"] == "false"
                and not row["error_category"]
            )
        ):
            invalid_records += 1

        total_tokens += input_tokens + output_tokens
        total_cost += cost

        if row["success"] == "true":
            successful_requests += 1
        else:
            errors[row["error_category"]] += 1

print("=== DATA VALIDATION REPORT ===")
print(f"Total requests: {total_requests:,}")
print(f"Unique requests: {len(request_ids):,}")
print(f"Unique users: {len(user_ids):,}")
print(f"Duplicate records: {duplicate_records}")
print(f"Invalid records: {invalid_records}")
print(f"Total tokens: {total_tokens:,}")
print(f"Total simulated cost: ${total_cost:,.2f}")
print(
    f"Success rate: "
    f"{successful_requests / max(total_requests, 1) * 100:.2f}%"
)

print("\nRequests by model:")
for model, count in models.items():
    print(f"{model}: {count:,}")

print("\nRequests by subscription tier:")
for tier, count in tiers.items():
    print(f"{tier}: {count:,}")

print("\nErrors by category:")
for error, count in errors.items():
    print(f"{error}: {count:,}")

if (
    invalid_records == 0
    and duplicate_records == 0
    and total_requests == 100_000
    and len(user_ids) == 5_000
    and len(models) == 5
):
    print("\nVALIDATION PASSED")
else:
    print("\nVALIDATION FAILED")
    raise SystemExit(1)

