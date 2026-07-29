# For the business pros

_A field guide for anyone whose first question is “what should we do about it?”_

## The short version

Paid Media Pulse brings Google Ads delivery, attributed orders, revenue, margin, budgets, and campaign targets into one shared view. It is designed to help marketing, e-commerce, finance, and analytics discuss the same numbers without passing around four slightly different spreadsheets.

The retailer—Side Quest Supply Co.—and its data are fictional. The operating questions are not.

## What the dashboard tells you

The first row is a quick health check:

| KPI | What it tells you | Useful follow-up |
|---|---|---|
| Attributed Revenue | Revenue connected to the selected Google Ads activity. | Is growth coming from more orders, higher AOV, or both? |
| Ad Spend | Media investment during the selected period. | Is spend pacing to the approved budget? |
| ROAS | Attributed revenue returned per dollar of ad spend. | Is it above the campaign target—and is that target still sensible? |
| Attributed Orders | Order volume connected to ads. | Which campaigns and funnel stages supplied the volume? |
| Cost per Order | Media cost required to acquire an attributed order. | Does unit economics support the acquisition cost? |
| Contribution Profit | Revenue less COGS and media spend. | Are high-revenue campaigns actually adding economic value? |

Below that, the trend chart shows direction, the channel chart shows mix, and the scorecard shows where campaign performance deserves attention.

## A five-minute Monday routine

1. Set the date range to the last 7 or 30 days.
2. Check spend and budget utilization for pacing surprises.
3. Scan ROAS, cost per order, and contribution profit together; no single KPI gets to be the hero.
4. Look at the trend. One odd day is trivia; a sustained change is a conversation.
5. Open the campaign scorecard and drill into the campaigns driving the movement.
6. Write down the action, owner, and date to revisit it. Dashboards are excellent at showing work and terrible at assigning it.

## If you see this, ask that

| Signal | Questions to ask before changing spend |
|---|---|
| Spend rises while revenue stays flat | Did CPC increase, conversion rate fall, or campaign mix change? |
| ROAS falls below target | Is the issue acquisition cost, conversion, AOV, or an unrealistic target? |
| ROAS is excellent but spend is low | Is there room to scale, or is a small brand/retargeting pool making the result look unusually efficient? |
| Budget utilization exceeds 100% | Is this expected platform overdelivery, a stale budget, or a genuine pacing problem? |
| Revenue looks strong but contribution profit is weak | Are product margin, discounting, or acquisition costs working against the top line? |
| Click volume is healthy but orders decline | Check landing pages, site performance, inventory, offer changes, and checkout behavior. |
| One channel suddenly dominates | Is it genuine demand, an attribution shift, or a campaign taxonomy/data issue? |

The dashboard narrows the question. It should not skip the investigation.

## A practical operating cadence

### Daily: delivery and exceptions

- Check spend pacing, missing campaigns, and large performance swings.
- Confirm that recent data is complete before reacting.
- Escalate clear tracking or feed issues.

### Weekly: optimization

- Review campaign and channel contribution.
- Reallocate budget only after considering volume, efficiency, and marginal capacity.
- Capture experiments and expected outcomes.

### Monthly: planning and accountability

- Compare actuals with budget and ROAS targets.
- Review contribution profit with finance or the margin owner.
- Discuss whether campaign roles and targets still match the business plan.

### Quarterly: definition maintenance

- Revisit attribution rules, conversion mappings, margin logic, and campaign taxonomy.
- Retire metrics that create noise without changing decisions.
- Confirm that the dashboard still answers the questions people actually have.

## What the numbers do—and do not—mean

- **Attributed revenue is not proof of causality.** It reflects an agreed measurement method connecting ads to commerce outcomes.
- **Contribution profit is not the full company P&L.** This version subtracts COGS and media spend, not payroll, fulfillment, returns, or overhead.
- **High ROAS is not automatically good.** It may indicate efficient spend, but it can also mean the campaign is underfunded or harvesting demand created elsewhere.
- **A target is context, not a verdict.** Targets should reflect margin, growth goals, campaign role, and realistic scale.
- **A dashboard is a decision aid.** Source reconciliation and operational context still matter.

## Why the semantic layer matters to operations

The technical team defines ROAS, contribution profit, budget utilization, and every other KPI once in LookML. Every dashboard tile and Explore query then reuses those definitions.

Operationally, that means:

- Fewer meetings spent reconciling competing spreadsheets
- Faster handoffs between marketing, finance, e-commerce, and analytics
- Clearer ownership of metric definitions
- Safer self-service because users start from approved fields
- A reviewable history when a KPI or business rule changes

Semantics sounds technical; the business benefit is simply that the same words keep meaning the same thing.

## Who should own what

| Group | Typical responsibility |
|---|---|
| Paid media | Campaign taxonomy, platform context, budgets, and optimization actions |
| E-commerce | Site behavior, merchandising, offers, inventory, orders, and cancellations |
| Finance | Revenue recognition, COGS, margin definitions, and approved targets |
| Analytics / data | Source reconciliation, model grain, metric implementation, tests, and documentation |
| Business leadership | Tradeoffs between growth, efficiency, cash, and profitability |

Shared dashboards work best when ownership is explicit. “Analytics owns the number” is not the same as “analytics owns the business definition.”

## A small translation guide

| When a technical partner says… | The operational meaning is… |
|---|---|
| “The grain is campaign-day.” | Every row represents one campaign on one date, so daily pacing can be added safely. |
| “The join is many-to-one.” | Many daily records share one campaign description without multiplying performance. |
| “ROAS is a ratio of totals.” | Big campaigns receive the correct weight in the overall KPI. |
| “There is a data test on the key.” | The model checks that campaign-day rows are not duplicated. |
| “The metric lives in the semantic layer.” | Everyone using Looker inherits the same approved definition. |
| “The change is in Git.” | There is a reviewable record of what changed, when, and why. |

## The meeting-ready version

> Paid Media Pulse gives marketing and business partners one place to understand spend, attributed growth, acquisition efficiency, and contribution. The LookML layer keeps those measures consistent and testable, while the dashboard turns them into a practical routine for pacing, optimization, and planning. It helps technical and operational teams spend less time reconciling numbers and more time deciding what to do next.

For the implementation details behind that promise, take the other trail: [For the techies](for-the-techies.md).
