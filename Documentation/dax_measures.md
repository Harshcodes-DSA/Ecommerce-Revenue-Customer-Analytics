# DAX measures and calendar

Reference: supplied implementation report, 12 December 2026. Results are reported live model outputs, not independently rerun for this documentation.

## 2. Semantic Model Additions Implemented

### 2.1 Calculated Column on `public orders`
- **Column:** `'public orders'[order_purchase_date]`
- **DAX Expression:**
  ```dax
  DATE(
      YEAR('public orders'[order_purchase_timestamp]),
      MONTH('public orders'[order_purchase_timestamp]),
      DAY('public orders'[order_purchase_timestamp])
  )
  ```
- **Properties:** `DataType = DateTime`, `FormatString = yyyy-MM-dd`, `SummarizeBy = None`

### 2.2 Dedicated `Calendar` Table
- **Table:** `'Calendar'` (`IsHidden = false`, marked as Date Table on `Date`, `DataCategory = Time`)
- **DAX Expression:**
  ```dax
  ADDCOLUMNS(
      CALENDAR(
          MIN('public orders'[order_purchase_date]),
          MAX('public orders'[order_purchase_date])
      ),
      "Year", YEAR([Date]),
      "Month No", MONTH([Date]),
      "Month Name", FORMAT([Date], "MMMM"),
      "Month Short", FORMAT([Date], "MMM"),
      "Quarter No", QUARTER([Date]),
      "Quarter", "Q" & QUARTER([Date]),
      "Year-Month", FORMAT([Date], "YYYY-MM"),
      "Year-Month Sort", YEAR([Date]) * 100 + MONTH([Date]),
      "Year-Quarter", FORMAT([Date], "YYYY") & " Q" & QUARTER([Date]),
      "Day of Week", WEEKDAY([Date], 2),
      "Day Name", FORMAT([Date], "DDDD"),
      "Is Weekend", WEEKDAY([Date], 2) >= 6,
      "Week No", WEEKNUM([Date])
  )
  ```
- **Column Configuration:** `Date` (`IsKey = true`, `yyyy-MM-dd`), `Month Name` & `Month Short` sorted by `Month No`, `Year-Month` sorted by `Year-Month Sort` (hidden), `Day Name` sorted by `Day of Week`, `SummarizeBy = None` on all numeric calendar attributes.
- **Relationship Created:** `Orders_PurchaseDate_Calendar` (`'public orders'[order_purchase_date]` Many → `'Calendar'[Date]` One, `OneDirection`, `IsActive = true`).

### 2.3 Dedicated Visible Measures Table (`Key Measures`)
- **Table Name:** `Key Measures` (`IsHidden = false`)
  - *Note:* In Power BI / Analysis Services tabular models, `Measures` is a reserved keyword and cannot be used as a table name. `Key Measures` was created as the dedicated visible Measures table (`{ BLANK() }`) with its placeholder column `Value` hidden (`IsHidden = true`) so Power BI displays it as a dedicated Measure Group at the top of the Data pane.
- **Preserved Existing Measure:** `'public order_items'[Total Revenue]` (`modifiedTime: 2026-11-09T08:57:46.993333`) was left completely untouched.

---

## 3. Implemented DAX Measures (All 18 Measures)

| # | Measure | Table | Display Folder | Format | Live Unfiltered Result |
|---|---|---|---|---|---|
| 1 | `Total Revenue` *(preserved)* | `public order_items` | *(none)* | *(General)* | `13,591,643.70` |
| 2 | `Delivered Revenue` | `Key Measures` | Revenue & Financials | `"R$ "#,##0.00` | `R$ 13,221,498.11` |
| 3 | `Total Orders` | `Key Measures` | Orders & Fulfillment | `#,##0` | `99,441` |
| 4 | `Total Customers` | `Key Measures` | Customers & Retention | `#,##0` | `96,096` |
| 5 | `Average Order Value` | `Key Measures` | Revenue & Financials | `"R$ "#,##0.00` | `R$ 137.04` |
| 6 | `Total Products Sold` | `Key Measures` | Orders & Fulfillment | `#,##0` | `110,197` |
| 7 | `Total Freight` | `Key Measures` | Revenue & Financials | `"R$ "#,##0.00` | `R$ 2,198,275.64` |
| 8 | `Average Review Score` | `Key Measures` | Customer Experience | `0.00` | `4.09` |
| 9 | `Delivered Orders` | `Key Measures` | Orders & Fulfillment | `#,##0` | `96,478` |
| 10 | `Cancelled Orders` | `Key Measures` | Orders & Fulfillment | `#,##0` | `625` |
| 11 | `Cancellation Rate` | `Key Measures` | Orders & Fulfillment | `0.00%` | `0.63%` |
| 12 | `Repeat Customers` | `Key Measures` | Customers & Retention | `#,##0` | `2,997` |
| 13 | `Repeat Customer Rate` | `Key Measures` | Customers & Retention | `0.00%` | `3.12%` |
| 14 | `Monthly Revenue Growth` | `Key Measures` | Revenue & Financials | `+0.00%;-0.00%;0.00%` | `+0.41%` *(in 2018-05)* |
| 15 | `Average Delivery Time` | `Key Measures` | Delivery & Logistics | `#,##0.0 "days"` | `12.5 days` |
| 16 | `On-Time Delivery Rate` | `Key Measures` | Delivery & Logistics | `0.00%` | `93.23%` |
| 17 | `Active Sellers` | `Key Measures` | Marketplace | `#,##0` | `2,970` |
| 18 | `Total Payment Value` | `Key Measures` | Revenue & Financials | `"R$ "#,##0.00` | `R$ 15,422,461.77` |

