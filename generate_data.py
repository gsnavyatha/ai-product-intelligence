
import csv
import random
from datetime import datetime, timedelta, timezone
from pathlib import Path

random.seed(42)

NUM_REQUESTS = 100_000
NUM_USERS = 5_000
NUM_DAYS = 90

OUTPUT_FILE = (
    Path(__file__).resolve().parent
    / "data"
    / "raw"
    / "ai_requests.csv"
)

MODELS = [
    ("gpt-4o", "OpenAI", 2.50, 10.00),
    ("gpt-4o-mini", "OpenAI", 0.15, 0.60),
    ("claude-sonnet", "Anthropic", 3.00, 15.00),
    ("gemini-flash", "Google", 0.10, 0.40),
    ("llama-3", "Meta", 0.20, 0.20),
]

TIERS = ["Free", "Pro", "Enterprise"]

ERRORS = [
    "timeout",
    "rate_limit",
    "server_error",
    "invalid_request",
]

FIELDS = [
    "request_id",
    "user_id",
    "session_id",
    "model_name",
    "provider",
    "request_timestamp",
    "subscription_tier",
    "input_tokens",
    "output_tokens",
    "cost_usd",
    "latency_ms",
    "success",
    "error_category",
]


def generate_data():
    OUTPUT_FILE.parent.mkdir(
        parents=True, exist_ok=True
    )

    end_date = datetime(
        2026, 12, 15, tzinfo=timezone.utc
    )
    start_date = end_date - timedelta(days=NUM_DAYS)

    user_tiers = {
        user_id: random.choices(
            TIERS, weights=[70, 25, 5], k=1
        )[0]
        for user_id in range(1, NUM_USERS + 1)
    }

    user_ids = list(range(1, NUM_USERS + 1))
    user_ids += random.choices(
        user_ids, k=NUM_REQUESTS - NUM_USERS
    )
    random.shuffle(user_ids)

    with OUTPUT_FILE.open("w", newline="") as file:
        writer = csv.DictWriter(
            file, fieldnames=FIELDS
        )
        writer.writeheader()

        for request_id, user_id in enumerate(
            user_ids, start=1
        ):
            model, provider, input_rate, output_rate = (
                random.choice(MODELS)
            )

            timestamp = start_date + timedelta(
                seconds=random.randrange(
                    NUM_DAYS * 86400
                )
            )

            input_tokens = random.randint(50, 4000)
            success = random.random() < 0.97

            output_tokens = (
                random.randint(20, 2000)
                if success else 0
            )

            cost = (
                input_tokens * input_rate
                + output_tokens * output_rate
            ) / 1_000_000

            latency = max(
                50,
                random.gauss(800, 250)
                + output_tokens * 0.5
            )

            writer.writerow({
                "request_id": request_id,
                "user_id": user_id,
                "session_id": (
                    f"{user_id}-{timestamp:%Y%m%d}"
                ),
                "model_name": model,
                "provider": provider,
                "request_timestamp": timestamp.isoformat(),
                "subscription_tier": user_tiers[user_id],
                "input_tokens": input_tokens,
                "output_tokens": output_tokens,
                "cost_usd": f"{cost:.6f}",
                "latency_ms": f"{latency:.3f}",
                "success": str(success).lower(),
                "error_category": (
                    "" if success
                    else random.choice(ERRORS)
                ),
            })

    print("Data generation completed!")
    print(f"Total requests: {NUM_REQUESTS:,}")
    print(f"Total users: {NUM_USERS:,}")
    print(f"Historical period: {NUM_DAYS} days")
    print(f"Output file: {OUTPUT_FILE}")


if __name__ == "__main__":
    generate_data()

