"""Make the repo's demo CSVs. The numbers wander; the output does not."""

from __future__ import annotations

import argparse
import csv
import hashlib
import math
from datetime import date, timedelta
from pathlib import Path


CAMPAIGNS = [
    ("cmp_brand_search", "US | Search | Brand", "Paid Search", "Search", "Conversion", 500.0, 8.0, 9000, 0.095, 0.85, 0.070, 92.0, 0.43),
    ("cmp_nonbrand_search", "US | Search | Trail Gear", "Paid Search", "Search", "Prospecting", 1000.0, 4.0, 13000, 0.042, 1.65, 0.038, 105.0, 0.46),
    ("cmp_pmax_shopping", "US | PMax | Everyday Adventure", "Performance Max", "Performance Max", "Full Funnel", 1600.0, 5.2, 24000, 0.028, 1.20, 0.052, 118.0, 0.48),
    ("cmp_youtube_prospecting", "US | YouTube | Take the Scenic Route", "YouTube", "Video", "Awareness", 750.0, 1.5, 70000, 0.006, 0.55, 0.012, 94.0, 0.44),
    ("cmp_display_retargeting", "US | Display | Still Thinking?", "Display", "Display", "Retargeting", 600.0, 3.5, 45000, 0.009, 0.78, 0.045, 108.0, 0.45),
    ("cmp_demand_gen", "US | Demand Gen | New Trail Buddies", "Demand Gen", "Demand Gen", "Prospecting", 650.0, 2.4, 32000, 0.014, 0.90, 0.025, 100.0, 0.44),
    ("cmp_pmax_seasonal", "US | PMax | Campfire Season", "Performance Max", "Performance Max", "Seasonal", 1800.0, 5.0, 16000, 0.035, 1.35, 0.060, 125.0, 0.50),
    ("cmp_competitor_search", "US | Search | Competitors", "Paid Search", "Search", "Conquest", 650.0, 2.2, 9000, 0.025, 2.10, 0.025, 110.0, 0.47),
]


def noise(key: str, low: float, high: float) -> float:
    """Return stable pseudo-randomness so reruns do not churn the CSV diff."""
    digest = hashlib.sha256(key.encode("utf-8")).digest()
    fraction = int.from_bytes(digest[:8], "big") / (2**64 - 1)
    return low + (high - low) * fraction


def write_demo_files(end_date: date, days: int, output_dir: Path) -> None:
    output_dir.mkdir(parents=True, exist_ok=True)
    start_date = end_date - timedelta(days=days - 1)

    with (output_dir / "campaigns.csv").open("w", newline="", encoding="utf-8") as handle:
        writer = csv.writer(handle)
        writer.writerow(["campaign_id", "campaign_name", "account_name", "channel", "campaign_type", "funnel_stage", "geo_target", "status", "start_date", "daily_budget", "target_roas"])
        for campaign in CAMPAIGNS:
            campaign_id, name, channel, campaign_type, funnel_stage, budget, target, *_ = campaign
            writer.writerow([campaign_id, name, "Side Quest Supply Co. | US", channel, campaign_type, funnel_stage, "United States", "Enabled", "2024-01-01", f"{budget:.2f}", f"{target:.1f}"])

    fieldnames = ["date", "campaign_id", "impressions", "clicks", "spend", "attributed_orders", "attributed_revenue", "new_customers", "units_sold", "cost_of_goods_sold", "budget_available", "target_revenue"]
    with (output_dir / "daily_performance.csv").open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        for day_offset in range(days):
            metric_date = start_date + timedelta(days=day_offset)
            seasonality = 1 + 0.10 * math.sin(2 * math.pi * metric_date.timetuple().tm_yday / 365)
            weekday_factor = 0.88 if metric_date.weekday() >= 5 else 1.04
            for campaign in CAMPAIGNS:
                campaign_id, _, _, _, _, budget, target, base_impressions, ctr, cpc, cvr, aov, cogs_rate = campaign
                key = f"{campaign_id}|{metric_date.isoformat()}"
                impressions = round(base_impressions * seasonality * weekday_factor * noise(key + "|imp", 0.90, 1.10))
                clicks = min(impressions, round(impressions * ctr * noise(key + "|clk", 0.90, 1.10)))
                spend = round(clicks * cpc * noise(key + "|cpc", 0.92, 1.08), 2)
                orders = min(clicks, round(clicks * cvr * noise(key + "|cvr", 0.86, 1.14)))
                revenue = round(orders * aov * noise(key + "|aov", 0.90, 1.10), 2)
                new_customers = round(orders * noise(key + "|new", 0.38, 0.58))
                units_sold = round(orders * noise(key + "|units", 1.15, 1.70))
                writer.writerow({
                    "date": metric_date.isoformat(), "campaign_id": campaign_id,
                    "impressions": impressions, "clicks": clicks, "spend": f"{spend:.2f}",
                    "attributed_orders": orders, "attributed_revenue": f"{revenue:.2f}",
                    "new_customers": new_customers, "units_sold": units_sold,
                    "cost_of_goods_sold": f"{revenue * cogs_rate:.2f}",
                    "budget_available": f"{budget:.2f}", "target_revenue": f"{spend * target:.2f}",
                })


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--end-date", type=date.fromisoformat, default=date.today())
    parser.add_argument("--days", type=int, default=120)
    parser.add_argument("--output-dir", type=Path, default=Path(__file__).resolve().parents[1] / "data")
    args = parser.parse_args()
    if args.days < 1:
        parser.error("--days must be at least 1")
    write_demo_files(args.end_date, args.days, args.output_dir)
