# Paid Media Pulse

A small but sturdy Looker project for **Side Quest Supply Co.**, a fictional outdoor retailer with a better name than `demo_account_01`. It models Google Ads delivery alongside attributed e-commerce outcomes, then turns the result into an executive dashboard.

Built by [Ruben](https://github.com/rubenatello) (yeah, I just referred to myself in the third person online, almost inception like) as a portfolio-sized example: small enough to explain without hand-waving, but complete enough to show grain, joins, reusable metrics, tests, and a dashboard that someone might actually open on a Monday morning.

> The shop is fictional. The numbers are made up. The modeling choices are very much on purpose.

There is no customer information, credentials, real Google Ads export, or employer data anywhere in the repository.

![Static preview of the Paid Media Pulse dashboard](docs/dashboard_preview.svg)

_Static repository preview using the included 120-day CSV. The Looker version is interactive and includes campaign/date filters and drill paths._

The campaign taxonomy stays close to what an actual paid-media team might use, with a little room for names such as **Campfire Season** and **Still Thinking?** Analytics can have a pulse without becoming a circus.

## Pick your trail

This project has two short companion guides because the same model should make sense on both sides of the meeting:

- [For the techies](docs/for-the-techies.md) — stack, grain, methodology, code-reading order, query lifecycle, validation, and production questions.
- [For the business pros](docs/for-the-business-pros.md) — KPI interpretation, a five-minute operating routine, decision prompts, ownership, and practical caveats.

They meet in the middle with a translation table from technical modeling choices to operational impact. That bridge is the actual portfolio piece.

## What I wanted to show

- A clear daily campaign grain and an explicit primary key
- A small star schema with a declared `many_to_one` join
- Reusable business metrics for traffic, acquisition, revenue, margin, and budget pacing
- Safe ratio measures using aggregate-on-aggregate calculations and zero-denominator protection
- Drill fields, field descriptions, labels, groups, and interactive dashboard filters
- LookML data tests for uniqueness, nonnegative financials, and valid funnel ordering
- A partitioned and clustered BigQuery seed dataset that can be created in one run
- Dependency-free CSV generation and validation for reproducible offline review

## Dashboard questions

The included **Paid Media Pulse** dashboard answers:

1. How much did we spend, and how much attributed revenue and contribution profit did it generate?
2. Are ROAS, cost per order, and conversion rate healthy?
3. Which channels and campaigns drive the most revenue?
4. How are spend and revenue trending?
5. Are campaigns pacing to budget and meeting their ROAS targets?

## End-to-end data flow and semantic value

```mermaid
flowchart LR
    A[Fake Google Ads and<br/>e-commerce assumptions] --> B[BigQuery seed and<br/>row-level transformation]
    B --> C[(Campaign dimension)]
    B --> D[(Daily campaign fact)]
    C --> E[LookML semantic layer<br/>grain + joins + KPIs + tests]
    D --> E
    E --> F[Explore and dashboard]
    F --> G[Consistent metrics<br/>safer joins + self-service]
```

The semantic layer begins after warehouse transformation and before consumption. It converts physical columns into governed business definitions without copying the underlying data. See [How the LookML semantic layer works](docs/how_it_works.md) for the complete schematic, annotated code examples, query lifecycle, and the business value of semantics.

## Project structure

```text
.
|-- manifest.lkml
|-- paid_media.model.lkml
|-- views/
|   |-- campaigns.view.lkml
|   `-- daily_campaign_performance.view.lkml
|-- dashboards/
|   `-- paid_media_pulse.dashboard.lookml
|-- docs/
|   |-- dashboard_preview.svg
|   |-- for-the-business-pros.md
|   |-- for-the-techies.md
|   `-- how_it_works.md
|-- sql/
|   `-- build_demo_dataset.sql
|-- scripts/
|   |-- make_sample_data.py
|   |-- check_project.py
|   `-- check_sample_data.py
|-- requirements-dev.txt
`-- data/
    |-- campaigns.csv
    `-- daily_performance.csv
```

## Data model

```mermaid
erDiagram
    CAMPAIGNS ||--o{ DAILY_CAMPAIGN_PERFORMANCE : "campaign_id"
    CAMPAIGNS {
        string campaign_id PK
        string campaign_name
        string channel
        string campaign_type
        string funnel_stage
        numeric daily_budget
        numeric target_roas
    }
    DAILY_CAMPAIGN_PERFORMANCE {
        date date PK
        string campaign_id PK, FK
        integer impressions
        integer clicks
        numeric spend
        integer attributed_orders
        numeric attributed_revenue
        integer new_customers
        integer units_sold
        numeric cost_of_goods_sold
        numeric budget_available
        numeric target_revenue
    }
```

The fact table grain is exactly **one row per `date` + `campaign_id`**. Campaign attributes live in a separate dimension and join to the fact as `many_to_one`. Budget and target revenue are daily snapshots in the fact so they aggregate correctly across dates without summing a dimension-table value through a join.

## KPI definitions

| KPI | Definition |
|---|---|
| CTR | Clicks / impressions |
| Avg. CPC | Spend / clicks |
| Avg. CPM | Spend / impressions x 1,000 |
| Conversion rate | Attributed orders / clicks |
| Cost per order | Spend / attributed orders |
| ROAS | Attributed revenue / spend |
| AOV | Attributed revenue / attributed orders |
| Gross profit | Attributed revenue - COGS |
| Contribution profit | Attributed revenue - COGS - ad spend |
| Budget utilization | Spend / available budget |
| ROAS target attainment | Attributed revenue / spend-weighted target revenue |

These are intentionally transparent definitions. In a real implementation, attribution window, conversion source, currency handling, refunds, and COGS logic should be agreed with marketing and finance stakeholders.

## Quick start: load the demo data into BigQuery

### Prerequisites

- A Google Cloud project with permission to create a BigQuery dataset and tables
- A Looker instance with a BigQuery connection
- Looker `develop` access for installation and validation

### 1. Create the dataset

Open the BigQuery SQL editor in the same GCP project used by the Looker connection. Run the complete contents of:

[`sql/build_demo_dataset.sql`](sql/build_demo_dataset.sql)

The script creates:

- `side_quest_marketing.campaigns`
- `side_quest_marketing.daily_campaign_performance`

It generates the latest 18 months of repeatable, slightly messy-looking performance data. The fact table is partitioned by `date` and clustered by `campaign_id`. The final two queries are warehouse checks and should each return zero rows.

The script creates the dataset in the BigQuery `US` multi-region. If the Looker connection uses another processing location, change the schema `location` option before running it and keep both tables in the same location.

If the connection uses a different BigQuery project, either run the script in that project or fully qualify the table names in both view files as ``project.dataset.table``.

### 2. Configure the Looker connection and model

The model currently expects this connection name:

```lookml
connection: "bigquery_marketing_demo"
```

Either create/assign a Looker BigQuery connection with that name or change the `connection:` declaration near the top of [`paid_media.model.lkml`](paid_media.model.lkml) to the connection already available on the instance.

In **Admin > LookML Projects**, ensure the `paid_media` model is allowed to use that connection. Connection configuration is instance-specific and is intentionally not stored in Git.

### 3. Add the repository to Looker

1. In Looker, enter **Development Mode**.
2. Go to **Develop > Projects** and create a blank LookML project, or open an existing project created for this demo.
3. Configure the project Git repository to point to this repository. If remote Git is unavailable, create the same folders in the Looker IDE and copy the project files.
4. Keep the model filename `paid_media.model.lkml` so its model name remains `paid_media`; otherwise update the dashboard's `model:` references.
5. Save the files and run **Validate LookML** in the IDE.
6. Open the Project Health panel and run the LookML data tests.

No commit, deployment, or production change is required to preview the work in Development Mode.

### 4. View the dashboard

While in Development Mode:

1. Open [`dashboards/paid_media_pulse.dashboard.lookml`](dashboards/paid_media_pulse.dashboard.lookml).
2. Select the file-actions menu and choose **View Dashboard**.
3. Use **Performance Date**, **Channel**, **Campaign**, and **Funnel Stage** filters.
4. Select a tile value to drill to its date and campaign detail.

After an authorized production deployment, users with model access and the `see_lookml_dashboards` permission can find it under **Folders > LookML Dashboards > Paid Media Pulse**.

## How an employer can review it

### Without a Looker login

A reviewer can inspect this README, the model and view files, the dashboard definition, the BigQuery generator, and the included CSV samples directly in the repository. Start with:

- [`paid_media.model.lkml`](paid_media.model.lkml) for Explore logic, join cardinality, and tests
- [`views/daily_campaign_performance.view.lkml`](views/daily_campaign_performance.view.lkml) for business metrics
- [`dashboards/paid_media_pulse.dashboard.lookml`](dashboards/paid_media_pulse.dashboard.lookml) for the dashboard experience
- [`docs/dashboard_preview.svg`](docs/dashboard_preview.svg) for a static dashboard preview
- [`docs/how_it_works.md`](docs/how_it_works.md) for the end-to-end architecture and an explanation of every LookML layer
- [`docs/for-the-techies.md`](docs/for-the-techies.md) for the engineering and analytics perspective
- [`docs/for-the-business-pros.md`](docs/for-the-business-pros.md) for the operational and decision-making perspective
- [`data/daily_performance.csv`](data/daily_performance.csv) for representative output data

LookML itself is rendered by Looker, so a fully interactive dashboard requires access to a Looker instance.

### With a Looker login

Use the Development Mode steps above and share the authenticated dashboard URL. The reviewer needs access to the `paid_media` model. If a public or signed embed is considered, it should be enabled only through the organization's approved Looker sharing policy—even though this demo uses synthetic data.

## Suggested Explore walkthrough

Open **Explore > Google Ads Performance** and try these short analyses:

1. **Daily trend:** Performance Date > Date, Attributed Revenue, Spend, ROAS.
2. **Campaign scorecard:** Campaign Name, Channel, Spend, Attributed Revenue, ROAS, Contribution Profit.
3. **Funnel health:** Channel, Impressions, Clicks, CTR, Attributed Orders, Conversion Rate.
4. **Budget pacing:** Campaign Name, Spend, Budget Available, Budget Utilization, ROAS Target Attainment.

Each core measure exposes useful drill fields so a reviewer can move from an aggregate KPI to daily campaign context.

## Regenerate and validate the CSV preview

The included CSV is a portable preview, not the source queried by Looker. It covers 120 days ending on the generation date.

```powershell
python scripts/make_sample_data.py --days 120
python scripts/check_sample_data.py
```

For a reproducible cutoff:

```powershell
python scripts/make_sample_data.py --end-date 2026-07-29 --days 120
python scripts/check_sample_data.py
```

The validator checks required columns, dimension key uniqueness, fact-table grain, referential integrity, funnel ordering, new-customer bounds, and nonnegative financial values.

An optional offline parser check verifies LookML syntax, dashboard field references, and BigQuery script syntax:

```powershell
python -m pip install -r requirements-dev.txt
python scripts/check_project.py
```

This is a fast preflight check, not a replacement for Looker's compiler.

## Validation in Looker

Offline checks cannot fully compile LookML because compilation depends on the target Looker instance, its model configuration, connection, dialect, and permissions. Before sharing a live dashboard:

1. Run **Validate LookML**.
2. Run both model data tests.
3. Open the Explore and run a small query.
4. Open every dashboard tile for the default 90-day filter.
5. Confirm the BigQuery connection uses Standard SQL and the intended billing project.

The included tests cover:

- Unique `date + campaign_id` grain
- Clicks no greater than impressions
- Attributed orders no greater than clicks
- Nonnegative spend and revenue

## Design notes and production extensions

This repository stays deliberately small enough to discuss in an interview. A production version would likely add:

- Separate ad group, keyword/search-term, product, customer, and order models
- Currency normalization and account time-zone handling
- Google Ads conversion-action mapping and an explicit attribution-window policy
- Refund/cancellation adjustments and finance-owned margin logic
- Incremental ingestion, freshness monitoring, and source-to-target reconciliation
- Row-level access controls if multiple brands or agencies share the model
- Aggregate tables or PDTs only after query history shows a performance need

## Official Looker references

- [Types of files in a LookML project](https://cloud.google.com/looker/docs/lookml-project-files)
- [LookML terms and concepts](https://cloud.google.com/looker/docs/lookml-terms-and-concepts)
- [Building LookML dashboards](https://cloud.google.com/looker/docs/building-lookml-dashboards)
- [Testing LookML models](https://cloud.google.com/looker/docs/reference/param-model-test)
- [Working with joins in LookML](https://cloud.google.com/looker/docs/working-with-joins)