---

### Detailed DAX Reference & Beginner-Friendly Explanations

#### 1. `Total Revenue` *(Existing — Preserved Untouched)*
```dax
SUM('public order_items'[price])
```
- **Plain English:** Adds up the `price` of every product item across all orders (regardless of whether the order was delivered or cancelled). It measures total product value before shipping fees.

#### 2. `Delivered Revenue`
```dax
CALCULATE(
    SUM('public order_items'[price]),
    'public orders'[order_status] = "delivered"
)
```
- **Plain English:** Adds up the `price` of all products, but **only for orders that actually reached the customer** (`delivered`). This keeps cancelled or incomplete orders out of your main revenue figure.

#### 3. `Total Orders`
```dax
CALCULATE(
    COUNTROWS('public orders'),
    CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
)
```
- **Plain English:** Counts every order in the `orders` table. The `CROSSFILTER` helper ensures that if you filter a chart by a product category or a seller, the order count updates to show only orders containing that product or seller.

#### 4. `Total Customers`
```dax
CALCULATE(
    DISTINCTCOUNT('public customers'[customer_unique_id]),
    CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
)
```
- **Plain English:** Counts how many **distinct real people** placed orders by using `customer_unique_id` (unlike `customer_id`, which creates a new ID for every order). Also responds to product and seller filters via `CROSSFILTER`.

#### 5. `Average Order Value`
```dax
DIVIDE(
    [Delivered Revenue],
    CALCULATE(
        DISTINCTCOUNT('public order_items'[order_id]),
        'public orders'[order_status] = "delivered"
    )
)
```
- **Plain English:** Divides `Delivered Revenue` by the number of delivered orders that have items. On average, customers spend `R$ 137.04` on products per delivered order (excluding freight).

#### 6. `Total Products Sold`
```dax
CALCULATE(
    COUNTROWS('public order_items'),
    'public orders'[order_status] = "delivered"
)
```
- **Plain English:** Counts every individual item row inside delivered orders. If one order contained 3 items, all 3 are counted here (`110,197` items across `96,478` delivered orders).

#### 7. `Total Freight`
```dax
CALCULATE(
    SUM('public order_items'[freight_value]),
    'public orders'[order_status] = "delivered"
)
```
- **Plain English:** Adds up all shipping/freight fees charged to customers on delivered orders (`R$ 2,198,275.64`).

#### 8. `Average Review Score`
```dax
CALCULATE(
    AVERAGE('public order_reviews'[review_score]),
    NOT ISBLANK('public order_reviews'[review_score]),
    CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
)
```
- **Plain English:** Calculates the average customer star rating from 1 to 5 (`4.09`), ignoring any blank scores, and updates when filtered by date, customer, product, or seller.

#### 9. `Delivered Orders`
```dax
CALCULATE(
    COUNTROWS('public orders'),
    'public orders'[order_status] = "delivered",
    CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
)
```
- **Plain English:** Counts orders whose status is `"delivered"` (`96,478`). Works with date, customer, product, and seller slicers.

#### 10. `Cancelled Orders`
```dax
CALCULATE(
    COUNTROWS('public orders'),
    'public orders'[order_status] = "canceled",
    CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
)
```
- **Plain English:** Counts orders whose status is `"canceled"` (`625`), responding to all four filter dimensions.

