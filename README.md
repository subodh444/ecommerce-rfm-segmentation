#  E-Commerce Customer Segmentation — RFM Analytics

![Python](https://img.shields.io/badge/Python-3.13-blue)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-18-blue)
![PowerBI](https://img.shields.io/badge/Power%20BI-Dashboard-yellow)
![Status](https://img.shields.io/badge/Status-Complete-green)

##  Business Problem
The marketing department needs to grow revenue on a flat budget.
They send the same generic email to all 5,878 customers — wasting
spend on low-value segments while ignoring at-risk high-value customers.

##  Solution
RFM Analysis + K-Means Clustering to segment customers into 7 groups
and assign targeted marketing actions to each.

##  Key Findings

| Metric | Value |
|---|---|
| Total Revenue | £17.74M |
| Total Customers | 5,878 |
| Champions Revenue Share | 68.4% |
| Revenue at Risk | £1,018,867 |
| At-Risk Customers | 227 |
| Repeat Buyer Revenue | 96.8% |
| UK Revenue Concentration | 83% |

##  Project Structure
```
notebooks/   → Python analysis (cleaning, RFM, K-Means, charts)
sql/         → PostgreSQL schema, business queries, Power BI views
data/        → Processed segment outputs
report/      → Full LaTeX analytical report
powerbi/     → Power BI dashboard (.pbix)
```

##  Tech Stack
- **Python** — pandas, numpy, scikit-learn, matplotlib, seaborn
- **PostgreSQL 18** — pgAdmin, SQLAlchemy, 6 Power BI views
- **Power BI** — 4-page interactive dashboard
- **LaTeX** — Professional PDF report with TikZ charts

## Dashboard Pages
1. Executive Overview — KPIs, revenue trend, segment donut
2. Customer Segments — Bar chart, scatter plot, summary table
3. At-Risk Win-Back — Urgency breakdown, priority list
4. Geography — Bubble map, country revenue table



### 1. Clone the repo
```bash
git clone https://github.com/subodh444/ecommerce-rfm-segmentation.git
cd ecommerce-rfm-segmentation
```

### 2. Install dependencies
```bash
pip install pandas numpy scikit-learn matplotlib seaborn sqlalchemy psycopg2-binary python-dotenv jupyter
```

### 3. Create .env file
```
DB_USER=postgres
DB_PASSWORD=yourpassword
DB_HOST=localhost
DB_PORT=5432
DB_NAME=ecommerce_rfm
```

### 4. Run the notebook
```bash
jupyter notebook notebooks/retail.ipynb
```

### 5. Set up PostgreSQL
Run SQL files in order in pgAdmin:
- sql/01_schema.sql
- sql/03_business_queries.sql
- sql/04_powerbi_views.sql

##  Business Impact
- Identified **£1.02M revenue at risk** from 227 churning customers
- Proved Pareto: top 20% customers = **77.3% of revenue**
- Built **7-segment action plan** without increasing marketing budget
- Created automated win-back criteria saving estimated **459K net**