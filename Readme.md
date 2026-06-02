# 🛒 E-Commerce Sales Analytics — Olist Brazil

A complete end-to-end data analytics project analyzing **100,000+ orders** from Brazil's largest e-commerce platform using **SQL, Python, and Tableau**.

---

#📊 Live Dashboard

🔗 **[View Interactive Tableau Dashboard](YOUR_TABLEAU_PUBLIC_LINK_HERE)**

> Replace the link above with your actual Tableau Public URL after publishing

---

## 📁 Project Structure

```
olist-ecommerce-analytics/
│
├── data/                   
│   └── README_data.txt         # Instructions to download dataset from Kaggle
│
├── sql/
│   ├── insert.sql     # CREATE TABLE scripts for all 9 tables
│   └── EDA.sql          # CTEs, Window Functions, CTAS queries
│
├── python/
│   └── python_analysis.py        # Data cleaning, EDA, RFM, K-Means clustering
│
├── charts/
│   ├── chart1_monthly_revenue.png
│   ├── chart2_top_categories.png
│   ├── chart3_orders_by_state.png
│   ├── chart4_payment_methods.png
│   ├── chart5_delivery_performance.png
│   ├── chart6_review_scores.png
│   ├── chart7_avg_price_category.png
│   ├── chart8_seller_states.png
│   ├── chart9_rfm_segments.png
│   ├── chart10_elbow_method.png
│   └── chart11_kmeans_clusters.png
│
└── README.md
```

---

## 🎯 Project Objective

To analyze customer behavior, sales trends, delivery performance, and segment customers using RFM analysis on Brazil's Olist e-commerce dataset — and present insights through an interactive dashboard.

**Business questions answered:**
- Which product categories generate the most revenue?
- Which Brazilian states have the highest order volume?
- How many orders are delivered on time vs late?
- Who are the most valuable customers? (RFM Segmentation)
- What payment methods do customers prefer?
- How has monthly revenue trended over time?

---

## 🗂️ Dataset

| Source | Kaggle — Brazilian E-Commerce Public Dataset by Olist |
|--------|-------------------------------------------------------|
| Link | https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce |
| Tables | 9 CSV files |
| Size | 100,000+ orders, 32,000+ products, 3,000+ sellers |
| Period | 2016 – 2018 |

**Tables used:**
- olist_orders_dataset.csv
- olist_order_items_dataset.csv
- olist_customers_dataset.csv
- olist_products_dataset.csv
- olist_sellers_dataset.csv
- olist_order_payments_dataset.csv
- olist_order_reviews_dataset.csv
- olist_geolocation_dataset.csv
- product_category_name_translation.csv

---

## 🛠️ Tools & Technologies

| Tool | Purpose |
|------|---------|
| **PostgreSQL + pgAdmin 4** | Database setup, data import, SQL analysis |
| **Python 3** | Data cleaning, EDA, RFM analysis, clustering |
| **Pandas** | Data manipulation and merging |
| **Matplotlib + Seaborn** | Exploratory data visualizations |
| **Scikit-learn** | K-Means clustering, StandardScaler |
| **Tableau Public** | Interactive dashboard and publishing |

---

## 🗄️ SQL Analysis Highlights

All queries written and executed in **PostgreSQL via pgAdmin 4**.

### Tables Created
- 9 raw data tables imported from CSV
- 4 summary tables created using **CTAS (Create Table As Select)**

### Advanced SQL Techniques Used

**CTEs — Common Table Expressions**
```sql
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', o.order_purchase_timestamp) AS month,
        COUNT(DISTINCT o.order_id)                       AS total_orders,
        ROUND(SUM(oi.price), 2)                          AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status = 'delivered'
    GROUP BY 1
)
SELECT month, revenue,
    ROUND((revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100, 2) AS growth_pct
FROM monthly_revenue;
```

**Window Functions**
```sql
-- Rank product categories by revenue within each state
RANK() OVER (PARTITION BY seller_state ORDER BY SUM(price) DESC)
```

**CTAS — Summary tables for Tableau**
```sql
CREATE TABLE sales_monthly_summary AS
SELECT DATE_TRUNC('month', order_purchase_timestamp) AS month,
       COUNT(DISTINCT order_id)                       AS total_orders,
       ROUND(SUM(price), 2)                           AS revenue
FROM orders
JOIN order_items USING (order_id)
WHERE order_status = 'delivered'
GROUP BY 1;
```

