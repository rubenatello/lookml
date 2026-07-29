# Connection names belong to the Looker instance, so this is the one line most
# people will need to change after cloning the project.
connection: "bigquery_marketing_demo"

include: "/views/*.view.lkml"
include: "/dashboards/*.dashboard.lookml"

explore: daily_campaign_performance {
  label: "Google Ads Performance"
  description: "Daily Google Ads delivery and attributed e-commerce outcomes. One row per campaign per day."

  join: campaigns {
    # Left join on purpose: missing campaign metadata should be visible as a
    # data-quality gap, not quietly remove spend from the Explore.
    type: left_outer
    sql_on: ${daily_campaign_performance.campaign_id} = ${campaigns.campaign_id} ;;
    relationship: many_to_one
  }
}

# The model claims one row per campaign-day. This makes the database prove it.
test: daily_campaign_key_is_unique {
  explore_source: daily_campaign_performance {
    column: daily_campaign_key {}
    column: row_count {}
    sorts: [daily_campaign_performance.row_count: desc]
    limit: 1
  }

  assert: one_row_per_campaign_per_day {
    expression: ${daily_campaign_performance.row_count} = 1 ;;
  }
}

test: funnel_metrics_are_valid {
  explore_source: daily_campaign_performance {
    column: daily_campaign_key {}
    column: impressions_value {}
    column: clicks_value {}
    column: orders_value {}
    column: spend_value {}
    column: revenue_value {}
    limit: 5000
  }

  assert: clicks_do_not_exceed_impressions {
    expression: ${daily_campaign_performance.clicks_value} <= ${daily_campaign_performance.impressions_value} ;;
  }

  assert: orders_do_not_exceed_clicks {
    expression: ${daily_campaign_performance.orders_value} <= ${daily_campaign_performance.clicks_value} ;;
  }

  assert: financial_metrics_are_nonnegative {
    expression: ${daily_campaign_performance.spend_value} >= 0 AND ${daily_campaign_performance.revenue_value} >= 0 ;;
  }
}
