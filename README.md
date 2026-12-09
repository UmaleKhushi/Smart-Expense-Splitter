# Smart-Expense-Splitter
# Smart Expense Splitter 💰

## 📌 Project Overview

Smart Expense Splitter is a MySQL-based database management project designed to manage and track shared expenses among friends or group members.

It helps users record expenses, track who paid, divide expenses among members, calculate individual shares, and manage settlements.

The project demonstrates how SQL can be used to solve real-world expense-sharing problems using relational database concepts.

## 🎯 Features

- Add and manage users.
- Create expense-sharing groups.
- Add members to groups.
- Record shared expenses.
- Track who paid for each expense.
- Divide expenses among group members.
- Calculate individual expense shares.
- Record settlements and repayments.
- Calculate net balances.
- Generate group expense summaries.
- Retrieve records using SQL queries.

## 🛠️ Technologies Used

- MySQL 8+
- MySQL Workbench
- SQL

## 🗄️ Database Schema

Database Name: `SmartExpenseSplitter`

The project contains the following tables:

| Table Name | Description |
|---|---|
| users | Stores user details |
| expense_groups | Stores group information |
| group_members | Manages group membership |
| expenses | Stores expense details |
| expense_shares | Stores individual expense shares |
| settlements | Records payments and repayments |

### Database Relationships

- One user can create multiple groups.
- Users can participate in multiple groups.
- One group can contain multiple expenses.
- Each expense is paid by one user.
- Each expense can have multiple individual shares.
- Settlements record transfers between group members.

## 💡 Sample Project Scenario

The project uses a sample group called **Goa Weekend**.

Group members:

1. Aarav Sharma
2. Priya Patel
3. Rohan Mehta
4. Neha Kulkarni
5. Khushi Umale

Sample expenses:

| Expense | Paid By | Amount |
|---|---|---:|
| Villa Booking | Aarav Sharma | ₹4,000 |
| Food and Groceries | Priya Patel | ₹1,200 |
| Taxi and Local Travel | Rohan Mehta | ₹800 |
| Dinner at Restaurant | Khushi Umale | ₹1,500 |
| Movie Tickets | Neha Kulkarni | ₹1,000 |
| Shopping | Aarav Sharma | ₹2,000 |
| Breakfast | Priya Patel | ₹750 |
| Beach Activities | Rohan Mehta | ₹1,250 |

**Total Sample Expenses: ₹12,500**

The original three expenses are shared among the original four members. The five additional expenses are shared equally among all five members.

## 📊 SQL Concepts Demonstrated

This project demonstrates the following SQL concepts:

- CREATE DATABASE and CREATE TABLE
- Primary Keys and Foreign Keys
- UNIQUE and CHECK constraints
- INSERT, UPDATE and DELETE
- SELECT, WHERE and ORDER BY
- INNER JOIN and LEFT JOIN
- GROUP BY and aggregate functions
- Subqueries
- Views
- CASE statements
- SUM(), COUNT(), AVG() and COALESCE()
- Expense-sharing and balance calculations

## ⚙️ Installation and Setup

### Requirements

- MySQL Server 8.0 or above
- MySQL Workbench

### Steps to Run the Project

1. Install and open MySQL Workbench.
2. Connect to your local MySQL server.
3. Open the `smart_expense_splitter.sql` file.
4. Execute the complete SQL script using the lightning bolt button.
5. Open `add_sample_entries.sql` and execute it once to insert additional sample entries, including Khushi Umale.
6. Refresh the SCHEMAS panel.
7. Expand `SmartExpenseSplitter` to view the database tables.
8. Run SELECT queries to verify the inserted records.

**Note:** Run the additional entries script only once on a fresh database setup to avoid duplicate expenses.

## 📁 Project Files

- `smart_expense_splitter.sql` – Creates the database, tables, sample records, views and demonstration queries.
- `add_sample_entries.sql` – Adds additional members and sample expense records.
- `README.md` – Project documentation.
