-- Smart Expense Splitter
-- MySQL 8+
-- Run this entire file in MySQL Workbench.
-- Re-running resets this demo database and its data.

CREATE DATABASE IF NOT EXISTS SmartExpenseSplitter;
USE SmartExpenseSplitter;

SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW IF EXISTS v_group_expense_summary;
DROP TABLE IF EXISTS settlements;
DROP TABLE IF EXISTS expense_shares;
DROP TABLE IF EXISTS expenses;
DROP TABLE IF EXISTS group_members;
DROP TABLE IF EXISTS expense_groups;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

-- Users who participate in expense groups.
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE
);

-- A group represents a trip, household, or shared activity.
CREATE TABLE expense_groups (
    group_id INT AUTO_INCREMENT PRIMARY KEY,
    group_name VARCHAR(100) NOT NULL,
    created_by INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_group_creator
        FOREIGN KEY (created_by) REFERENCES users(user_id)
);

-- Membership connects users and groups (many-to-many).
CREATE TABLE group_members (
    group_id INT NOT NULL,
    user_id INT NOT NULL,
    joined_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (group_id, user_id),
    CONSTRAINT fk_member_group
        FOREIGN KEY (group_id) REFERENCES expense_groups(group_id) ON DELETE CASCADE,
    CONSTRAINT fk_member_user
        FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- Each expense is paid by one group member.
CREATE TABLE expenses (
    expense_id INT AUTO_INCREMENT PRIMARY KEY,
    group_id INT NOT NULL,
    paid_by INT NOT NULL,
    description VARCHAR(200) NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    expense_date DATE NOT NULL,
    CONSTRAINT chk_expense_amount CHECK (amount > 0),
    CONSTRAINT fk_expense_group
        FOREIGN KEY (group_id) REFERENCES expense_groups(group_id) ON DELETE CASCADE,
    CONSTRAINT fk_expense_payer
        FOREIGN KEY (paid_by) REFERENCES users(user_id)
);

-- Share rows specify how much each member owes for an expense.
-- Sum of shares should equal expense amount (enforced by application/query logic).
CREATE TABLE expense_shares (
    expense_id INT NOT NULL,
    user_id INT NOT NULL,
    share_amount DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (expense_id, user_id),
    CONSTRAINT chk_share_amount CHECK (share_amount >= 0),
    CONSTRAINT fk_share_expense
        FOREIGN KEY (expense_id) REFERENCES expenses(expense_id) ON DELETE CASCADE,
    CONSTRAINT fk_share_user
        FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- A settlement records money actually transferred between members.
CREATE TABLE settlements (
    settlement_id INT AUTO_INCREMENT PRIMARY KEY,
    group_id INT NOT NULL,
    payer_id INT NOT NULL,
    receiver_id INT NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    settlement_date DATE NOT NULL,
    note VARCHAR(200),
    CONSTRAINT chk_settlement_amount CHECK (amount > 0),
    CONSTRAINT chk_settlement_people CHECK (payer_id <> receiver_id),
    CONSTRAINT fk_settlement_group
        FOREIGN KEY (group_id) REFERENCES expense_groups(group_id) ON DELETE CASCADE,
    CONSTRAINT fk_settlement_payer
        FOREIGN KEY (payer_id) REFERENCES users(user_id),
    CONSTRAINT fk_settlement_receiver
        FOREIGN KEY (receiver_id) REFERENCES users(user_id)
);

-- Sample users.
INSERT INTO users (full_name, email) VALUES
('Aarav Sharma', 'aarav@example.com'),
('Priya Patel', 'priya@example.com'),
('Rohan Mehta', 'rohan@example.com'),
('Neha Kulkarni', 'neha@example.com');

-- Sample group and members.
INSERT INTO expense_groups (group_name, created_by)
VALUES ('Goa Weekend', 1);

INSERT INTO group_members (group_id, user_id) VALUES
(1, 1), (1, 2), (1, 3), (1, 4);

-- Sample expenses: total = 6000.00, split equally among four people.
INSERT INTO expenses (group_id, paid_by, description, amount, expense_date) VALUES
(1, 1, 'Villa booking', 4000.00, '2026-11-14'),
(1, 2, 'Food and groceries', 1200.00, '2026-11-15'),
(1, 3, 'Taxi and local travel', 800.00, '2026-11-15');

-- Equal shares for each expense (amount / 4).
INSERT INTO expense_shares (expense_id, user_id, share_amount) VALUES
(1,1,1000.00),(1,2,1000.00),(1,3,1000.00),(1,4,1000.00),
(2,1,300.00),(2,2,300.00),(2,3,300.00),(2,4,300.00),
(3,1,200.00),(3,2,200.00),(3,3,200.00),(3,4,200.00);

-- Sample transfer: Priya paid Aarav back 500.
INSERT INTO settlements (group_id, payer_id, receiver_id, amount, settlement_date, note)
VALUES (1, 2, 1, 500.00, '2026-11-16', 'Partial repayment');

-- View: total expense and number of expenses per group.
CREATE VIEW v_group_expense_summary AS
SELECT g.group_id, g.group_name,
       COUNT(e.expense_id) AS expense_count,
       COALESCE(SUM(e.amount), 0.00) AS total_expenses
FROM expense_groups g
LEFT JOIN expenses e ON e.group_id = g.group_id
GROUP BY g.group_id, g.group_name;

-- 1) SELECT, WHERE, ORDER BY: expenses over 500, newest first.
SELECT description, amount, expense_date
FROM expenses
WHERE amount > 500
ORDER BY expense_date DESC, amount DESC;

-- 2) JOIN: expense details with payer name.
SELECT e.expense_id, e.description, e.amount, u.full_name AS paid_by
FROM expenses e
JOIN users u ON u.user_id = e.paid_by
ORDER BY e.expense_id;

