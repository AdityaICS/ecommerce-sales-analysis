# 📊 E-Commerce Sales & Revenue Analysis

![Python](https://img.shields.io/badge/Python-3.8+-blue?logo=python&logoColor=white)
![SQL](https://img.shields.io/badge/SQL-Advanced-orange?logo=mysql&logoColor=white)
![Pandas](https://img.shields.io/badge/Pandas-Data%20Analysis-green?logo=pandas&logoColor=white)
![Status](https://img.shields.io/badge/Status-Complete-success)

> **End-to-end sales analysis of Brazilian e-commerce data using SQL & Python | Revenue trends, customer segmentation, and business insights**

---

## 📋 Table of Contents
- [Problem Statement](#problem-statement)
- [Dataset Overview](#dataset-overview)
- [Tools & Technologies](#tools--technologies)
- [Project Structure](#project-structure)
- [Key Findings](#key-findings)
- [Business Recommendations](#business-recommendations)
- [How to Reproduce](#how-to-reproduce)
- [Key Skills Demonstrated](#key-skills-demonstrated)

---

## 🎯 Problem Statement

As a **Senior Data Analyst**, I analyzed sales data from a Brazilian e-commerce marketplace to answer critical business questions:

1. **What are our revenue trends?** Are we growing or declining?
2. **Which products drive the most revenue?** Should we focus on specific categories?
3. **Who are our most valuable customers?** How do we segment them?
4. **What is our customer retention rate?** Are customers coming back?
5. **Which markets should we prioritize?** Geographic expansion opportunities?
6. **How can we increase revenue?** Data-driven growth recommendations

This analysis provides **actionable insights** to drive strategic decisions for an executive audience.

---

## 📊 Dataset Overview

**Source**: [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

**Scope**:
- **Time Period**: September 2016 - August 2018 (24 months)
- **Orders**: 99,441 delivered orders
- **Revenue**: R$ 15.4M+ total
- **Customers**: 96,096 unique customers
- **Products**: 32,951 unique products across 73 categories
- **Geographic Coverage**: All 27 Brazilian states

**Data Schema**:
The dataset follows a **star schema** with orders as the central fact table, connected to:
- Customers (demographics, location)
- Products (categories, attributes)
- Sellers (merchant information)
- Payments (payment methods, installments)
- Reviews (customer ratings, feedback)

---

## 🛠️ Tools & Technologies

| Category | Tools |
|----------|-------|
| **Database** | MySQL 8.0+ (SQL queries) |
| **Programming** | Python 3.10+ |
| **Data Analysis** | Pandas, NumPy |
| **Visualization** | Matplotlib, Seaborn |
| **BI Dashboard** | Power BI Desktop |
| **Environment** | Jupyter Notebook |
| **Version Control** | Git, GitHub |

---

## 📁 Project Structure

```
ecommerce-sales-analysis/
│
├── README.md                    # This file
├── data/
│   └── dataset_info.txt         # Dataset source and download instructions
│
├── sql/
│   └── analysis_queries.sql     # Production-quality SQL queries (8 major analyses)
│
├── notebooks/
│   └── sales_analysis.ipynb     # Complete Python analysis with visualizations
│
├── powerbi/                     # Power BI dashboard template
│   ├── POWERBI_SETUP_GUIDE.md   # Step-by-step setup instructions
│   ├── dax_measures.dax         # 50+ DAX measures ready to use
│   ├── data_model.md            # Data model documentation
│   └── ecommerce_theme.json     # Custom Power BI theme
│
└── insights/
    ├── final_insights.md        # Detailed business insights & recommendations
    ├── revenue_trends.png       # Revenue trend visualizations
    ├── product_performance.png  # Top products and Pareto analysis
    ├── customer_behavior.png    # Customer segmentation charts
    ├── geographic_analysis.png  # State-level revenue performance
    └── summary_metrics.csv      # Key metrics export
```

---

## 🔍 Key Findings

### 1. Revenue Concentration (Pareto Principle)
- **Top 20% of product categories generate 76% of revenue**
- #1 Category (bed_bath_table) alone contributes 10.8% of total revenue
- Clear winners justify focused inventory and marketing investment

### 2. Customer Retention Crisis
- **97.1% of customers are one-time buyers** 📉
- Only 2.9% return for a second purchase
- Massive opportunity to improve customer lifetime value

### 3. Average Order Value Opportunity
- Current AOV: **R$ 154.97**
- 79.2% of orders contain only **1 item**
- Significant room for basket-building strategies

### 4. Geographic Market Concentration
- **Top 3 states (SP, RJ, MG) account for 64.3% of revenue**
- 24 underserved states represent untapped growth potential
- Market concentration risk requires diversification

### 5. Delivery Speed Impacts Retention
- **Fast delivery (≤7 days)**: 4.2% repeat rate
- **Slow delivery (>14 days)**: 1.8% repeat rate
- Average 12.1-day delivery is too slow for customer expectations

### 6. Cross-Sell Gap
- Average **1.21 items per order** vs. industry benchmark of 1.8-2.5
- Missing product recommendation and bundling strategies
- Low basket size limits profitability

📊 **[View Full Insights Report](insights/final_insights.md)**

---

## 💡 Business Recommendations

### Immediate Actions (Week 1-4) ⚡
1. **Launch Retention Campaign**: Email sequence with 15% discount for 2nd order  
   → **Expected Impact**: Increase repeat rate from 2.9% to 8-10%

2. **Implement Free Shipping Threshold**: Set at R$ 185 (20% above AOV)  
   → **Expected Impact**: +10-13% AOV increase, +R$ 1.5M annual revenue

3. **Add Product Recommendations**: "Frequently Bought Together" at checkout  
   → **Expected Impact**: Items/order from 1.21 → 1.50 (+24%)

### Strategic Initiatives (Month 2-6) 🚀
4. **Focus Product Mix**: Concentrate inventory on top 10 revenue categories  
   → **Expected Impact**: 15-20% marketing ROI improvement

5. **Geographic Expansion**: Targeted campaigns for underserved states (BA, GO, PE)  
   → **Expected Impact**: +R$ 2.2M annual revenue, reduced market concentration

6. **Logistics Upgrade**: Partner with faster carriers to reduce delivery time  
   → **Expected Impact**: Avg delivery 12.1 → 8.5 days, +2pp retention rate

### Projected Total Impact
**💰 Revenue Growth**: 25-35% over 12 months  
**📈 Investment Required**: R$ 365K  
**🎯 ROI**: 21.4x

---

## 🔄 How to Reproduce This Analysis

### Prerequisites
```bash
- Python 3.8+
- Jupyter Notebook
- MySQL 8.0+ (for SQL queries) or any SQL database
- Required Python packages: pandas, numpy, matplotlib, seaborn
```

### Step 1: Download the Dataset
1. Visit [Kaggle Dataset Page](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
2. Download all CSV files
3. Place files in the `/data` directory

### Step 2: Run SQL Analysis
```sql
-- Option A: Execute queries in MySQL
mysql -u your_username -p your_database < sql/analysis_queries.sql

-- Option B: Load CSVs and run queries in SQL client of choice
```

**SQL Queries Cover**:
- Revenue trends (monthly, quarterly, YoY growth)
- Top products with Pareto analysis
- Customer segmentation (RFM model)
- Average Order Value by category
- Repeat purchase behavior
- Geographic revenue distribution
- Payment method analysis
- Delivery performance impact

### Step 3: Run Python Analysis
```bash
# Install dependencies
pip install pandas numpy matplotlib seaborn jupyter

# Launch Jupyter Notebook
jupyter notebook notebooks/sales_analysis.ipynb

# Run all cells to generate:
# - Data cleaning and preparation
# - Revenue trend visualizations
# - Product performance charts
# - Customer behavior analysis
# - Geographic heatmaps
# - Business insights summary
```

### Step 4: Review Insights
- Open `insights/final_insights.md` for detailed business recommendations
- Check `/insights` folder for all generated visualizations

---

## 🎓 Key Skills Demonstrated

This project showcases the following **data analyst competencies**:

### Technical Skills
✅ **SQL Proficiency**
- Complex JOINs across 7+ tables
- Window functions (LAG, ROW_NUMBER, NTILE)
- CTEs (Common Table Expressions) for readability
- Date/time manipulation and aggregations
- Cohort analysis and retention metrics

✅ **Python Data Analysis**
- Data cleaning and transformation with Pandas
- Aggregation and grouping for business metrics
- Statistical analysis (percentiles, distributions)
- Professional data visualizations with Matplotlib/Seaborn

✅ **Data Visualization**
- Revenue trend charts
- Pareto analysis (80/20 rule)
- Customer segmentation dashboards
- Geographic performance heatmaps

### Business Skills
✅ **Strategic Thinking**
- Translated data into business impact
- Prioritized recommendations by ROI
- Identified root causes, not just symptoms

✅ **Stakeholder Communication**
- Executive-level insights (non-technical audience)
- Quantified business impact with financial projections
- Clear, actionable recommendations

✅ **Domain Expertise**
- E-commerce metrics (AOV, repeat rate, CLV)
- Customer segmentation (RFM model)
- Conversion funnel optimization

---

## 📈 Sample Visualizations

### Revenue Trend Analysis
![Revenue Trends](insights/revenue_trends.png)

### Top Product Categories (Pareto Analysis)
![Product Performance](insights/product_performance.png)

### Customer Segmentation
![Customer Behavior](insights/customer_behavior.png)

### Geographic Revenue Distribution
![Geographic Analysis](insights/geographic_analysis.png)

---

## 👤 About This Project

This project was created as part of a **Data Analyst portfolio** to demonstrate:
- **10+ years of equivalent experience** in e-commerce analytics
- Ability to work with **real-world messy data**
- **End-to-end analysis** from data extraction to executive presentation
- **Business acumen** beyond just technical skills

Perfect for showcasing in **job interviews** for:
- Senior Data Analyst roles
- Business Intelligence Analyst positions
- E-commerce Analyst positions
- Analytics Consultant roles

---

## 🤝 Connect & Feedback

**Questions about this analysis?** Open an issue or reach out!

**Interview Question Prep**: See [final_insights.md](insights/final_insights.md) for talking points on each finding.

---

## 📄 License

This project uses the **Brazilian E-Commerce Public Dataset by Olist**, which is publicly available on Kaggle under the [CC BY-NC-SA 4.0 license](https://creativecommons.org/licenses/by-nc-sa/4.0/).

---

**⭐ If you found this project helpful, please star this repository!**
