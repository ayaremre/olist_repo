# Olist E-Commerce Analytics (BigQuery & dbt)

End-to-end analytics engineering project transforming the Brazilian **Olist e-commerce dataset** in **Google BigQuery** using **dbt**. Raw CSV datasets were ingested into BigQuery, profiled for data quality, modeled through a layered **staging → silver → gold** architecture, and validated with automated schema and custom SQL data quality tests.

---

## Architecture Overview

```text
Raw Olist CSVs (9 tables)
        │
        ▼
BigQuery (`course16-518412.olist`)  ──  declared in models/staging/sources.yml
        │
        ▼
Staging Layer (`models/staging/`)   ──  8 models (type casting, text standardization, normalization)
        │
        ▼
Silver Layer  (`models/silver/`)    ──  6 models (order-, item-, customer-, geography-, payment-, and review-level metrics)
        │
        ▼
Gold Layer    (`models/gold/`)      ──  10 models (executive KPIs, trends, CLV, category, delivery, payment, and freight analysis)
```

---

## Repository Structure

```text
olist_repo/
├── analyses/
├── macros/
├── models/
│   ├── staging/
│   │   ├── sources.yml
│   │   ├── _olist__models.yml
│   │   └── stg_olist__*.sql          # 8 staging models
│   ├── silver/
│   │   ├── _silver__models.yml
│   │   └── silver_*.sql              # 6 silver models
│   └── gold/
│       ├── _gold__models.yml
│       └── gold_*.sql                # 10 gold models
├── seeds/
├── snapshots/
├── tests/                            # 7 custom (singular) SQL data quality tests
├── .gitignore
├── dbt_project.yml
└── README.md
```

---

## Business Cases & Key Findings

The project focuses on three core business cases derived from the BigQuery analytical layer:

1. **Order & Revenue Analysis**
   - Over 96K `delivered` orders generated approximately **15.42M** in total revenue, with an **AOV of 159.83**.
   - Freight costs accounted for roughly **14.26%** of total order amount.
   - **Credit card** was the dominant payment method across delivered orders.
   - Customer-level spend is tracked via **historical revenue-based CLV** (`SUM(order_total_amount)` per `customer_unique_id`) and `repeat` vs `one_time` segmentation *(margin and CAC data are not available in the Olist dataset, so net profit CLV and CAC cannot be computed).*

2. **Geographic Insights & Logistics Cost Analysis**
   - Orders fulfilled within the same state (`same_state_only`) had an average freight cost of **15.35**, compared to **26.88** for cross-state orders (`different_state_only`).
   - Certain destination states face a substantially higher freight-to-order-price ratio, highlighting regional logistics cost pressure.

3. **Customer Satisfaction & Product Performance**
   - While overall satisfaction across categories is generally positive, **delivery timeliness** shows a sharp impact on review scores: on-time orders averaged **4.21**, whereas delayed orders dropped to **2.55**.

---

## Source Data (`course16-518412.olist`)

All 9 raw tables are declared in `models/staging/sources.yml`:

- `olist_orders_dataset`
- `olist_order_items_dataset`
- `olist_order_payments_dataset`
- `olist_order_reviews_dataset`
- `olist_products_dataset`
- `olist_customers_dataset`
- `olist_sellers_dataset`
- `olist_product_category_name_translation`
- `olist_geolocation_dataset` *(registered as a source; not yet used in downstream staging/silver/gold models)*

---

## Data Models

### Staging Layer (`models/staging/`)

Standardizes column types, trims/cases string attributes, zero-pads postal prefixes to 5 digits, and handles known invalid/null values without dropping valid source rows.

| Model | Key Transformations |
| :--- | :--- |
| `stg_olist__orders` | Normalizes `order_status` (lowercase/trim) and casts order timestamps to `TIMESTAMP`. |
| `stg_olist__order_items` | Casts `price` and `freight_value` to `NUMERIC`. |
| `stg_olist__customers` | Zero-pads `customer_zip_code_prefix` to 5 digits; normalizes `customer_city` (lower) and `customer_state` (upper). |
| `stg_olist__products` | Fills missing `product_category_name` with `'unknown'`; sets non-positive `product_weight_g` (`<= 0`) to `NULL`. |
| `stg_olist__order_payments` | Normalizes `payment_type` (lowercase/trim); casts `payment_value` to `NUMERIC`. |
| `stg_olist__order_reviews` | Casts `review_score` to `INT64` and review dates to `TIMESTAMP`; excludes unused free-text comment fields. |
| `stg_olist__sellers` | Zero-pads `seller_zip_code_prefix` to 5 digits; normalizes `seller_city` (lower) and `seller_state` (upper). |
| `stg_olist__product_category_name_translation` | Normalizes Portuguese and English category names (lowercase/trim). |

### Silver Layer (`models/silver/`)

Joins staging models into reusable analytical building blocks across geography, customers, order items, payments, and customer reviews.

| Model | Grain | Description |
| :--- | :--- | :--- |
| `silver_order_geography_metrics` | Order item | Joins orders, items, customers, and sellers; flags each item as `same_state` or `different_state`. |
| `silver_order_geography_summary` | Order | Aggregates item counts, distinct sellers/states, price, freight, and classifies orders as `same_state_only`, `different_state_only`, or `mixed_state`. |
| `silver_order_item_metrics` | Order | Aggregates item count, product revenue, freight total, and combined order amount (`price + freight_value`). |
| `silver_order_payment_metrics` | Order | Aggregates payment record count and total payment value per order. |
| `silver_order_review_product_metrics` | Order item × review | Filters to `delivered` orders and attaches product category, `review_score`, and `delivery_status` (`delayed` vs `on_time`). |
| `silver_customer_order_metrics` | Order | Joins orders with `customer_unique_id`, location, and order item revenue/freight totals. |

