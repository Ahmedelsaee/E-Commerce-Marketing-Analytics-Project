# E-commerce & Marketing Analytics Dashboard

An end-to-end analytics project: raw e-commerce data is cleaned and validated in Python, modeled in SQL Server, and turned into a 5-page Power BI dashboard that covers business performance, the purchase funnel, marketing campaigns, products and customers.

## Business Questions

- How is the business performing, and how does it compare with the previous year?
- Where do visitors drop off between viewing a product and buying it?
- Which campaigns, channels, objectives and target segments drive revenue?
- Which categories, brands and products sell best?
- Who are the customers, and which segments and countries are the most valuable?

## Dashboard Preview

### 1. Business Overview
Headline KPIs, revenue trend, and revenue by category, country and acquisition channel.

![Business Overview](BusinessOverview.png)

### 2. Funnel & Traffic
Session funnel (Views → Add to Cart → Purchase), device mix, traffic sources and bounce rate.

![Funnel & Traffic](Funnel&Traffic.png)

### 3. Campaigns Performance
Campaign revenue and orders by campaign, channel, objective and target segment.

![Campaigns Performance](CampaignsPerformance.png)

### 4. Products Analysis
Revenue by category, top brands and top products.

![Products Analysis](ProductsAnalysis.png)

### 5. Customers Analysis
Acquisition trend, loyalty tiers, revenue by country, acquisition channel and age group.

![Customers Analysis](CustomersAnalysis.png)

## Key Insights

- **Electronics and Home drive the business:** together they bring in about 65% of net revenue (3.45M and 2.00M out of 8.37M).
- **Two markets lead:** the United States (2.95M) and India (1.68M) account for roughly 55% of net revenue.
- **The biggest funnel leak is after the cart:** 58.7% of sessions that add to cart do not purchase, versus 56.1% lost between view and cart.
- **Mobile is the main device:** 49.7% of sessions come from mobile and 38.5% from desktop.
- **Campaigns are the main revenue source:** about 80% of orders (79,757 of 100,098) are attributed to one of the 50 campaigns.
- **Customer base is mostly entry-level and mid-age:** 69.3% of customers are in the Bronze tier, and the 25–34 and 35–44 age groups generate about 69% of revenue.

## Data Model

The data comes from 5 source tables, loaded into SQL Server as a star schema.

| `fact_events` | Fact | event_id, timestamp, customer_id, session_id, event_type, product_id, device_type, traffic_source, campaign_id, page_category, session_duration_sec, experiment_group.
| `fact_transactions` | Fact | transaction_id, timestamp, customer_id, product_id, quantity, discount_applied, gross_revenue, campaign_id, refund_flag.
| `dim_customers` | Dimension | customer_id, signup_date, country, age, gender, loyalty_tier, acquisition_channel.
| `dim_products` | Dimension | product_id, category, brand, base_price, launch_date, is_premium.
| `dim_campaigns` | Dimension | campaign_id, channel, objective, start_date, end_date, target_segment, expected_uplift.

A date table is used for time intelligence (previous-year comparison).

## Tech Stack

- **Python (pandas):** data profiling, cleaning and validation
- **SQL Server (SSMS):** data modeling and KPI queries
- **Power BI (DAX, Power Query):** data model, measures and dashboard

## Data Cleaning & Quality

- About 10.1% of transactions (10,449 rows) have no `product_id` and no `gross_revenue`. The same purchases are missing the product in the events table. | Confirmed they are unique, real transactions with randomly distributed gaps. Kept for counts (orders, refunds, funnel) and excluded from revenue and product analysis. No imputation.

- `product_id` is null for `bounce` events in the events table. | Expected: a bounce has no product. Left as null.

- About 2% of `device_type` values are blank. | Filled from other events in the same session where possible, the rest labeled `Unknown`.

- Inconsistent text casing (for example `PAID SEARCH` and `Paid Search`). | Standardized values in `traffic_source` and `event_type`.

- `campaign_id = 0` appears in both fact tables. | Treated as "no campaign" (organic), not as a real campaign.

- Refunds are stored as negative `gross_revenue`. | Net revenue sums all rows, so refunds are subtracted automatically.

## KPI Definitions

- Net Revenue | Sum of `gross_revenue`, with refunds counted as negative values.
- Orders | Number of transactions.
- AOV | Revenue divided by the number of orders that have a revenue value.
- Refund Rate | Refunded transactions divided by all transactions.
- Funnel Conversion | Sessions with a purchase divided by sessions with a view.
- ΔPY | Change versus the same period in the previous year.

