# Limitations and future improvements

- Historical order data spans September 2016 to October 2018; delivered revenue ends earlier. Do not interpret the final months as a confirmed demand collapse.
- Merchandise revenue excludes freight and is not profit or marketplace net revenue. COGS, commissions and logistics costs are unavailable.
- Delivered payment value exceeds merchandise plus freight by R$2,688.02 according to the implementation report; the cause is unknown.
- Customer and repeat counts include all order statuses in DAX, whereas the original final SQL KPI summary uses delivered customers. Reconcile like-for-like before comparison.
- Original SQL delivery KPI compares timestamps; DAX compares calendar dates and excludes missing dates. This explains differing results. Eight delivered orders lack actual delivery dates according to the report.
- Review rows, distinct review IDs and reviewed orders are different grains. Product/seller joins may duplicate reviews; order-level ratings cannot establish individual product fault. Some SQL uses MAX(review_score), which can bias averages upward.
- Order-level payments and reviews are not additive across categories or sellers. Avoid interpreting full order payments as product revenue.
- RFM percentile scoring is sensitive to tied frequencies; validate segment distribution. Keyword complaint classification is heuristic and not validated sentiment ML.
- Dashboard category labels are not fully standardized across pages. Screenshots are static; the PBIP requires a compatible Power BI Desktop and local PostgreSQL data to refresh.
- The supplied implementation report records live DAX checks; documentation preparation did not rerun PostgreSQL or Power BI. Some reported filtered results need independent verification.
- Future work: cohort retention, consistent SQL/DAX definitions, deduplicated review bridges, automated data quality tests, parameterized connections, and profitability analysis if cost data becomes available.
