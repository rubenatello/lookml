-- BigQuery Standard SQL
-- Run this entire script in the project used by your Looker connection.
-- The shop is fictional. The grain and guardrails are not.

CREATE SCHEMA IF NOT EXISTS `side_quest_marketing`
OPTIONS (
  description = 'Demo Google Ads and commerce data for Side Quest Supply Co.',
  location = 'US'
);

CREATE OR REPLACE TABLE `side_quest_marketing.campaigns` AS
SELECT *
FROM UNNEST([
  STRUCT('cmp_brand_search' AS campaign_id, 'US | Search | Brand' AS campaign_name, 'Side Quest Supply Co. | US' AS account_name, 'Paid Search' AS channel, 'Search' AS campaign_type, 'Conversion' AS funnel_stage, 'United States' AS geo_target, 'Enabled' AS status, DATE '2024-01-01' AS start_date, 500.00 AS daily_budget, 8.0 AS target_roas, 9000 AS base_impressions, 0.095 AS base_ctr, 0.85 AS base_cpc, 0.070 AS base_cvr, 92.00 AS base_aov, 0.43 AS cogs_rate),
  STRUCT('cmp_nonbrand_search', 'US | Search | Trail Gear', 'Side Quest Supply Co. | US', 'Paid Search', 'Search', 'Prospecting', 'United States', 'Enabled', DATE '2024-01-01', 1000.00, 4.0, 13000, 0.042, 1.65, 0.038, 105.00, 0.46),
  STRUCT('cmp_pmax_shopping', 'US | PMax | Everyday Adventure', 'Side Quest Supply Co. | US', 'Performance Max', 'Performance Max', 'Full Funnel', 'United States', 'Enabled', DATE '2024-01-01', 1600.00, 5.2, 24000, 0.028, 1.20, 0.052, 118.00, 0.48),
  STRUCT('cmp_youtube_prospecting', 'US | YouTube | Take the Scenic Route', 'Side Quest Supply Co. | US', 'YouTube', 'Video', 'Awareness', 'United States', 'Enabled', DATE '2024-02-01', 750.00, 1.5, 70000, 0.006, 0.55, 0.012, 94.00, 0.44),
  STRUCT('cmp_display_retargeting', 'US | Display | Still Thinking?', 'Side Quest Supply Co. | US', 'Display', 'Display', 'Retargeting', 'United States', 'Enabled', DATE '2024-02-01', 600.00, 3.5, 45000, 0.009, 0.78, 0.045, 108.00, 0.45),
  STRUCT('cmp_demand_gen', 'US | Demand Gen | New Trail Buddies', 'Side Quest Supply Co. | US', 'Demand Gen', 'Demand Gen', 'Prospecting', 'United States', 'Enabled', DATE '2024-03-01', 650.00, 2.4, 32000, 0.014, 0.90, 0.025, 100.00, 0.44),
  STRUCT('cmp_pmax_seasonal', 'US | PMax | Campfire Season', 'Side Quest Supply Co. | US', 'Performance Max', 'Performance Max', 'Seasonal', 'United States', 'Enabled', DATE '2024-03-01', 1800.00, 5.0, 16000, 0.035, 1.35, 0.060, 125.00, 0.50),
  STRUCT('cmp_competitor_search', 'US | Search | Competitors', 'Side Quest Supply Co. | US', 'Paid Search', 'Search', 'Conquest', 'United States', 'Enabled', DATE '2024-03-01', 650.00, 2.2, 9000, 0.025, 2.10, 0.025, 110.00, 0.47)
]);

