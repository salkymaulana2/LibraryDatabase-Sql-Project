# SI Perpustakaan - Database Management System

This repository contains the implementation of a comprehensive library information system database designed to manage collections, members, and transactions efficiently.

🚀 Project Overview

This project focuses on building a robust relational database schema to integrate various library operational units. It covers the entire development lifecycle from business rules analysis and ERD design to the implementation of advanced database features like triggers and stored procedures.

**Key Components:**
* **Database Schema:** Structured tables for Students (Mahasiswa), Admins, Books, and Loan Transactions.
* **Automated Logic:** Implementation of automatic fine calculation (Rp 25.000/day) using generated columns.
* **Data Integrity:** Constraints and triggers to ensure valid loan periods (14 days) and stock management.

**Main findings:**
* Normalization and proper ERD design significantly reduce data redundancy.
* Stored Procedures and Triggers improve operational efficiency by automating repetitive tasks.
* Integrated View systems provide quick access to complex reports like "Most Popular Books."

📂 Repository Contents

* `database_schema.sql`: Full DDL script for table creation and relationships.
* `stored_procedures_functions.sql`: Implementation of business logic (Fine calculation, loan processing).
* `dml_queries_reports.sql`: Collection of queries for data analysis and reporting.
* `Project_Report.pdf`: Detailed documentation of the system design and business rules.

⚙️ Technologies

* MySQL / MariaDB
* Relational Database Management System (RDBMS)
* SQL (DDL, DML, DCL)
* Database Design (ERD & Normalization)

👨‍💻 Author

**Salky Maulana**
Informatics Graduate — Universitas Amikom Yogyakarta
