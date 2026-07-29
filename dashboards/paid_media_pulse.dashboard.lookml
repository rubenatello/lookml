- dashboard: paid_media_pulse
  title: "Paid Media Pulse"
  description: "A practical pulse check on Google Ads delivery, attributed commerce, profitability, and targets for Side Quest Supply Co."
  layout: newspaper

  filters:
  - name: performance_date
    title: "Performance Date"
    type: date_filter
    default_value: "90 days"

  - name: channel
    title: "Channel"
    type: field_filter
    model: paid_media
    explore: daily_campaign_performance
    field: campaigns.channel
    allow_multiple_values: true
    required: false

  - name: campaign
    title: "Campaign"
    type: field_filter
    model: paid_media
    explore: daily_campaign_performance
    field: campaigns.campaign_name
    allow_multiple_values: true
    required: false

  - name: funnel_stage
    title: "Funnel Stage"
    type: field_filter
    model: paid_media
    explore: daily_campaign_performance
    field: campaigns.funnel_stage
    allow_multiple_values: true
    required: false

  elements:
  # First row: money in, money out, efficiency, volume, acquisition cost, and
  # contribution. Enough for a quick pulse check before anyone starts drilling.
  - name: attributed_revenue
    title: "Attributed Revenue"
    type: single_value
    model: paid_media
    explore: daily_campaign_performance
    measures: [daily_campaign_performance.attributed_revenue]
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    note:
      text: "Demo e-commerce revenue attributed to Google Ads."
      display: hover
    row: 0
    col: 0
    width: 4
    height: 3

  - name: ad_spend
    title: "Ad Spend"
    type: single_value
    model: paid_media
    explore: daily_campaign_performance
    measures: [daily_campaign_performance.spend]
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    row: 0
    col: 4
    width: 4
    height: 3

  - name: return_on_ad_spend
    title: "ROAS"
    type: single_value
    model: paid_media
    explore: daily_campaign_performance
    measures: [daily_campaign_performance.return_on_ad_spend]
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    note:
      text: "Attributed revenue divided by ad spend."
      display: hover
    row: 0
    col: 8
    width: 4
    height: 3

  - name: attributed_orders
    title: "Attributed Orders"
    type: single_value
    model: paid_media
    explore: daily_campaign_performance
    measures: [daily_campaign_performance.attributed_orders]
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    row: 0
    col: 12
    width: 4
    height: 3

  - name: cost_per_order
    title: "Cost per Order"
    type: single_value
    model: paid_media
    explore: daily_campaign_performance
    measures: [daily_campaign_performance.cost_per_order]
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    row: 0
    col: 16
    width: 4
    height: 3

  - name: contribution_profit
    title: "Contribution Profit"
    type: single_value
    model: paid_media
    explore: daily_campaign_performance
    measures: [daily_campaign_performance.contribution_profit]
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    note:
      text: "Attributed revenue less COGS and media spend."
      display: hover
    row: 0
    col: 20
    width: 4
    height: 3

  - name: revenue_and_spend_trend
    title: "Revenue and Spend Trend"
    type: looker_line
    model: paid_media
    explore: daily_campaign_performance
    dimensions: [daily_campaign_performance.event_date]
    measures: [daily_campaign_performance.attributed_revenue, daily_campaign_performance.spend]
    sorts: [daily_campaign_performance.event_date]
    limit: 500
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    series_colors:
      daily_campaign_performance.attributed_revenue: "#4285F4"
      daily_campaign_performance.spend: "#5F6368"
    x_axis_gridlines: false
    y_axis_gridlines: true
    show_view_names: false
    row: 3
    col: 0
    width: 16
    height: 7

  - name: channel_mix
    title: "Revenue by Channel"
    type: looker_column
    model: paid_media
    explore: daily_campaign_performance
    dimensions: [campaigns.channel]
    measures: [daily_campaign_performance.attributed_revenue]
    sorts: [daily_campaign_performance.attributed_revenue desc]
    limit: 50
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    series_colors:
      daily_campaign_performance.attributed_revenue: "#34A853"
    show_view_names: false
    row: 3
    col: 16
    width: 8
    height: 7

  - name: campaign_scorecard
    title: "Campaign Scorecard"
    type: looker_grid
    model: paid_media
    explore: daily_campaign_performance
    dimensions: [campaigns.campaign_name, campaigns.channel, campaigns.funnel_stage, campaigns.target_roas]
    measures: [daily_campaign_performance.spend, daily_campaign_performance.attributed_revenue, daily_campaign_performance.return_on_ad_spend, daily_campaign_performance.roas_target_attainment, daily_campaign_performance.conversion_rate, daily_campaign_performance.budget_utilization, daily_campaign_performance.contribution_profit]
    sorts: [daily_campaign_performance.attributed_revenue desc]
    limit: 100
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    show_view_names: false
    show_row_numbers: true
    truncate_column_names: false
    row: 10
    col: 0
    width: 24
    height: 8

  - name: efficiency_by_channel
    title: "Channel Efficiency"
    type: looker_bar
    model: paid_media
    explore: daily_campaign_performance
    dimensions: [campaigns.channel]
    measures: [daily_campaign_performance.return_on_ad_spend]
    sorts: [daily_campaign_performance.return_on_ad_spend desc]
    limit: 50
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    series_colors:
      daily_campaign_performance.return_on_ad_spend: "#FBBC04"
    show_view_names: false
    row: 18
    col: 0
    width: 12
    height: 7

  - name: funnel_health
    title: "Traffic and Conversion Health"
    type: looker_grid
    model: paid_media
    explore: daily_campaign_performance
    dimensions: [campaigns.channel]
    measures: [daily_campaign_performance.impressions, daily_campaign_performance.clicks, daily_campaign_performance.click_through_rate, daily_campaign_performance.attributed_orders, daily_campaign_performance.conversion_rate, daily_campaign_performance.average_order_value]
    sorts: [daily_campaign_performance.attributed_orders desc]
    limit: 50
    listen:
      performance_date: daily_campaign_performance.event_date
      channel: campaigns.channel
      campaign: campaigns.campaign_name
      funnel_stage: campaigns.funnel_stage
    show_view_names: false
    row: 18
    col: 12
    width: 12
    height: 7