### Gold Layer (`models/gold/`)

Business-facing KPIs and summary views ready for BI dashboards and reporting.

| Model | Description |
| :--- | :--- |
| `gold_order_revenue_summary` | Order-level master summary combining order metadata, item revenue/freight metrics, and payment totals across all order statuses. |
| `gold_order_summary_kpis` | Single-row KPI rollup for `delivered` orders: total orders, total revenue, AOV, total freight, freight share (%), and average items per order. |
| `gold_monthly_order_trend` | Monthly `delivered` order volume, revenue, and AOV from `2017-01-01` onward. |
| `gold_customer_clv_summary` | Historical revenue-based CLV, order count, AOV, first/last order dates, and `repeat` / `one_time` segment per `customer_unique_id` (`delivered` orders). |
| `gold_category_review_kpis` | Item/order volume, average review score, average item price, and total sales value by translated English category (falling back to Portuguese / `'unknown'`). |
| `gold_category_review_kpis_filtered` | Filtered subset of `gold_category_review_kpis` including only categories with at least 100 distinct orders. |
| `gold_delivery_review_kpis` | Compares `on_time` vs `delayed` delivered orders by item/order volume and average review score. |
| `gold_payment_type_analysis` | `delivered` order count, total payment value, and average payment value by `payment_type`. |
| `gold_state_freight_kpis` | `delivered` order count, average order price, average/total freight, and average freight-to-price ratio (%) by `customer_state`. |
| `gold_state_match_freight_comparison` | Compares `same_state_only`, `different_state_only`, and `mixed_state` delivered orders on volume, items, seller count, price, and freight metrics. |

---

## Data Quality & Testing

### Generic YAML Tests

Defined across `models/staging/_olist__models.yml`, `models/silver/_silver__models.yml`, and `models/gold/_gold__models.yml` using dbt built-in tests:

- `unique` and `not_null` on primary keys and summary dimensions
- `accepted_values` on `order_status`, `review_score` (`1–5`), `delivery_status`, `state_match_type`, and `customer_type`
- `relationships` verifying foreign key integrity across orders, items, customers, products, sellers, payments, and reviews

### Custom Singular SQL Tests (`tests/`)

| Test File | Severity | Purpose |
| :--- | :--- | :--- |
| `assert_order_items_unique_composite_key.sql` | `error` | Ensures `(order_id, order_item_id)` is unique in `stg_olist__order_items`. |
| `assert_order_items_valid_amounts.sql` | `error` | Flags items with `price <= 0` or `freight_value < 0` (allows `0` freight for free shipping). |
| `assert_orders_valid_date_sequence.sql` | `error` | Checks that approval, delivery, and estimated delivery dates are not earlier than `order_purchase_timestamp`. |
| `assert_orders_delivered_before_approved.sql` | `warn` | Monitors known anomalies where `order_delivered_customer_date < order_approved_at`. |
| `assert_products_positive_dimensions.sql` | `error` | Verifies product weight and dimensions contain no `<= 0` values after staging cleanup. |
| `assert_customers_multiple_locations.sql` | `warn` | Tracks `customer_unique_id` values appearing across multiple cities or states. |
| `assert_clv_matches_order_summary_kpis.sql` | `error` | Reconciles total delivered orders and revenue between `gold_customer_clv_summary` and `gold_order_summary_kpis`. |

### Key Raw Data Profiling Findings (BigQuery)

- **Customers (`99,441` rows):** `customer_id` is unique with no nulls in core fields; some `customer_unique_id` values appear across multiple cities/states (monitored via warning test).
- **Orders (`99,441` rows):** `96,478` `delivered`, `1,107` `shipped`, `625` `canceled`, `609` `unavailable`, `314` `invoiced`, `301` `processing`, `5` `created`, `2` `approved`; `160` null `order_approved_at`, `2,965` null `order_delivered_customer_date`, and `61` rows with `order_delivered_customer_date < order_approved_at` (tracked as `warn`).
- **Order items:** `0` nulls in checked fields, `0` negative/zero prices, `0` negative freight, `383` free-shipping (`freight_value = 0`) records retained, and `0` unmatched orders or products.
- **Products:** `610` null `product_category_name` values (mapped to `'unknown'`), `2` rows with null weight/dimensions, and `4` rows with `product_weight_g <= 0` (normalized to `NULL`).

### Latest Build Status

- `dbt build`: **`119 PASS, 2 WARN, 0 ERROR`** *(the 2 warnings correspond to the expected anomalies noted above).*

---

## How to Run

```bash
# Run models by layer
dbt run --select path:models/staging
dbt run --select path:models/silver
dbt run --select path:models/gold

# Run tests by layer or type
dbt test --select path:models/staging
dbt test --select path:models/silver path:models/gold
dbt test --select test_type:singular

# Run the entire DAG and all tests together
dbt build

# Generate documentation and lineage graph
dbt docs generate
```

---

## Next Steps / Potential Enhancements

- Stage and integrate `olist_geolocation_dataset` for distance-based freight and delivery analysis.
- Add gold models for **cumulative revenue** (window functions), **product revenue ranking**, and **`CASE`-based order value tiers**.
- Distinguish delivered orders with null `order_delivered_customer_date` from `'on_time'` in `silver_order_review_product_metrics` (e.g., `'unknown'`).
- Expand repository documentation with ERD/dashboard visuals and actionable executive recommendations.