-- 3) GROUP BY and aggregate functions: amount paid by each person.
SELECT u.full_name, COALESCE(SUM(e.amount), 0.00) AS total_paid
FROM users u
LEFT JOIN expenses e ON e.paid_by = u.user_id
GROUP BY u.user_id, u.full_name
ORDER BY total_paid DESC;

-- 4) Subquery: expenses greater than the average expense.
SELECT description, amount
FROM expenses
WHERE amount > (SELECT AVG(amount) FROM expenses);

-- 5) View query.
SELECT * FROM v_group_expense_summary;

-- 6) CASE: label expenses by size.
SELECT description, amount,
       CASE
           WHEN amount >= 3000 THEN 'High'
           WHEN amount >= 1000 THEN 'Medium'
           ELSE 'Low'
       END AS expense_level
FROM expenses;

-- 7) Practical balance calculation:
-- Net balance = amount paid - amount owed as shares + settlements received - settlements sent.
-- Positive means the person should receive money; negative means they owe money.
SELECT u.full_name,
       ROUND(
           COALESCE((SELECT SUM(e.amount) FROM expenses e
                     WHERE e.paid_by = u.user_id AND e.group_id = 1), 0)
         - COALESCE((SELECT SUM(s.share_amount) FROM expense_shares s
                     JOIN expenses e ON e.expense_id = s.expense_id
                     WHERE s.user_id = u.user_id AND e.group_id = 1), 0)
         + COALESCE((SELECT SUM(st.amount) FROM settlements st
                     WHERE st.receiver_id = u.user_id AND st.group_id = 1), 0)
         - COALESCE((SELECT SUM(st.amount) FROM settlements st
                     WHERE st.payer_id = u.user_id AND st.group_id = 1), 0)
       , 2) AS net_balance
FROM users u
JOIN group_members gm ON gm.user_id = u.user_id
WHERE gm.group_id = 1
ORDER BY net_balance DESC;

-- 8) INSERT example (commented out to avoid changing the sample by default):
-- INSERT INTO expenses (group_id, paid_by, description, amount, expense_date)
-- VALUES (1, 4, 'Snacks', 200.00, CURRENT_DATE);

-- 9) UPDATE example (commented out; edit a sample expense if you want):
-- UPDATE expenses SET amount = 850.00 WHERE expense_id = 3;

-- 10) DELETE example (commented out; deletes one sample expense):
-- DELETE FROM expenses WHERE expense_id = 3;

-- Verify share totals per expense; each result should equal the expense amount.
SELECT e.expense_id, e.description, e.amount,
       COALESCE(SUM(s.share_amount), 0.00) AS total_shares
FROM expenses e
LEFT JOIN expense_shares s ON s.expense_id = e.expense_id
GROUP BY e.expense_id, e.description, e.amount
ORDER BY e.expense_id;
