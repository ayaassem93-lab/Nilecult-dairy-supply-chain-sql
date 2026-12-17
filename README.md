# NileCult Dairy Factory: Supply Chain SQL Capstone

SQL Server project: database design with business-rule constraints,
plus 24 analytical queries for a fictional Egyptian yoghurt manufacturer.

## Database diagram
![ERD](erd.png)

## What's inside
- `01_nilecult_ddl.sql`: creates the 10-table database with
  PRIMARY KEY, FOREIGN KEY, UNIQUE, CHECK, and DEFAULT constraints
- `02_nilecult_24_business_questions.sql`: 24 queries
  (7 easy, 8 medium, 9 hard)

## Techniques used
JOINs, GROUP BY / HAVING, subqueries, CTEs, and window functions
(ROW_NUMBER, RANK, DENSE_RANK, running totals)

## Key learnings
- Join fan-out inflates numbers if aggregated at the wrong level
- NULL is treated differently by WHERE and CHECK
- A CHECK constraint cannot reference another table

## Note
The dataset was supplied with the course project, so the load file
is not included here. Company and names are fictional.


---

## 📊 Power BI Dashboard & Data Modeling

### 🗄️ Data Model (Star & Snowflake Schema)
The data warehouse consists of **8 interconnected tables** modeling procurement orders, suppliers, raw materials, batch usage, production lines, quality inspections, and customer dispatches.

![Cover](NileCult_Images/01_Cover.png)

![Data Model](NileCult_Images/02_Data_Model.png)

---

### 📈 Dashboard Pages & Key Insights

#### 1. Executive Overview
High-level KPIs monitoring total procurement spend (**34.25bn**), actual production output (**107.49M Kg**), yield efficiency (**97.98%**), capacity utilization (**27.07%**), and delivery performance (**95.98%**).
![Executive Overview](NileCult_Images/03_Executive_Overview.png)

#### 2. Procurement & Suppliers
Evaluates supplier fill rates (**97.79%**), open purchase orders, freight costs, and material shortages against a **5% max accepted gap** threshold.
![Procurement and Suppliers](NileCult_Images/04_Procurement_Suppliers.png)

#### 3. Production & Yield
Tracks monthly planned vs. actual production volumes across 4 production lines, highlighting material cost variances (**7.44M** in 2026) and product family reject rates.
![Production and Yield](NileCult_Images/05_Production_Yield.png)

#### 4. Quality Control
Monitors **100K inspections** across Incoming Milk, In-Process, and Finished Products, tracking pH levels (**6.70**), temperature (**4.61°C**), bacteria CFU trends, and dairy farm failure rates.
![Quality Control](NileCult_Images/06_Quality_Control.png)

#### 5. Dispatch & Distribution
Analyzes **21M dispatched cases**, return rates (**4.02%**), cold-chain dispatch temperatures (**4.8°C**), batch-to-dispatch turnaround time (**82.50 hrs**), and distributor performance.
![Dispatch and Distribution](NileCult_Images/07_Dispatch_Distribution.png)

---

## 🛠️ Tools & Techniques Used
* **SQL Server:** Database design, business-rule constraints, data cleaning, and 24 analytical queries.
* **Power BI & DAX:** Star schema modeling, dynamic KPIs, cumulative failure calculations, conditional formatting, custom chiclet slicers, and cross-page filtering.
