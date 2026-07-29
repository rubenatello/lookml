view: campaigns {
  sql_table_name: side_quest_marketing.campaigns ;;

  dimension: campaign_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.campaign_id ;;
    description: "Stable campaign identifier from the ad platform."
  }

  dimension: campaign_name {
    type: string
    sql: ${TABLE}.campaign_name ;;
  }

  dimension: account_name {
    type: string
    sql: ${TABLE}.account_name ;;
  }

  dimension: channel {
    type: string
    sql: ${TABLE}.channel ;;
    description: "Normalized marketing channel used for cross-campaign reporting."
  }

  dimension: campaign_type {
    type: string
    sql: ${TABLE}.campaign_type ;;
  }

  dimension: funnel_stage {
    type: string
    sql: ${TABLE}.funnel_stage ;;
  }

  dimension: geo_target {
    type: string
    sql: ${TABLE}.geo_target ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
  }

  dimension_group: start {
    type: time
    timeframes: [date, month, year]
    datatype: date
    sql: ${TABLE}.start_date ;;
  }

  dimension: daily_budget {
    type: number
    sql: ${TABLE}.daily_budget ;;
    value_format_name: usd
    description: "Illustrative daily media budget."
  }

  dimension: target_roas {
    # A target is context, not a score. The fact view handles weighted target
    # attainment across dates and campaigns.
    type: number
    sql: ${TABLE}.target_roas ;;
    value_format: "0.0x"
    description: "Illustrative revenue-to-ad-spend target for this campaign."
  }

  set: campaign_detail {
    fields: [campaign_id, campaign_name, channel, campaign_type, funnel_stage, geo_target, status, daily_budget, target_roas]
  }
}
