# Power BI Data Model
## E-Commerce Sales Analysis

---

## 📊 Table Overview

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              FACT TABLE                                          │
│  ┌─────────────────────────────────────────────────────────────────────────┐   │
│  │                         OrderItems                                       │   │
│  │  • order_id (FK)        • seller_id (FK)      • price                   │   │
│  │  • order_item_id        • shipping_limit_date • freight_value           │   │
│  │  • product_id (FK)                                                       │   │
│  └─────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘

┌──────────────────────────────── DIMENSION TABLES ─────────────────────────────────┐
│                                                                                    │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐                   │
│  │     Orders      │  │    Customers    │  │    Products     │                   │
│  │  • order_id (PK)│  │  • customer_id  │  │  • product_id   │                   │
│  │  • customer_id  │  │  • unique_id    │  │  • category     │                   │
│  │  • status       │  │  • zip_code     │  │  • weight       │                   │
│  │  • timestamps   │  │  • city/state   │  │  • dimensions   │                   │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘                   │
│                                                                                    │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐                   │
│  │    Payments     │  │     Sellers     │  │  DateTable      │                   │
│  │  • order_id (FK)│  │  • seller_id    │  │  • Date (PK)    │                   │
│  │  • type         │  │  • zip_code     │  │  • Year/Month   │                   │
│  │  • installments │  │  • city/state   │  │  • Quarter/Week │                   │
│  │  • value        │  │                 │  │  • Weekday      │                   │
│  └─────────────────┘  └─────────────────┘  └─────────────────┘                   │
└───────────────────────────────────────────────────────────────────────────────────┘
```

---

## 🔗 Relationships

| From Table | From Column | To Table | To Column | Cardinality | Direction |
|------------|-------------|----------|-----------|-------------|-----------|
| OrderItems | order_id | Orders | order_id | Many:1 | Single |
| OrderItems | product_id | Products | product_id | Many:1 | Single |
| OrderItems | seller_id | Sellers | seller_id | Many:1 | Single |
| Orders | customer_id | Customers | customer_id | Many:1 | Single |
| Orders | order_id | Payments | order_id | 1:Many | Single |
| Products | product_category_name | CategoryTranslation | product_category_name | Many:1 | Single |
| Orders | order_purchase_timestamp | DateTable | Date | Many:1 | Single |

---

## 📅 Date Table (Power Query M Code)

```powerquery
let
    StartDate = #date(2016, 9, 1),
    EndDate = #date(2018, 8, 31),
    NumberOfDays = Duration.Days(EndDate - StartDate) + 1,
    DateList = List.Dates(StartDate, NumberOfDays, #duration(1, 0, 0, 0)),
    DateTable = Table.FromList(DateList, Splitter.SplitByNothing(), {"Date"}, null, ExtraValues.Error),
    ChangedType = Table.TransformColumnTypes(DateTable, {{"Date", type date}}),
    AddYear = Table.AddColumn(ChangedType, "Year", each Date.Year([Date]), Int64.Type),
    AddMonth = Table.AddColumn(AddYear, "Month", each Date.Month([Date]), Int64.Type),
    AddMonthName = Table.AddColumn(AddMonth, "Month Name", each Date.MonthName([Date]), type text),
    AddQuarter = Table.AddColumn(AddMonthName, "Quarter", each Date.QuarterOfYear([Date]), Int64.Type),
    AddQuarterName = Table.AddColumn(AddQuarter, "Quarter Name", each "Q" & Text.From(Date.QuarterOfYear([Date])), type text),
    AddWeekOfYear = Table.AddColumn(AddQuarterName, "Week of Year", each Date.WeekOfYear([Date]), Int64.Type),
    AddDayOfWeek = Table.AddColumn(AddWeekOfYear, "Day of Week", each Date.DayOfWeek([Date], Day.Monday) + 1, Int64.Type),
    AddDayName = Table.AddColumn(AddDayOfWeek, "Day Name", each Date.DayOfWeekName([Date]), type text),
    AddYearMonth = Table.AddColumn(AddDayName, "Year-Month", each Text.From([Year]) & "-" & Text.PadStart(Text.From([Month]), 2, "0"), type text),
    AddIsWeekend = Table.AddColumn(AddYearMonth, "Is Weekend", each if [Day of Week] >= 6 then true else false, type logical)
in
    AddIsWeekend
```

---

## 📋 Column Details

### Orders Table
| Column | Type | Description |
|--------|------|-------------|
| order_id | Text | Primary key |
| customer_id | Text | FK to Customers |
| order_status | Text | delivered, shipped, cancelled, etc. |
| order_purchase_timestamp | DateTime | Order placed time |
| order_approved_at | DateTime | Payment approved time |
| order_delivered_carrier_date | DateTime | Handed to carrier |
| order_delivered_customer_date | DateTime | Customer received |
| order_estimated_delivery_date | DateTime | Estimated delivery |

### OrderItems Table
| Column | Type | Description |
|--------|------|-------------|
| order_id | Text | FK to Orders |
| order_item_id | Integer | Sequential item number |
| product_id | Text | FK to Products |
| seller_id | Text | FK to Sellers |
| price | Decimal | Item price (BRL) |
| freight_value | Decimal | Shipping cost (BRL) |
| shipping_limit_date | DateTime | Shipping deadline |

### Customers Table
| Column | Type | Description |
|--------|------|-------------|
| customer_id | Text | Primary key |
| customer_unique_id | Text | De-duplicated customer |
| customer_zip_code_prefix | Text | 5-digit zip code |
| customer_city | Text | City name |
| customer_state | Text | 2-letter state code |

### Products Table
| Column | Type | Description |
|--------|------|-------------|
| product_id | Text | Primary key |
| product_category_name | Text | Portuguese category |
| product_name_length | Integer | Title character count |
| product_description_length | Integer | Description length |
| product_photos_qty | Integer | Number of photos |
| product_weight_g | Integer | Weight in grams |
| product_length_cm | Integer | Length in cm |
| product_height_cm | Integer | Height in cm |
| product_width_cm | Integer | Width in cm |

---

## ⚙️ Calculated Columns (Add in Power Query)

### Orders Table
```powerquery
// Delivery Days
= Duration.Days([order_delivered_customer_date] - [order_purchase_timestamp])

// Delivery Status
= if [Delivery Days] <= 7 then "Fast" 
  else if [Delivery Days] <= 14 then "Normal" 
  else "Slow"

// On Time Delivery
= if [order_delivered_customer_date] <= [order_estimated_delivery_date] then true else false
```

### OrderItems Table
```powerquery
// Line Total
= [price] + [freight_value]
```

---

## 🎯 Best Practices Applied

1. **Star Schema**: Central fact table (OrderItems) with dimension tables
2. **Date Table**: Dedicated calendar for time intelligence
3. **Single Direction**: All relationships flow one way (no ambiguity)
4. **Proper Keys**: Clear primary/foreign key relationships
5. **Calculated Columns**: Pre-compute common transformations
