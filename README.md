# Oracle PL/SQL Practical Work

Academic project completed as part of the Database and PL/SQL module at ENSA Béni Mellal.

## Overview

This project demonstrates the fundamental concepts of Oracle PL/SQL through a series of practical exercises covering procedural programming, data manipulation, cursor management, exception handling, procedures, and functions.

The work is based on a simplified employee management database consisting of the tables `EMP` and `DEPT`.

---

## Features

### Data Definition & Management
- Creation of relational tables (`EMP`, `DEPT`)
- Primary and foreign key constraints
- Data insertion and transaction management
- Database initialization scripts

### PL/SQL Fundamentals
- Variables and constants
- `%TYPE` and `%ROWTYPE`
- Conditional statements (`IF`, `CASE`)
- Loops (`LOOP`, `WHILE`, `FOR`)
- String concatenation and output formatting

### SQL Integration
- `SELECT INTO`
- `INSERT`
- `UPDATE`
- `DELETE`
- Implicit cursor attributes:
  - `SQL%ROWCOUNT`
  - `SQL%FOUND`

### Cursor Management
- Explicit cursors
- Parameterized cursors
- Cursor FOR loops
- Cursor attributes:
  - `%ROWCOUNT`
  - `%NOTFOUND`

### Exception Handling
- `NO_DATA_FOUND`
- `TOO_MANY_ROWS`
- `ZERO_DIVIDE`
- User-defined exceptions
- `RAISE`
- `RAISE_APPLICATION_ERROR`
- Error inspection with `SQLCODE` and `SQLERRM`

### Procedures & Functions
- Modular PL/SQL programming
- IN and OUT parameters
- Reusable stored procedures
- User-defined functions
- Transaction control using `COMMIT` and `ROLLBACK`

---

## Implemented Components

### Procedures

#### `p_ajouter_emp`
Adds a new employee into the database.

#### `p_info_emp`
Returns employee information using OUT parameters.

#### `p_augmentation_dept`
Applies a salary increase to all employees of a specified department while validating business rules.

### Functions

#### `f_salaire_annuel`
Calculates annual salary from a monthly salary.

#### `f_categorie_salaire`
Classifies employees into salary categories:
- Bas
- Moyen
- Élevé

---

## Project Structure

```text
TP_PLSQL_Haragua_Nadine.sql
│
├── Partie 0 : Environment setup
├── Partie 1 : Variables & Control Structures
├── Partie 2 : SQL Data Manipulation
├── Partie 3 : Cursors
├── Partie 4 : Exception Handling
└── Partie 5 : Procedures, Functions & Synthesis
