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
