"""Give the project a quick offline once-over before Looker gets final say.

This catches common repository errors, but the target Looker IDE remains the
authoritative validator because compilation depends on its model and connection.
"""

from __future__ import annotations

import re
from pathlib import Path

try:
    import lkml
    import sqlglot
    import yaml
except ImportError as error:
    raise SystemExit(
        "Install development dependencies first: "
        "python -m pip install -r requirements-dev.txt"
    ) from error


ROOT = Path(__file__).resolve().parents[1]


def parsed_lookml(path: Path) -> dict:
    with path.open(encoding="utf-8") as handle:
        return lkml.load(handle)


def view_fields(view: dict) -> set[str]:
    fields = {
        item["name"]
        for collection in ("dimensions", "measures", "filters", "parameters")
        for item in view.get(collection, [])
    }
    for group in view.get("dimension_groups", []):
        fields.update(f"{group['name']}_{timeframe}" for timeframe in group.get("timeframes", []))
    return fields


def main() -> None:
    manifest_path = ROOT / "manifest.lkml"
    model_path = ROOT / "paid_media.model.lkml"
    view_paths = sorted((ROOT / "views").glob("*.view.lkml"))
    dashboard_paths = sorted((ROOT / "dashboards").glob("*.dashboard.lookml"))

    manifest = parsed_lookml(manifest_path)
    model = parsed_lookml(model_path)
    if manifest.get("project_name") != "side_quest_paid_media":
        raise SystemExit("manifest project_name is missing or unexpected")

    views: dict[str, set[str]] = {}
    for path in view_paths:
        parsed = parsed_lookml(path)
        for view in parsed.get("views", []):
            name = view["name"]
            if name in views:
                raise SystemExit(f"duplicate view name: {name}")
            views[name] = view_fields(view)

    explores = {item["name"] for item in model.get("explores", [])}
    if "daily_campaign_performance" not in explores:
        raise SystemExit("expected daily_campaign_performance Explore")

    missing_references: set[str] = set()
    for path in dashboard_paths:
        with path.open(encoding="utf-8") as handle:
            dashboards = yaml.safe_load(handle)
        if not isinstance(dashboards, list):
            raise SystemExit(f"{path.name} must contain a YAML list of dashboards")
        for dashboard in dashboards:
            if dashboard.get("dashboard") == "paid_media_pulse" and len(dashboard.get("elements", [])) < 6:
                raise SystemExit("portfolio dashboard is missing expected elements")
            for element in dashboard.get("elements", []):
                if element.get("explore") not in explores:
                    raise SystemExit(f"unknown Explore in dashboard element {element.get('name')}")
                candidates = []
                candidates.extend(element.get("dimensions", []))
                candidates.extend(element.get("measures", []))
                candidates.extend((element.get("listen") or {}).values())
                for field in candidates:
                    match = re.fullmatch(r"([a-z0-9_]+)\.([a-z0-9_]+)", str(field))
                    if not match or match.group(1) not in views or match.group(2) not in views[match.group(1)]:
                        missing_references.add(str(field))
            for dashboard_filter in dashboard.get("filters", []):
                field = dashboard_filter.get("field")
                if field:
                    view_name, field_name = field.split(".", 1)
                    if view_name not in views or field_name not in views[view_name]:
                        missing_references.add(field)

    if missing_references:
        raise SystemExit(f"unresolved dashboard fields: {sorted(missing_references)}")

    sql_path = ROOT / "sql" / "build_demo_dataset.sql"
    statements = sqlglot.parse(sql_path.read_text(encoding="utf-8"), read="bigquery")
    if len(statements) != 5:
        raise SystemExit(f"expected 5 BigQuery statements, parsed {len(statements)}")

    print(f"PASS: parsed {len(view_paths) + 2} LookML files and {len(dashboard_paths)} dashboard file")
    print(f"PASS: resolved {sum(len(fields) for fields in views.values())} modeled fields across {len(views)} views")
    print(f"PASS: parsed {len(statements)} BigQuery statements")


if __name__ == "__main__":
    main()
