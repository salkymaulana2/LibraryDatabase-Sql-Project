#  Library Management System — MySQL Database

> **A relational database system for managing university library operations — book loans, stock control, fine calculation, and reporting — built with MySQL.**

---

##  Project Overview

This project designs and implements a full relational database for a university library, covering everything from schema design and business rules to automation via triggers, stored procedures, functions, and views. Built as a university assignment using MySQL/MariaDB.

---

##  Repository Structure

```
LibraryDatabase-Sql-Project/
│
├── Library-DatabaseProject.sql    # Full schema, data, procedures, triggers, and views
├── Untitled Diagram.drawio.png    # ERD diagram
└── README.md
```

---

##  Database Schema

5 tables forming the core relational model:

| Table | Description |
|---|---|
| `mahasiswa` | Student members (21 records) |
| `admin` | Library staff accounts |
| `judul` | Book titles with category, author, publisher, stock |
| `buku` | Individual physical book copies (each title can have multiple copies) |
| `peminjaman` | Loan transactions — links student, book copy, and admin |

**Foreign key relationships:** `buku` → `judul` · `peminjaman` → `mahasiswa`, `buku`, `admin`

---

##  Business Logic Implemented

### Generated Columns (Automatic, no code needed)
The `peminjaman` table auto-computes three columns on every insert:
- `batas_waktu` — due date, always 14 days from `tgl_pinjam`
- `status` — `'Dipinjam'` / `'Terlambat'` / `'Selesai'` based on return date vs. due date
- `denda` — late fine at **Rp 25,000/day** calculated as `(days overdue) × 25000`

### Triggers
| Trigger | Event | Action |
|---|---|---|
| `check_stok_sebelum_peminjaman` | BEFORE INSERT on loans | Blocks the loan if book stock is 0 |
| `update_stok_after_peminjaman` | AFTER INSERT on loans | Decrements stock by 1 on each new loan |
| `update_buku_populer` | AFTER INSERT on loans | Updates the popular books view |

### Stored Procedures
| Procedure | Purpose |
|---|---|
| `InsertPeminjaman` | Inserts a new loan record |
| `sp_kembalikan_buku` | Processes a book return — calculates fine and updates status |
| `sp_tambah_buku` | Adds a new physical book copy |

### Functions
| Function | Returns |
|---|---|
| `HitungDenda(tgl_kembali, batas_waktu)` | Fine amount in Rupiah |
| `BukuSeringDipinjam()` | Book code of the most borrowed title |
| `fn_cek_status_peminjaman(kd_pinjam)` | Loan status string |

### Views
| View | Purpose |
|---|---|
| `vw_buku_populer` | Books borrowed more than once, ranked by borrow count |
| `vw_buku_terlambat` | All overdue loans with student name, title, and fine |
| `vw_laporan_peminjaman_mahasiswa` | Full loan history per student with status |

---

##  Setup Instructions

1. Open **phpMyAdmin** or **MySQL Workbench**
2. Create a new database (e.g. `library_db`)
3. Import `Library-DatabaseProject.sql` — this creates all tables, inserts sample data, and sets up all procedures, triggers, functions, and views automatically

---

##  Tech Stack

- **Database:** MySQL / MariaDB
- **Tool:** phpMyAdmin
- **Concepts:** Relational Schema Design, ERD, Normalization, DDL & DML, Generated Columns, Triggers, Stored Procedures, User-Defined Functions, Views, Foreign Key Constraints