CREATE OR REPLACE TABLE `side_quest_marketing.daily_campaign_performance`
PARTITION BY date
CLUSTER BY campaign_id AS
WITH date_spine AS (
  SELECT metric_date
  FROM UNNEST(
    GENERATE_DATE_ARRAY(DATE_SUB(CURRENT_DATE(), INTERVAL 17 MONTH), CURRENT_DATE())
  ) AS metric_date
),
seeded AS (
  -- Stable hash-based noise makes the sample feel lived-in while keeping
  -- reruns deterministic (and Git diffs pleasantly quiet).
  SELECT
    d.metric_date AS date,
    c.*,
    0.90 + 0.20 * SAFE_DIVIDE(ABS(MOD(FARM_FINGERPRINT(CONCAT(c.campaign_id, CAST(d.metric_date AS STRING), 'imp')), 1001)), 1000) AS impression_noise,
    0.90 + 0.20 * SAFE_DIVIDE(ABS(MOD(FARM_FINGERPRINT(CONCAT(c.campaign_id, CAST(d.metric_date AS STRING), 'clk')), 1001)), 1000) AS click_noise,
    0.92 + 0.16 * SAFE_DIVIDE(ABS(MOD(FARM_FINGERPRINT(CONCAT(c.campaign_id, CAST(d.metric_date AS STRING), 'cpc')), 1001)), 1000) AS cpc_noise,
    0.86 + 0.28 * SAFE_DIVIDE(ABS(MOD(FARM_FINGERPRINT(CONCAT(c.campaign_id, CAST(d.metric_date AS STRING), 'cvr')), 1001)), 1000) AS conversion_noise,
    0.90 + 0.20 * SAFE_DIVIDE(ABS(MOD(FARM_FINGERPRINT(CONCAT(c.campaign_id, CAST(d.metric_date AS STRING), 'aov')), 1001)), 1000) AS aov_noise
  FROM date_spine d
  CROSS JOIN `side_quest_marketing.campaigns` c
  WHERE d.metric_date >= c.start_date
),
traffic AS (
  SELECT
    *,
    CAST(ROUND(
      base_impressions
      * impression_noise
      * (1 + 0.10 * SIN(2 * ACOS(-1) * EXTRACT(DAYOFYEAR FROM date) / 365))
      * IF(EXTRACT(DAYOFWEEK FROM date) IN (1, 7), 0.88, 1.04)
    ) AS INT64) AS impressions
  FROM seeded
),
engagement AS (
  SELECT
    *,
    LEAST(impressions, CAST(ROUND(impressions * base_ctr * click_noise) AS INT64)) AS clicks
  FROM traffic
),
commerce AS (
  SELECT
    *,
    ROUND(clicks * base_cpc * cpc_noise, 2) AS spend,
    LEAST(clicks, CAST(ROUND(clicks * base_cvr * conversion_noise) AS INT64)) AS attributed_orders
  FROM engagement
),
economics AS (
  SELECT
    *,
    ROUND(attributed_orders * base_aov * aov_noise, 2) AS attributed_revenue
  FROM commerce
)
SELECT
  date,
  campaign_id,
  impressions,
  clicks,
  spend,
  attributed_orders,
  attributed_revenue,
  CAST(ROUND(attributed_orders * (0.38 + 0.20 * SAFE_DIVIDE(ABS(MOD(FARM_FINGERPRINT(CONCAT(campaign_id, CAST(date AS STRING), 'new')), 1001)), 1000))) AS INT64) AS new_customers,
  CAST(ROUND(attributed_orders * (1.15 + 0.55 * SAFE_DIVIDE(ABS(MOD(FARM_FINGERPRINT(CONCAT(campaign_id, CAST(date AS STRING), 'units')), 1001)), 1000))) AS INT64) AS units_sold,
  ROUND(attributed_revenue * cogs_rate, 2) AS cost_of_goods_sold,
  daily_budget AS budget_available,
  ROUND(spend * target_roas, 2) AS target_revenue
FROM economics;

-- Lightweight warehouse checks. Each query should return zero rows.
SELECT date, campaign_id, COUNT(*) AS duplicate_rows
FROM `side_quest_marketing.daily_campaign_performance`
GROUP BY 1, 2
HAVING COUNT(*) > 1;

SELECT *
FROM `side_quest_marketing.daily_campaign_performance`
WHERE clicks > impressions
   OR attributed_orders > clicks
   OR spend < 0
   OR attributed_revenue < 0;