#### 11. `Cancellation Rate`
```dax
DIVIDE(
    [Cancelled Orders],
    [Total Orders]
)
```
- **Plain English:** Shows what percentage of all orders were cancelled (`625 / 99,441 = 0.63%`). Uses `DIVIDE` so it returns blank instead of an error if `Total Orders` is zero.

#### 12. `Repeat Customers`
```dax
CALCULATE(
    COUNTROWS(
        FILTER(
            ADDCOLUMNS(
                VALUES('public customers'[customer_unique_id]),
                "OrderCount", CALCULATE(COUNTROWS('public orders'))
            ),
            [OrderCount] > 1
        )
    ),
    CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
)
```
- **Plain English:** Checks each unique person (`customer_unique_id`), counts how many orders they placed in the current filter selection, and counts only the people who ordered more than once (`2,997` overall).

#### 13. `Repeat Customer Rate`
```dax
DIVIDE(
    [Repeat Customers],
    [Total Customers]
)
```
- **Plain English:** Shows the percentage of unique customers who came back to place more than one order (`2,997 / 96,096 = 3.12%`).

#### 14. `Monthly Revenue Growth`
```dax
VAR CurrentMonthRevenue = [Delivered Revenue]
VAR PreviousMonthRevenue =
    CALCULATE(
        [Delivered Revenue],
        DATEADD('Calendar'[Date], -1, MONTH)
    )
RETURN
    IF(
        NOT ISBLANK(CurrentMonthRevenue) && NOT ISBLANK(PreviousMonthRevenue),
        DIVIDE(
            CurrentMonthRevenue - PreviousMonthRevenue,
            PreviousMonthRevenue
        )
    )
```
- **Plain English:** Compares this month's `Delivered Revenue` against the previous month's `Delivered Revenue` using `Calendar[Date]`. If either month has no delivered revenue, it returns blank instead of a misleading `-100%`.

#### 15. `Average Delivery Time`
```dax
CALCULATE(
    AVERAGEX(
        FILTER(
            'public orders',
            NOT ISBLANK('public orders'[order_delivered_customer_date])
                && NOT ISBLANK('public orders'[order_purchase_date])
        ),
        DATEDIFF(
            'public orders'[order_purchase_date],
            TRUNC('public orders'[order_delivered_customer_date]),
            DAY
        )
    ),
    'public orders'[order_status] = "delivered",
    CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
)
```
- **Plain English:** For delivered orders that have both a purchase date and a delivery date, calculates how many calendar days passed between purchase and delivery, then averages across orders (`12.5 days`).

#### 16. `On-Time Delivery Rate`
```dax
DIVIDE(
    CALCULATE(
        COUNTROWS('public orders'),
        'public orders'[order_status] = "delivered",
        NOT ISBLANK('public orders'[order_delivered_customer_date]),
        NOT ISBLANK('public orders'[order_estimated_delivery_date]),
        TRUNC('public orders'[order_delivered_customer_date]) <= TRUNC('public orders'[order_estimated_delivery_date]),
        CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
    ),
    CALCULATE(
        COUNTROWS('public orders'),
        'public orders'[order_status] = "delivered",
        NOT ISBLANK('public orders'[order_delivered_customer_date]),
        NOT ISBLANK('public orders'[order_estimated_delivery_date]),
        CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
    )
)
```
- **Plain English:** Checks delivered orders that have both an actual delivery date and an estimated date, strips the time of day (`TRUNC`), and calculates what percentage arrived on or before the promised calendar day (`89,936 / 96,470 = 93.23%`).

#### 17. `Active Sellers`
```dax
CALCULATE(
    DISTINCTCOUNT('public order_items'[seller_id]),
    'public orders'[order_status] = "delivered"
)
```
- **Plain English:** Counts how many distinct marketplace sellers fulfilled at least one delivered order (`2,970` out of `3,095` total sellers).

#### 18. `Total Payment Value`
```dax
CALCULATE(
    SUM('public order_payments'[payment_value]),
    'public orders'[order_status] = "delivered",
    CROSSFILTER('public order_items'[order_id], 'public orders'[order_id], BOTH)
)
```
- **Plain English:** Adds up all payment amounts recorded for delivered orders (`R$ 15,422,461.77`). *Note: `payment_value` is recorded at the order level rather than per product line; when sliced by product or seller, it reflects the full payment total of orders containing that product or seller.*

---


## Interpretation
Customer counts and repeat rate include all order statuses. Reviews are row-level averages. Payment values are order-level and not additive across product categories. On-time delivery uses calendar dates, not timestamps. Fixed status filters can override an existing status selection.
