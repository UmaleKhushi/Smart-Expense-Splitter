
USE SmartExpenseSplitter;

INSERT IGNORE INTO users (full_name, email)
VALUES ('Khushi Umale', 'khushi.umale@example.com');

SET @khushi_id = (
    SELECT user_id FROM users
    WHERE email = 'khushi.umale@example.com'
);

INSERT IGNORE INTO group_members (group_id, user_id)
VALUES (1, @khushi_id);

SET @aarav = (SELECT user_id FROM users WHERE email='aarav@example.com');
SET @priya = (SELECT user_id FROM users WHERE email='priya@example.com');
SET @rohan = (SELECT user_id FROM users WHERE email='rohan@example.com');
SET @neha = (SELECT user_id FROM users WHERE email='neha@example.com');

INSERT INTO expenses
(group_id, paid_by, description, amount, expense_date)
VALUES (1, @khushi_id, 'Dinner at restaurant', 1500.00, CURDATE());

SET @e1 = LAST_INSERT_ID();

INSERT INTO expense_shares VALUES
(@e1, @aarav, 300.00),
(@e1, @priya, 300.00),
(@e1, @rohan, 300.00),
(@e1, @neha, 300.00),
(@e1, @khushi_id, 300.00);

INSERT INTO expenses
(group_id, paid_by, description, amount, expense_date)
VALUES (1, @neha, 'Movie tickets', 1000.00, CURDATE());

SET @e2 = LAST_INSERT_ID();

INSERT INTO expense_shares VALUES
(@e2, @aarav, 200.00),
(@e2, @priya, 200.00),
(@e2, @rohan, 200.00),
(@e2, @neha, 200.00),
(@e2, @khushi_id, 200.00);

INSERT INTO expenses
(group_id, paid_by, description, amount, expense_date)
VALUES (1, @aarav, 'Shopping', 2000.00, CURDATE());

SET @e3 = LAST_INSERT_ID();

INSERT INTO expense_shares VALUES
(@e3, @aarav, 400.00),
(@e3, @priya, 400.00),
(@e3, @rohan, 400.00),
(@e3, @neha, 400.00),
(@e3, @khushi_id, 400.00);

INSERT INTO expenses
(group_id, paid_by, description, amount, expense_date)
VALUES (1, @priya, 'Breakfast', 750.00, CURDATE());

SET @e4 = LAST_INSERT_ID();

INSERT INTO expense_shares VALUES
(@e4, @aarav, 150.00),
(@e4, @priya, 150.00),
(@e4, @rohan, 150.00),
(@e4, @neha, 150.00),
(@e4, @khushi_id, 150.00);

INSERT INTO expenses
(group_id, paid_by, description, amount, expense_date)
VALUES (1, @rohan, 'Beach activities', 1250.00, CURDATE());

SET @e5 = LAST_INSERT_ID();

INSERT INTO expense_shares VALUES
(@e5, @aarav, 250.00),
(@e5, @priya, 250.00),
(@e5, @rohan, 250.00),
(@e5, @neha, 250.00),
(@e5, @khushi_id, 250.00);

SELECT e.expense_id, e.description,
       e.amount, u.full_name AS paid_by
FROM expenses e
JOIN users u ON e.paid_by = u.user_id
WHERE e.group_id = 1
ORDER BY e.expense_id;

SELECT u.user_id, u.full_name, u.email
FROM users u
JOIN group_members gm ON u.user_id = gm.user_id
WHERE gm.group_id = 1;

SELECT * FROM v_group_expense_summary;
