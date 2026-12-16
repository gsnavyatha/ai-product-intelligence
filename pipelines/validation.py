from datetime import datetime
from decimal import Decimal


REQUIRED_FIELDS = [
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
]


def validate_record(record):
    for field in REQUIRED_FIELDS:
        if not record.get(field, "").strip():
            raise ValueError(f"Missing field: {field}")

    request_id = int(record["request_id"])
    user_id = int(record["user_id"])

    input_tokens = int(record["input_tokens"])
    output_tokens = int(record["output_tokens"])

    cost_usd = Decimal(record["cost_usd"])
    latency_ms = Decimal(record["latency_ms"])

    if request_id <= 0 or user_id <= 0:
        raise ValueError("Invalid ID")

    if input_tokens < 0 or output_tokens < 0:
        raise ValueError("Negative token count")

    if not cost_usd.is_finite() or cost_usd < 0:
        raise ValueError("Invalid cost")

    if not latency_ms.is_finite() or latency_ms < 0:
        raise ValueError("Invalid latency")

    timestamp = datetime.fromisoformat(
        record["request_timestamp"]
    )

    if timestamp.utcoffset() is None:
        raise ValueError("Missing timestamp timezone")

    success_value = record["success"].strip().lower()

    if success_value not in ("true", "false"):
        raise ValueError("Invalid success value")

    success = success_value == "true"

    tier = record["subscription_tier"]

    if tier not in ("Free", "Pro", "Enterprise"):
        raise ValueError("Invalid subscription tier")

    error_category = (
        record.get("error_category") or ""
    ).strip() or None

    if success and error_category:
        raise ValueError("Successful request contains an error")

    if not success and not error_category:
        raise ValueError("Failed request missing error category")

    return (
        request_id,
        user_id,
        record["session_id"],
        record["model_name"],
        record["provider"],
        timestamp,
        tier,
        input_tokens,
        output_tokens,
        cost_usd,
        latency_ms,
        success,
        error_category,
    )
