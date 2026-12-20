# Nexora — E-Commerce Relational Database (DBMS Lab Project)

A 12-table MySQL InnoDB relational database designed for the **Nexora** e-commerce management platform.

**Team:** Yash Sorathiya (25BCB015) & Parv Doshi (25BCB014)  
**Course:** Database Management Systems (B.Tech CSBS, PDEU)

## Repository Contents

| Path | Description |
| :--- | :--- |
| `diagrams/Nexora_ER_Diagram1.pdf` | Chen notation ER diagram (12 entities, 13 relationships) |
| `diagrams/Nexora_Relational_Schema.png` | Relational schema diagram mapping primary and foreign keys |
| `sql/nexora_schema.sql` | MySQL InnoDB DDL (`CREATE TABLE`, `CHECK`, `UNIQUE`, FK constraints, indexes) |
| `sql/nexora_seed.sql` | Synthetic demonstration dataset |
| `sql/nexora_queries.sql` | 10 demo SQL queries (joins, aggregations, subqueries, `LEFT JOIN`, transactional rollback) |
| `docs/Nexora_Project_Report_25bcb015 & 25bcb014.pdf` | Full DBMS project report |
| `docs/NEXORA_FINAL_DBMS2.pptx` | Final project presentation deck |

## Database Tables
`users`, `sellers`, `categories`, `products`, `listings`, `cart_items`, `orders`, `order_items`, `payments`, `reviews`, `returns`, `preferences`

## Setup (MySQL / XAMPP / MySQL Workbench)
1. Create a new database:
   ```sql
   CREATE DATABASE nexora;
   USE nexora;
   ```
2. Run the scripts in order:
   ```bash
   mysql -u root -p nexora < sql/nexora_schema.sql
   mysql -u root -p nexora < sql/nexora_seed.sql
   mysql -u root -p nexora < sql/nexora_queries.sql
   ```
