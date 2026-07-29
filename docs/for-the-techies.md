# For the techies

_A trail map for anyone who asks “what’s the grain?” before admiring the chart colors._

## The short version

Paid Media Pulse is a small BigQuery + LookML project built around a campaign-day fact table and a campaign dimension. BigQuery handles storage and row-level transformation. LookML owns the analytical contract: grain, joins, measures, formatting, drills, and tests. Looker turns that contract into an Explore and an 11-tile dashboard.

There is no mystery-meat SQL hiding inside dashboard tiles. The dashboard asks for semantic fields; Looker compiles the SQL.

## Stack at a glance

| Layer | Choice | Job in this project |
|---|---|---|
| Warehouse | BigQuery Standard SQL | Builds and stores the campaign dimension and partitioned daily fact table. |
| Semantic layer | LookML | Declares grain, join cardinality, reusable KPIs, labels, drill paths, and data tests. |
| Consumption | Looker Explore + LookML dashboard | Supports governed self-service and the Paid Media Pulse dashboard. |
| Demo-data tooling | Python standard library | Produces deterministic CSVs that reviewers can inspect without BigQuery. |
| Offline checks | Python, `lkml`, PyYAML, `sqlglot` | Checks sample data, parses LookML/YAML, resolves dashboard fields, and parses BigQuery SQL. |
| Version control | Git + GitHub | Makes metric logic, tests, documentation, and dashboard changes reviewable. |

## Architecture in one pass

```mermaid
flowchart LR
    A[Demo assumptions] --> B[BigQuery build script]
    B --> C[(campaigns)]
    B --> D[(daily_campaign_performance)]
    C --> E[LookML model + views]
    D --> E
    E --> F[Explore]
    E --> G[Paid Media Pulse]
    H[LookML data tests] --> E
    I[Offline checks] --> B
    I --> E
```

The handoff between BigQuery and LookML is deliberate. SQL creates physical rows; LookML gives those rows shared meaning.

## Modeling choices worth noticing

### The grain is explicit

The fact table is one row per `date + campaign_id`. LookML exposes a hidden composite primary key and tests its uniqueness. Boring keys are a feature.

### The join has a declared relationship

The Explore starts from daily performance and left-joins `campaigns` as `many_to_one`. The left join keeps unmatched spend visible, while the relationship documents the expected cardinality and helps protect aggregates.

### Additive facts and ratios are separate

Raw numeric columns stay hidden. Users receive additive measures such as Spend, Revenue, Clicks, and Orders. Ratios are then built from those totals:

```text
ROAS = SUM(revenue) / NULLIF(SUM(spend), 0)
```

That avoids averaging daily ratios—a quiet little foot-gun that gives low-volume rows too much influence.

### Budget is a daily snapshot

The current campaign budget is descriptive dimension data. `budget_available` is also stored on the daily fact so a 30-day query has a valid 30-day denominator. This is a grain decision, not merely a convenient extra column.

### No PDT was added just to look impressive

The data is already at dashboard-friendly grain, and BigQuery can scan it cheaply. A PDT or aggregate table should answer a measured performance problem, not decorate a portfolio.

## Read the code in this order

1. [`sql/build_demo_dataset.sql`](../sql/build_demo_dataset.sql) — physical schema, deterministic data generation, partitioning, clustering, and warehouse checks.
2. [`paid_media.model.lkml`](../paid_media.model.lkml) — connection, includes, Explore, join relationship, and LookML tests.
3. [`views/campaigns.view.lkml`](../views/campaigns.view.lkml) — campaign dimensions and target context.
4. [`views/daily_campaign_performance.view.lkml`](../views/daily_campaign_performance.view.lkml) — base facts and calculated business measures.
5. [`dashboards/paid_media_pulse.dashboard.lookml`](../dashboards/paid_media_pulse.dashboard.lookml) — filters, field selections, visual types, and layout.
6. [`docs/how_it_works.md`](how_it_works.md) — annotated walkthrough from dashboard request to compiled SQL.

## What happens when someone clicks Run

1. The user selects semantic fields in the Explore or opens a dashboard tile.
2. The model resolves the base view and any required joins.
3. Measures expand into aggregate SQL expressions.
4. Dashboard filters bind to modeled fields such as `daily_campaign_performance.event_date`.
5. Looker compiles BigQuery SQL and sends it through the configured connection.
6. Results return with LookML labels, formats, and drill behavior.

The important bit: the dashboard, Explore, and future Looks reuse the same definitions instead of carrying their own versions of ROAS.

## Tests and guardrails

The project checks two different things:

- **Repository checks:** syntax, dashboard references, SQL parsing, CSV schema, uniqueness, referential integrity, and funnel ordering.
- **LookML data tests:** actual Explore queries that verify the campaign-day key and basic funnel/financial rules on the connected warehouse.

Run the offline checks with:

```powershell
python -m pip install -r requirements-dev.txt
python scripts/check_sample_data.py
python scripts/check_project.py
```

The Looker IDE remains the final compiler because connection, model permissions, and dialect settings live on the instance.

## Questions I would settle before production

- Which Google Ads conversion actions count as orders?
- What attribution window and attribution model are approved?
- Which system owns revenue, refunds, and cancellations?
- How should currency and account time zones be normalized?
- Is COGS available at order-item grain, and who approves the margin definition?
- Do budgets need slowly changing history rather than daily ingestion snapshots?
- What freshness and source-to-target reconciliation SLAs are required?
- Will multiple brands or agencies require row-level access controls?

Those are not edge cases. They are where a tidy demo becomes an operational data product.

## The technical-to-business translation

| Technical choice | Operational effect |
|---|---|
| Declared campaign-day grain | Daily pacing totals behave predictably. |
| `many_to_one` campaign join | Campaign labels do not multiply spend or orders. |
| Ratio of aggregate measures | Executive ROAS is properly weighted. |
| Daily budget snapshot | Period budget utilization has a defensible denominator. |
| Hidden base fields | Users are guided toward approved calculations. |
| Data tests | Broken keys or impossible funnels surface before trust erodes. |
| Git history | KPI-definition changes can be reviewed and explained. |

That translation is the point of the project: solid modeling choices should produce calmer business conversations.

Prefer the operating questions to the query plan? Take the other trail: [For the business pros](for-the-business-pros.md).