---

## 🐍 Python Analysis Highlights

### Libraries Used
```python
pandas, numpy, matplotlib, seaborn, scikit-learn
```

### Steps Performed

**1. Data Cleaning**
- Converted 5 date columns from string to datetime format
- Handled 610 missing product category values
- Added calculated columns: delivery_days, delivery_status, order_month

**2. Master DataFrame**
- Merged all 9 tables into one dataframe (114,092 rows × 37 columns)
- Filtered to 110,840 delivered orders for analysis

**3. EDA — 8 Charts Generated**
- Monthly revenue trend with dual axis
- Top 10 product categories by revenue
- Orders distribution by Brazilian state
- Payment method breakdown
- Delivery on-time vs late analysis
- Review score distribution
- Average price per category
- Seller state performance

**4. RFM Analysis**
- Scored 93,358 unique customers on Recency, Frequency, Monetary (1–5 scale)
- Assigned 7 segment labels

| Segment | Customers |
|---------|-----------|
| Loyal Customers | 27,327 |
| At Risk | 22,230 |
| New Customers | 14,984 |
| Needs Attention | 11,616 |
| Lost Customers | 6,472 |
| Champions | 6,458 |
| Potential Loyalists | 4,271 |

**5. K-Means Clustering**
- Used Elbow Method to determine optimal K = 4
- Applied StandardScaler before clustering
- Grouped customers into: Champions, Loyal/Active, Regular Buyers, Inactive/Lost

```python
from sklearn.cluster import KMeans
from sklearn.preprocessing import StandardScaler

scaler = StandardScaler()
rfm_scaled = scaler.fit_transform(rfm[['recency', 'frequency', 'monetary']])

kmeans = KMeans(n_clusters=4, random_state=42, n_init=10)
rfm['Cluster'] = kmeans.fit_predict(rfm_scaled)
```

---

## 📈 Tableau Dashboard

**4 interactive charts in one dashboard:**

| Chart | Type | Insight |
|-------|------|---------|
| Monthly Revenue Trend | Dual-axis Line Chart | Revenue and order volume over time |
| Top 10 Categories | Horizontal Bar Chart | Best performing product categories |
| State Revenue Map | Filled Map | Geographic distribution across Brazil |
| Customer Segments | Pie Chart | RFM-based customer breakdown |

**Interactive features:**
- Click any state on the map → all charts filter to that state
- Click any category → dashboard updates across all views

🔗 **https://public.tableau.com/app/profile/swapnil.salunke/viz/Dashboard_17803053099630/Dashboard1**

---

## 💡 Key Business Insights

- **Health & Beauty** is the top revenue-generating category
- **São Paulo (SP)** accounts for the highest order volume by far
- **93% of orders** are delivered on time with a median delivery time of 12 days
- **Credit card** is the dominant payment method (74% of transactions)
- Only **3% of customers** are repeat buyers — strong opportunity for loyalty programs
- **Champions segment** (6,458 customers) drive disproportionately high revenue

---

## ⚙️ How to Run This Project

**1. Database Setup**
```
- Install PostgreSQL and pgAdmin 4
- Create a database named: olist_ecommerce
- Run sql/insert.sql to create all 9 tables
- Import each CSV file into its corresponding table
- Run sql/EDA.sql for all analysis queries
```

**2. Python Setup**
```bash
pip install pandas numpy matplotlib seaborn scikit-learn
```
- Open python/olist_python_analysis.py in Jupyter Notebook
- Update the PATH variable to your local CSV folder
- Run all cells in order

**3. Tableau**
- Open Tableau Public
- Connect to the CSV files exported from SQL
- Or view the live dashboard at the link above

---

## 👤 Author

**Swapnil Salunke**

📧 salunkeswapnil264@gmail.com 
🔗 https://www.linkedin.com/in/swapnil-salunke-9971712b2/
🔗 https://public.tableau.com/app/profile/swapnil.salunke/viz/Dashboard_17803053099630/Dashboard1 
🐙 https://github.com/swap-13
