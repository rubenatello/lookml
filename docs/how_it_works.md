# How the LookML semantic layer works

## The 30-second version

The BigQuery tables record **what happened**: impressions, clicks, spend, orders, revenue, and campaign attributes. LookML defines **what those facts mean and how they may be combined**. Looker then uses that semantic contract to generate SQL for Explores and dashboard tiles. Put less formally: the warehouse has the numbers; LookML keeps everyone from inventing a new ROAS formula before lunch.

The useful split is:

- BigQuery stores and transforms row-level data.
- LookML defines trusted joins, reusable business metrics, labels, formatting, drill paths, and tests.
- Looker gives users a governed self-service interface over those definitions.

## End-to-end schematic

```mermaid
flowchart LR
    subgraph Sources[1. Sources]
        G[Fake Google Ads<br/>campaign configuration]
        C[Fake e-commerce<br/>conversion assumptions]
        R[Future production sources:<br/>Google Ads API + order system]
    end

    subgraph Warehouse[2. BigQuery storage and transformation]
        S[Deterministic seed SQL]
        D[(campaigns<br/>one row per campaign)]
        F[(daily_campaign_performance<br/>one row per date + campaign)]
        Q[Warehouse quality checks]
        P[Date partitioning and<br/>campaign clustering]
    end

    subgraph Semantics[3. LookML semantic layer]
        M[Model and Explore<br/>connection + join contract]
        V[Views<br/>dimensions + measures]
        K[Trusted KPI definitions<br/>ROAS, CTR, CPA, margin]
        T[Semantic tests<br/>grain + funnel integrity]
        X[User experience metadata<br/>labels + groups + drills + formats]
    end

    subgraph Consumption[4. Governed consumption]
        E[Looker Explore<br/>ad hoc self-service]
        B[LookML dashboard<br/>11 reusable tiles]
    end

    subgraph Value[5. Business value]
        O[One definition<br/>for every KPI]
        J[Safer joins and<br/>fewer fanout errors]
        A[Faster analysis<br/>with less hand-written SQL]
        H[Auditable, tested,<br/>version-controlled logic]
    end

    G --> S
    C --> S
    R -. replaces demo generator in production .-> D
    R -. replaces demo generator in production .-> F
    S --> D
    S --> F
    F --> Q
    D --> Q
    F --> P
    D --> M
    F --> M
    M --> V
    V --> K
    V --> X
    M --> T
    K --> E
    X --> E
    T --> E
    E --> B
    E --> O
    E --> J
    B --> A
    T --> H
```

The semantic layer begins at step 3. It does not copy or mutate the warehouse data. It is a version-controlled contract that Looker uses when compiling each user request into SQL.

## A quick tour of the files

| File | Responsibility | Why it matters |
|---|---|---|
| [`manifest.lkml`](../manifest.lkml) | Names the LookML project. | Gives Looker a valid project-level manifest and a stable project identity. |
| [`paid_media.model.lkml`](../paid_media.model.lkml) | Selects the database connection, includes project files, exposes the Explore, declares the join, and defines data tests. | This is the contract connecting physical tables into one safe analytical surface. |
| [`views/campaigns.view.lkml`](../views/campaigns.view.lkml) | Describes campaign attributes such as name, channel, funnel stage, budget, and target ROAS. | Converts warehouse columns into understandable, documented business dimensions. |
| [`views/daily_campaign_performance.view.lkml`](../views/daily_campaign_performance.view.lkml) | Declares the fact-table grain and defines additive metrics and calculated KPIs. | Centralizes metric logic so dashboards and users receive the same answer. |
| [`dashboards/paid_media_pulse.dashboard.lookml`](../dashboards/paid_media_pulse.dashboard.lookml) | Defines filters, queries, visualizations, and layout for 11 tiles. | Makes the governed semantic definitions immediately consumable by decision-makers. |
| [`sql/build_demo_dataset.sql`](../sql/build_demo_dataset.sql) | Creates the physical demo tables and synthetic rows. | Keeps data generation upstream of LookML and makes the demo reproducible. |

## How the model controls joins

The Explore begins from the daily performance fact and joins one campaign record to many daily fact records:

```lookml
explore: daily_campaign_performance {
  join: campaigns {
    type: left_outer
    sql_on: ${daily_campaign_performance.campaign_id} = ${campaigns.campaign_id} ;;
    relationship: many_to_one
  }
}
```

The `many_to_one` declaration is semantic information. A SQL join condition alone says which values match; the relationship tells Looker the expected cardinality and helps it protect aggregate calculations. The left join also preserves fact rows if a campaign attribute is temporarily missing, making data-quality gaps visible instead of silently removing performance.

## How the project declares grain

The fact table has one row per campaign per day. LookML makes that explicit with a composite primary key:

```lookml
dimension: daily_campaign_key {
  primary_key: yes
  hidden: yes
  type: string
  sql: CONCAT(CAST(${TABLE}.date AS STRING), '|', ${TABLE}.campaign_id) ;;
}
```

This key is hidden because it is modeling metadata rather than a field most business users need. Declaring grain is essential: all additive measures and join relationships depend on knowing what one row represents.

## How reusable measures work

Raw numeric columns are modeled as hidden dimensions and then aggregated into named measures:

```lookml
dimension: spend_value {
  hidden: yes
  type: number
  sql: ${TABLE}.spend ;;
}

measure: spend {
  group_label: "Financial"
  type: sum
  sql: ${spend_value} ;;
  value_format_name: usd
}
```

Users select **Spend** rather than deciding which column to sum or how to format it. If the organization later changes the source column or currency logic, the model can be updated once instead of changing every dashboard and query.

