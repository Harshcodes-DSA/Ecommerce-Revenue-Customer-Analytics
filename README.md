# E-Commerce Revenue & Customer Intelligence Analytics

An end-to-end analytics portfolio project using PostgreSQL, DAX and Power BI to explore Brazilian marketplace sales, customer behavior, seller performance and fulfillment across 99,441 orders.

## Key results

| KPI | Value |
|---|---:|
| Delivered merchandise revenue | R$13,221,498.11 |
| Total orders | 99,441 |
| Delivered orders | 96,478 |
| Unique customers | 96,096 |
| Repeat customer rate | 3.12% |
| Average delivered order value | R$137.04 |
| Delivered items | 110,197 |
| Active sellers | 2,970 |
| Average review score | 4.09/5 |
| On-time delivery | 93.23% |

## Dashboard preview

### Executive overview
![Executive overview](Screenshots/01_executive_overview.png)

### Customer intelligence
![Customer intelligence](Screenshots/02_customer_intelligence.png)

### Product and seller performance
![Product and seller performance](Screenshots/03_product_seller_performance.png)

### Semantic model
![Data model](Screenshots/04_data_model.png)

## Workflow and technical skills

1. Create eight PostgreSQL tables and import source CSVs.
2. Inspect missing values, duplicates, distributions and data quality.
3. Analyze revenue, order value, repeat purchasing, RFM segments, complaint keywords, seller performance and product satisfaction using joins, CTEs, window functions and conditional aggregation.
4. Build a Power BI semantic model with a dedicated Calendar, date relationship and 18 documented DAX measures (17 added, one preserved), with AI-assisted model and report development.
5. Present three interactive dashboard pages with slicers, navigation and reset controls; reconcile core revenue and volume KPIs against SQL.

## Repository guide

- [SQL](SQL/): schema, quality checks, business analysis and KPI validation.
- [Dashboard](Dashboard/): Power BI project definitions.
- [Screenshots](Screenshots/): static dashboard previews.
- [Business insights](Documentation/business_insights.md)
- [Recommendations](Documentation/business_recommendations.md)
- [Data dictionary](Documentation/data_dictionary.md)
- [DAX reference](Documentation/dax_measures.md)
- [Limitations](Documentation/project_limitations.md)

## Reproduce locally

Use PostgreSQL and Power BI Desktop with PBIP support. Run `SQL/00_database_schema.sql` in a new database, import the matching eight source CSVs, then run the quality checks and analysis queries individually. Open the PBIP file in Dashboard, configure the PostgreSQL connection (original local database: ecommerce_analyst), authenticate locally and refresh. Raw data and credentials are not included in this documentation package. Dataset provenance and redistribution terms should be confirmed before publishing source data. Screenshots can be viewed without a database connection.

## Interpretation

Revenue means merchandise value, not profit. Delivered revenue and AOV use delivered orders; customer and repeat counts include all statuses. On-time delivery compares calendar dates and excludes missing dates. See limitations for SQL/DAX scope differences and validation caveats.
