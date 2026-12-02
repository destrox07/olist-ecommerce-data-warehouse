# Brazilian E-Commerce Data Warehouse

An end-to-end Data Engineering project that transforms raw Brazilian e-commerce data into a structured PostgreSQL data warehouse, enabling reliable business intelligence and analytical reporting.

The project uses the **Olist Brazilian E-Commerce Dataset** to build a multi-layer data platform with Python, PostgreSQL and SQL.

## Project Overview

This project demonstrates a complete analytical data pipeline:

- Extracting and ingesting raw CSV datasets using Python.
- Storing source data in a PostgreSQL raw layer.
- Cleaning, standardizing and validating data in a staging layer.
- Designing a dimensional data warehouse using a star schema.
- Building fact tables, dimension tables and analytical SQL views.
- Performing data quality checks and business analysis.

**Objective:** Build a reliable analytical foundation for understanding sales performance, customer behaviour, product performance, payments, reviews and delivery operations.

## Architecture

```mermaid
flowchart TD
    A["Olist Brazilian E-Commerce Dataset"] --> B["CSV Source Files"]
    B --> C["Python Data Ingestion"]
    C --> D[("PostgreSQL: Raw Layer")]
    D --> E["SQL Transformation"]
    E --> F[("Staging Layer")]
    F --> G["Dimensional Modelling"]
    G --> H[("Mart Layer")]
    H --> I["Analytical SQL Views"]
    I --> J["Power BI / BI Reporting"]
```

## Technology Stack

| Technology | Purpose |
|---|---|
| Python | Data ingestion and automation |
| Pandas | Data extraction and processing |
| PostgreSQL | Data warehouse and storage |
| SQL | Data transformation, modelling and analytics |
| SQLAlchemy | Python–PostgreSQL connectivity |
| Git & GitHub | Version control and documentation |
| Power BI | Planned business intelligence reporting |

## Dataset

Source: [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)

The dataset contains information about Brazilian e-commerce transactions, customers, sellers, products, payments, reviews and delivery operations.

**Source data inventory:**

| Dataset | Rows |
|---|---:|
| Customers | 99,441 |
| Geolocation | 1,000,163 |
| Orders | 99,441 |
| Order Items | 112,650 |
| Order Payments | 103,886 |
| Order Reviews | 99,224 |
| Products | 32,951 |
| Sellers | 3,095 |
| Product Category Translation | 71 |
| **Total** | **1,560,922** |

Raw CSV files are not included in this repository. Download them from Kaggle using the provided download script.

## Data Engineering Pipeline

### 1. Data Ingestion

Python and Pandas are used to:

- Read source CSV files.
- Connect to PostgreSQL using SQLAlchemy.
- Load source datasets into the raw schema.
- Process large files in chunks.
- Avoid reloading tables that already exist.

### 2. Raw Layer

The raw schema stores source data with minimal transformation.

Purpose:
- Preserve source information.
- Maintain traceability.
- Provide a foundation for downstream transformations.

### 3. Staging Layer

The staging schema prepares data for analytical modelling.

Transformations include:

- Standardizing text fields.
- Trimming unnecessary whitespace.
- Normalizing customer and seller location fields.
- Converting timestamp strings into PostgreSQL timestamps.
- Handling empty strings and missing values.
- Translating product categories into English.

### 4. Data Quality

SQL validation checks cover:

- Duplicate customer and order identifiers.
- Orders without matching customers.
- Invalid product prices.
- Negative or missing freight values.
- Invalid review scores.
- Order items without matching products or sellers.

The implemented checks returned zero detected issues.

### 5. Data Warehouse — Mart Layer

The mart schema contains dimensional tables and analytical fact tables.

**Dimension tables**

| Table | Description |
|---|---|
| `dim_customers` | Customer attributes |
| `dim_products` | Product and category attributes |
| `dim_sellers` | Seller attributes |
| `dim_date` | Calendar dimension |

**Fact tables**

| Table | Rows | Description |
|---|---:|---|
| `fact_orders` | 99,441 | Order-level information |
| `fact_order_items` | 112,650 | Product-level order transactions |
| `fact_payments` | 103,886 | Payment transactions |
| `fact_reviews` | 99,224 | Customer review information |

## Analytical SQL Views

Seven analytical views have been developed:

| View | Business purpose |
|---|---|
| `vw_sales_performance` | Overall sales KPIs |
| `vw_monthly_sales` | Monthly sales performance |
| `vw_monthly_sales_growth` | Month-over-month growth |
| `vw_customer_performance` | Customer spending and retention |
| `vw_product_performance` | Product category performance |
| `vw_delivery_performance` | Delivery speed and punctuality |
| `vw_customer_satisfaction` | Customer review analysis |

## Key Business Findings

The warehouse enables analysis of the following business metrics:

| Metric | Result |
|---|---:|
| Total orders | 99,441 |
| Orders represented in order items | 98,666 |
| Order items | 112,650 |
| Product revenue | €13,591,643.70 |
| Freight value | €2,251,909.54 |
| Total item value including freight | €15,843,553.24 |
| Average order value | €160.58 |
| Average customer review score | 4.09 / 5 |
| Positive reviews (4–5 stars) | 77.07% |
| Delivery on-time or early rate | 91.89% |

**Additional insights:**

- Health & Beauty is the highest-revenue product category.
- Returning customers spend approximately 1.92 times as much on average as one-time customers.
- November 2017 recorded the highest monthly revenue in the analysed data.
- Delivery performance analysis excludes orders without valid delivery dates.

*Note: Revenue metrics are calculated from order-item transactions. Orders without corresponding order-item records are not included in item-based sales calculations.*

## Project Structure

```text
olist-ecommerce-data-warehouse/
│
├── data/
│   └── raw/                     # Downloaded source CSV files (excluded from Git)
│
├── src/
│   ├── database.py              # PostgreSQL connection
│   ├── ingest.py                # Raw data ingestion
│   └── profile_data.py           # Dataset profiling
│
├── sql/
│   ├── staging.sql              # Staging transformations
│   ├── data_quality.sql         # Data validation
│   └── mart.sql                 # Warehouse modelling and analytics
│
├── docs/                        # Project documentation
├── logs/                        # Execution logs (excluded from Git)
├── tests/                       # Tests
│
├── download_data.py             # Dataset download helper
├── profiling_report.txt         # Dataset profiling report
├── .gitignore
└── README.md
```

## Getting Started

### Prerequisites

- Python 3.10+
- PostgreSQL
- Git
- Kaggle account and API credentials for downloading the dataset

### 1. Clone the repository

```bash
git clone https://github.com/destrox07/olist-ecommerce-data-warehouse.git
cd olist-ecommerce-data-warehouse
```

### 2. Create a virtual environment

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
```

### 3. Install dependencies

```bash
pip install pandas sqlalchemy psycopg2-binary python-dotenv kagglehub
```

### 4. Download the dataset

Configure your Kaggle API credentials, then run the dataset download script:

```bash
python download_data.py
```

Place the downloaded CSV files in:

```text
data/raw/
```

### 5. Configure PostgreSQL

Create the database:

```sql
CREATE DATABASE olist_warehouse;
```

Connect to `olist_warehouse` and create the schemas:

```sql
CREATE SCHEMA raw;
CREATE SCHEMA staging;
CREATE SCHEMA mart;
```

Create a `.env` file in the project root:

```env
DB_HOST=localhost
DB_PORT=5432
DB_NAME=olist_warehouse
DB_USER=postgres
DB_PASSWORD=your_password
```

Never commit `.env` or database credentials to GitHub.

### 6. Run data ingestion

```bash
python -m src.ingest
```

### 7. Build the warehouse

Execute the SQL scripts in PostgreSQL, in this order:

1. `sql/staging.sql`
2. `sql/data_quality.sql`
3. `sql/mart.sql`

The analytical views will then be available in the `mart` schema.

## Future Improvements

Planned enhancements:

- [ ] Add automated tests for ingestion and transformations.
- [ ] Introduce dbt for modular SQL transformations and testing.
- [ ] Implement Apache Airflow for workflow orchestration.
- [ ] Add incremental data loading and change tracking.
- [ ] Containerize the complete platform with Docker Compose.
- [ ] Build interactive Power BI dashboards.
- [ ] Explore cloud deployment using AWS services.

## Author

**Raed Hammouda**

Artificial Intelligence & Data Analytics Student | Aspiring Data Engineer

- GitHub: [@destrox07](https://github.com/destrox07)
- Location: Trieste, Italy

---

*Built as a practical Data Engineering portfolio project using a real-world e-commerce dataset.*