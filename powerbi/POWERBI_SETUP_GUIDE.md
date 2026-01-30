# Power BI Dashboard Setup Guide
## E-Commerce Sales Analysis

---

## 📥 Step 1: Data Import

### Load CSV Files
1. Open Power BI Desktop
2. Click **Home → Get Data → Text/CSV**
3. Import these files from `data/` folder:

| File | Table Name |
|------|------------|
| olist_orders_dataset.csv | Orders |
| olist_order_items_dataset.csv | OrderItems |
| olist_customers_dataset.csv | Customers |
| olist_products_dataset.csv | Products |
| olist_product_category_name_translation.csv | CategoryTranslation |
| olist_order_payments_dataset.csv | Payments |
| olist_sellers_dataset.csv | Sellers |
| olist_geolocation_dataset.csv | Geolocation |

---

## 🔗 Step 2: Data Model (Relationships)

Go to **Model View** and create these relationships:

```
Orders.order_id ──────── OrderItems.order_id (1:Many)
Orders.customer_id ───── Customers.customer_id (1:1)
OrderItems.product_id ── Products.product_id (Many:1)
OrderItems.seller_id ─── Sellers.seller_id (Many:1)
Products.product_category_name ── CategoryTranslation.product_category_name (Many:1)
Orders.order_id ──────── Payments.order_id (1:Many)
```

### Create Date Table
In Power Query Editor, add a new blank query:

```powerquery
= List.Dates(#date(2016,9,1), 730, #duration(1,0,0,0))
```

Convert to table, rename columns to create a proper Date dimension.

---

## 📐 Step 3: DAX Measures

Copy these measures into Power BI. Create a **Measures** table first.

### Revenue Metrics
```dax
Total Revenue = 
SUMX(OrderItems, OrderItems[price] + OrderItems[freight_value])

Total Orders = 
DISTINCTCOUNT(Orders[order_id])

Average Order Value = 
DIVIDE([Total Revenue], [Total Orders])

Items Per Order = 
DIVIDE(COUNT(OrderItems[order_item_id]), [Total Orders])
```

### Customer Metrics
```dax
Total Customers = 
DISTINCTCOUNT(Customers[customer_unique_id])

Repeat Customers = 
VAR CustomerOrders = 
    SUMMARIZE(
        FILTER(Orders, Orders[order_status] = "delivered"),
        Customers[customer_unique_id],
        "OrderCount", DISTINCTCOUNT(Orders[order_id])
    )
RETURN
    COUNTROWS(FILTER(CustomerOrders, [OrderCount] > 1))

Repeat Purchase Rate = 
DIVIDE([Repeat Customers], [Total Customers])

One-Time Buyers = 
[Total Customers] - [Repeat Customers]
```

### Time Intelligence
```dax
Revenue MoM Growth = 
VAR CurrentRevenue = [Total Revenue]
VAR PreviousRevenue = CALCULATE([Total Revenue], DATEADD(DateTable[Date], -1, MONTH))
RETURN
    DIVIDE(CurrentRevenue - PreviousRevenue, PreviousRevenue)

Revenue YoY Growth = 
VAR CurrentRevenue = [Total Revenue]
VAR PreviousRevenue = CALCULATE([Total Revenue], DATEADD(DateTable[Date], -1, YEAR))
RETURN
    DIVIDE(CurrentRevenue - PreviousRevenue, PreviousRevenue)
```

### Delivery Metrics
```dax
Avg Delivery Days = 
AVERAGEX(
    FILTER(Orders, Orders[order_status] = "delivered"),
    DATEDIFF(Orders[order_purchase_timestamp], Orders[order_delivered_customer_date], DAY)
)

Fast Delivery Orders = 
CALCULATE(
    [Total Orders],
    FILTER(Orders, 
        DATEDIFF(Orders[order_purchase_timestamp], Orders[order_delivered_customer_date], DAY) <= 7
    )
)
```

