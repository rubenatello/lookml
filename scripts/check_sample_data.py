"""Sanity-check the demo CSVs. Made-up data can still have real bugs."""

from __future__ import annotations

import argparse
import csv
import sys
from collections import Counter
from decimal import Decimal, InvalidOperation
from pathlib import Path


REQUIRED_FACT_COLUMNS = {
    "date", "campaign_id", "impressions", "clicks", "spend",
    "attributed_orders", "attributed_revenue", "new_customers",
    "units_sold", "cost_of_goods_sold", "budget_available", "target_revenue",
}


def fail(message: str) -> None:
    print(f"FAIL: {message}")
    raise SystemExit(1)


def check(data_dir: Path) -> None:
    campaign_path = data_dir / "campaigns.csv"
    fact_path = data_dir / "daily_performance.csv"
    if not campaign_path.is_file() or not fact_path.is_file():
        fail(f"expected both CSV files under {data_dir}")

    with campaign_path.open(newline="", encoding="utf-8") as handle:
        campaigns = list(csv.DictReader(handle))
    campaign_ids = [row["campaign_id"] for row in campaigns]
    if not campaign_ids or len(campaign_ids) != len(set(campaign_ids)):
        fail("campaign_id must be populated and unique in campaigns.csv")

    with fact_path.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        missing = REQUIRED_FACT_COLUMNS - set(reader.fieldnames or [])
        if missing:
            fail(f"fact sample is missing columns: {sorted(missing)}")
        facts = list(reader)

    if not facts:
        fail("fact sample has no rows")

    keys = [(row["date"], row["campaign_id"]) for row in facts]
    duplicates = [key for key, count in Counter(keys).items() if count > 1]
    if duplicates:
        fail(f"duplicate daily campaign keys found, for example {duplicates[0]}")

    unknown_ids = sorted({row["campaign_id"] for row in facts} - set(campaign_ids))
    if unknown_ids:
        fail(f"fact rows reference unknown campaigns: {unknown_ids}")

    total_spend = Decimal("0")
    total_revenue = Decimal("0")
    for number, row in enumerate(facts, start=2):
        try:
            impressions = int(row["impressions"])
            clicks = int(row["clicks"])
            orders = int(row["attributed_orders"])
            new_customers = int(row["new_customers"])
            spend = Decimal(row["spend"])
            revenue = Decimal(row["attributed_revenue"])
            cogs = Decimal(row["cost_of_goods_sold"])
        except (ValueError, InvalidOperation) as error:
            fail(f"invalid numeric value at fact CSV row {number}: {error}")
        if not (0 <= orders <= clicks <= impressions):
            fail(f"invalid funnel ordering at fact CSV row {number}")
        if not (0 <= new_customers <= orders):
            fail(f"new customers exceed orders at fact CSV row {number}")
        if min(spend, revenue, cogs) < 0:
            fail(f"negative financial value at fact CSV row {number}")
        total_spend += spend
        total_revenue += revenue

    roas = total_revenue / total_spend if total_spend else Decimal("0")
    print(f"PASS: {len(campaigns)} campaigns, {len(facts)} daily rows")
    print(f"PASS: spend=${total_spend:,.2f}, revenue=${total_revenue:,.2f}, ROAS={roas:.2f}x")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--data-dir", type=Path, default=Path(__file__).resolve().parents[1] / "data")
    args = parser.parse_args()
    try:
        check(args.data_dir)
    except KeyboardInterrupt:
        sys.exit(130)
