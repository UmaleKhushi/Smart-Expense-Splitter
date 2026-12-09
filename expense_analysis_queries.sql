SELECT
    u.full_name,
    e.description,
    e.amount,
    s.share_amount
FROM users u
JOIN expense_shares s ON u.user_id = s.user_id
JOIN expenses e ON s.expense_id = e.expense_id
WHERE u.full_name = 'Khushi Umale';