### Pareto Analysis
```dax
Cumulative Revenue % = 
VAR CurrentCategoryRevenue = [Total Revenue]
VAR AllCategories = 
    ADDCOLUMNS(
        VALUES(CategoryTranslation[product_category_name_english]),
        "Rev", [Total Revenue]
    )
VAR Rank = 
    RANKX(AllCategories, [Rev],, DESC, DENSE)
VAR CumulativeRev = 
    SUMX(FILTER(AllCategories, RANKX(AllCategories, [Rev],, DESC, DENSE) <= Rank), [Rev])
VAR TotalRev = SUMX(AllCategories, [Rev])
RETURN
    DIVIDE(CumulativeRev, TotalRev)
```

---

## 📊 Step 4: Dashboard Pages

### Page 1: Executive Summary
| Visual | Data |
|--------|------|
| **KPI Cards** | Total Revenue, Total Orders, AOV, Repeat Rate |
| **Line Chart** | Revenue by Month (with trend line) |
| **Donut Chart** | Orders by Status |
| **Map** | Revenue by State |

### Page 2: Product Performance
| Visual | Data |
|--------|------|
| **Bar Chart** | Top 10 Categories by Revenue |
| **Combo Chart** | Pareto Analysis (Bars = Revenue, Line = Cumulative %) |
| **Table** | Category, Revenue, Orders, AOV |
| **Treemap** | Revenue by Category (sized by revenue) |

### Page 3: Customer Analysis
| Visual | Data |
|--------|------|
| **Donut Chart** | One-Time vs Repeat Customers |
| **Bar Chart** | Customer Distribution by State |
| **Matrix** | RFM Segment by Customer Count & Avg Value |
| **KPI Cards** | Customer Count, Repeat Rate, Avg Lifetime Value |

### Page 4: Delivery & Operations
| Visual | Data |
|--------|------|
| **Gauge** | Avg Delivery Days (target: 8 days) |
| **Bar Chart** | Delivery Days Distribution |
| **Line Chart** | Delivery Performance Over Time |
| **Table** | Seller Performance (Orders, Avg Delivery Time) |

---

## 🎨 Step 5: Formatting

### Color Palette
```
Primary:    #2563EB (Blue)
Secondary:  #10B981 (Green)
Warning:    #F59E0B (Amber)
Danger:     #EF4444 (Red)
Background: #F8FAFC (Light Gray)
Dark Mode:  #1E293B (Slate)
```

### Apply Theme
1. Go to **View → Themes → Customize current theme**
2. Set colors, fonts (use Inter or Segoe UI)
3. Save as `ecommerce_theme.json` in this folder

---

## 🔄 Step 6: Filters & Slicers

Add these slicers to all pages:
- **Date Range** (Between: Sept 2016 - Aug 2018)
- **State** (Multi-select dropdown)
- **Category** (Multi-select dropdown)
- **Order Status** (Buttons: All, Delivered, Cancelled)

---

## 📤 Step 7: Export

1. Save as `ecommerce_analysis.pbix`
2. Export to PDF for sharing: **File → Export → PDF**
3. Publish to Power BI Service (if available)

---

## 💡 Interview Talking Points

When presenting this dashboard:

1. **"I chose this color palette because..."** - Blue conveys trust, green for positive metrics
2. **"The Pareto chart shows..."** - 20% of categories = 76% revenue (resource allocation insight)
3. **"The repeat rate KPI is critical because..."** - 2.9% indicates retention crisis
4. **"I added delivery analysis because..."** - Found correlation between fast delivery and repeat purchases

---

## 🎯 Quick Start Checklist

- [ ] Import all 8 CSV files
- [ ] Create relationships in Model View
- [ ] Add Date table
- [ ] Create DAX measures
- [ ] Build 4 dashboard pages
- [ ] Apply theme and formatting
- [ ] Add slicers for interactivity
- [ ] Save and export
