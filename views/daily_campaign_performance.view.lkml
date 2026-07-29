view: daily_campaign_performance {
  sql_table_name: side_quest_marketing.daily_campaign_performance ;;

  # A boring key is a gift to every exciting dashboard built on top of it.
  dimension: daily_campaign_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: CONCAT(CAST(${TABLE}.date AS STRING), '|', ${TABLE}.campaign_id) ;;
    description: "Composite primary key enforcing one row per campaign per date."
  }

  dimension_group: event {
    label: "Performance Date"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    datatype: date
    convert_tz: no
    sql: ${TABLE}.date ;;
  }

  dimension: campaign_id {
    hidden: yes
    type: string
    sql: ${TABLE}.campaign_id ;;
  }

  # These raw values stay hidden. Business users get the additive measures
  # below instead of accidentally grouping by a daily metric.
  dimension: impressions_value {
    hidden: yes
    type: number
    sql: ${TABLE}.impressions ;;
  }

  dimension: clicks_value {
    hidden: yes
    type: number
    sql: ${TABLE}.clicks ;;
  }

  dimension: spend_value {
    hidden: yes
    type: number
    sql: ${TABLE}.spend ;;
  }

  dimension: orders_value {
    hidden: yes
    type: number
    sql: ${TABLE}.attributed_orders ;;
  }

  dimension: revenue_value {
    hidden: yes
    type: number
    sql: ${TABLE}.attributed_revenue ;;
  }

  dimension: new_customers_value {
    hidden: yes
    type: number
    sql: ${TABLE}.new_customers ;;
  }

  dimension: units_sold_value {
    hidden: yes
    type: number
    sql: ${TABLE}.units_sold ;;
  }

  dimension: cogs_value {
    hidden: yes
    type: number
    sql: ${TABLE}.cost_of_goods_sold ;;
  }

  dimension: budget_available_value {
    hidden: yes
    type: number
    sql: ${TABLE}.budget_available ;;
  }

  dimension: target_revenue_value {
    hidden: yes
    type: number
    sql: ${TABLE}.target_revenue ;;
  }

  measure: row_count {
    hidden: yes
    type: count
  }

  measure: impressions {
    group_label: "Traffic"
    type: sum
    sql: ${impressions_value} ;;
    value_format_name: decimal_0
    drill_fields: [event_date, campaigns.campaign_detail*]
  }

  measure: clicks {
    group_label: "Traffic"
    type: sum
    sql: ${clicks_value} ;;
    value_format_name: decimal_0
    drill_fields: [event_date, campaigns.campaign_detail*]
  }

  # Ratios are rebuilt from totals. Averaging daily ratios gives tiny campaigns
  # the same vote as large ones, which is rarely the answer anyone intended.
  measure: click_through_rate {
    label: "CTR"
    group_label: "Efficiency"
    type: number
    sql: ${clicks} / NULLIF(${impressions}, 0) ;;
    value_format_name: percent_2
    description: "Clicks divided by impressions."
  }

  measure: spend {
    group_label: "Financial"
    type: sum
    sql: ${spend_value} ;;
    value_format_name: usd
    drill_fields: [event_date, campaigns.campaign_detail*]
  }

  measure: average_cpc {
    label: "Avg. CPC"
    group_label: "Efficiency"
    type: number
    sql: ${spend} / NULLIF(${clicks}, 0) ;;
    value_format_name: usd_0
    description: "Ad spend divided by clicks."
  }

  measure: average_cpm {
    label: "Avg. CPM"
    group_label: "Efficiency"
    type: number
    sql: 1000 * ${spend} / NULLIF(${impressions}, 0) ;;
    value_format_name: usd_0
    description: "Ad spend per one thousand impressions."
  }

  measure: attributed_orders {
    group_label: "Commerce"
    type: sum
    sql: ${orders_value} ;;
    value_format_name: decimal_0
    drill_fields: [event_date, campaigns.campaign_detail*]
  }

  measure: attributed_revenue {
    group_label: "Commerce"
    type: sum
    sql: ${revenue_value} ;;
    value_format_name: usd
    drill_fields: [event_date, campaigns.campaign_detail*]
  }

  measure: conversion_rate {
    group_label: "Efficiency"
    type: number
    sql: ${attributed_orders} / NULLIF(${clicks}, 0) ;;
    value_format_name: percent_2
    description: "Attributed orders divided by clicks."
  }

  measure: cost_per_order {
    label: "Cost per Order"
    group_label: "Efficiency"
    type: number
    sql: ${spend} / NULLIF(${attributed_orders}, 0) ;;
    value_format_name: usd
  }

  measure: return_on_ad_spend {
    label: "ROAS"
    group_label: "Efficiency"
    type: number
    sql: ${attributed_revenue} / NULLIF(${spend}, 0) ;;
    value_format: "0.00x"
    description: "Attributed revenue divided by ad spend."
  }

  measure: average_order_value {
    label: "AOV"
    group_label: "Commerce"
    type: number
    sql: ${attributed_revenue} / NULLIF(${attributed_orders}, 0) ;;
    value_format_name: usd
  }

  measure: new_customers {
    group_label: "Commerce"
    type: sum
    sql: ${new_customers_value} ;;
    value_format_name: decimal_0
  }

  measure: new_customer_rate {
    group_label: "Efficiency"
    type: number
    sql: ${new_customers} / NULLIF(${attributed_orders}, 0) ;;
    value_format_name: percent_1
  }

  measure: units_sold {
    group_label: "Commerce"
    type: sum
    sql: ${units_sold_value} ;;
    value_format_name: decimal_0
  }

  measure: cost_of_goods_sold {
    label: "COGS"
    group_label: "Financial"
    type: sum
    sql: ${cogs_value} ;;
    value_format_name: usd
  }

  measure: gross_profit {
    group_label: "Financial"
    type: number
    sql: ${attributed_revenue} - ${cost_of_goods_sold} ;;
    value_format_name: usd
    description: "Attributed revenue less cost of goods sold, before media spend."
  }

  measure: contribution_profit {
    group_label: "Financial"
    type: number
    sql: ${attributed_revenue} - ${cost_of_goods_sold} - ${spend} ;;
    value_format_name: usd
    description: "Attributed revenue less cost of goods sold and media spend. Useful for campaign comparison; not a replacement for the finance P&L."
  }

  measure: contribution_margin {
    group_label: "Efficiency"
    type: number
    sql: ${contribution_profit} / NULLIF(${attributed_revenue}, 0) ;;
    value_format_name: percent_1
  }

  measure: budget_available {
    # This is a daily snapshot in the fact table, not today's budget repeated
    # through a join. That distinction keeps period pacing honest.
    group_label: "Budget"
    type: sum
    sql: ${budget_available_value} ;;
    value_format_name: usd
  }

  measure: budget_utilization {
    group_label: "Budget"
    type: number
    sql: ${spend} / NULLIF(${budget_available}, 0) ;;
    value_format_name: percent_1
  }

  measure: target_revenue {
    hidden: yes
    type: sum
    sql: ${target_revenue_value} ;;
  }

  measure: roas_target_attainment {
    label: "ROAS Target Attainment"
    group_label: "Efficiency"
    type: number
    sql: ${attributed_revenue} / NULLIF(${target_revenue}, 0) ;;
    value_format_name: percent_1
    description: "Actual attributed revenue divided by spend-weighted target revenue."
  }
}