## Why ROAS is modeled as a ratio of totals

```lookml
measure: return_on_ad_spend {
  label: "ROAS"
  type: number
  sql: ${attributed_revenue} / NULLIF(${spend}, 0) ;;
  value_format: "0.00x"
}
```

This produces:

```text
SUM(attributed_revenue) / NULLIF(SUM(spend), 0)
```

It intentionally does **not** average daily or campaign-level ROAS values. Averaging ratios would give a low-spend campaign the same weight as a high-spend campaign and can materially distort the result. `NULLIF` prevents division-by-zero errors.

The same aggregate-on-aggregate pattern is used for CTR, CPC, CPM, conversion rate, cost per order, AOV, margin, budget utilization, and target attainment.

## Why budget is stored as a daily fact snapshot

The campaign dimension contains the current descriptive budget, but `budget_available` is also written to every campaign-day fact row. This is intentional:

- A campaign dimension describes the current campaign configuration.
- A daily snapshot represents the budget that was available on that specific date.
- Summing daily snapshots across a date range produces a valid period budget denominator.

Summing the current dimension value across joined fact rows would mix physical grain with current-state metadata and could produce misleading budget calculations.

## How dashboard filters reach every query

The dashboard defines a reusable filter:

```yaml
- name: performance_date
  title: "Performance Date"
  type: date_filter
  default_value: "90 days"
```

Each tile listens to the relevant semantic field:

```yaml
listen:
  performance_date: daily_campaign_performance.event_date
  channel: campaigns.channel
  campaign: campaigns.campaign_name
  funnel_stage: campaigns.funnel_stage
```

The dashboard does not contain duplicate SQL. It specifies semantic fields, and Looker compiles the appropriate query for each tile.

## How one dashboard request becomes SQL

If a user selects **Channel**, **Attributed Revenue**, **Spend**, and **ROAS** for the last 90 days, the request flows like this:

1. The Explore resolves `campaigns.channel` through the declared join.
2. The view resolves revenue and spend to their physical fact columns.
3. The ROAS measure reuses those two aggregate measures.
4. The dashboard or Explore date filter binds to `daily_campaign_performance.event_date`.
5. Looker compiles and runs SQL conceptually similar to:

```sql
SELECT
  campaigns.channel,
  SUM(facts.attributed_revenue) AS attributed_revenue,
  SUM(facts.spend) AS spend,
  SUM(facts.attributed_revenue) / NULLIF(SUM(facts.spend), 0) AS roas
FROM side_quest_marketing.daily_campaign_performance AS facts
LEFT JOIN side_quest_marketing.campaigns AS campaigns
  ON facts.campaign_id = campaigns.campaign_id
WHERE facts.date >= DATE_SUB(CURRENT_DATE(), INTERVAL 90 DAY)
GROUP BY 1;
```

The SQL above is illustrative; exact compiled SQL is generated by the connected Looker instance and its BigQuery dialect settings.

## What the semantic tests protect

Two model tests run real Explore queries:

- `daily_campaign_key_is_unique` confirms the declared primary key matches the physical data.
- `funnel_metrics_are_valid` confirms clicks do not exceed impressions, orders do not exceed clicks, and financial metrics are nonnegative.

These checks are useful because syntax validation alone cannot prove that a join key is unique or that incoming values obey business expectations.

## Why bother with semantics?

### Consistency

ROAS, contribution profit, cost per order, and every other KPI are defined once. A dashboard tile, scheduled report, and ad hoc Explore all inherit the same formula.

### Trustworthy aggregation

Grain, primary keys, and join cardinality are explicit. This reduces double counting and makes modeling assumptions reviewable.

### Self-service with guardrails

Users work with names such as **Attributed Revenue** and **Contribution Profit**, not warehouse columns or copied SQL. They can filter and drill without rebuilding business logic.

### Faster change management

A definition change is made in version-controlled LookML, reviewed once, validated, and then reused everywhere that references the field.

### Discoverability

Labels, descriptions, field groups, number formats, and drill sets turn a table schema into a usable analytical catalog.

### Testability and auditability

The model, dashboard, KPI formulas, and tests live together in Git. Reviewers can trace a displayed number from the dashboard field back to the semantic definition and physical source column.

## What LookML doesn't solve by itself

- It does not ingest Google Ads or order data.
- It does not prove that ad attribution is causal or that a chosen attribution window is correct.
- It does not replace warehouse reconciliation, freshness checks, or source monitoring.
- It does not create user access automatically; model permissions and the BigQuery connection remain Looker administration responsibilities.
- It does not make an ambiguous metric correct. Stakeholders still need to agree on business definitions.

## The interview version

> I modeled a campaign-day fact table and a campaign dimension in BigQuery, then used LookML to declare grain, a many-to-one join, reusable aggregate measures, safe ratio metrics, drill paths, and data tests. The dashboard consumes semantic fields rather than embedding SQL. That gives users consistent KPI definitions and self-service analysis while keeping the logic version-controlled, testable, and auditable.

## Glossary

| Term | Meaning in this project |
|---|---|
| Project | The complete version-controlled collection of LookML and dashboard files. |
| Model | Selects the connection and defines available Explores, joins, and tests. |
| Explore | The governed starting point users query in Looker. |
| View | A semantic description of one table or derived table. |
| Dimension | A field used to group, label, or filter results. |
| Measure | A reusable aggregate or calculation evaluated at query time. |
| Semantic layer | The shared contract containing grain, relationships, metrics, metadata, and tests. |
| LookML dashboard | A version-controlled dashboard whose tiles query modeled fields. |
| Data test | An assertion evaluated against the result of a Looker Explore query. |
