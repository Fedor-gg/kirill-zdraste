-- pr19_4_checks.sql · 4. ПРОВЕРКИ
SELECT 'clients',  COUNT(*) FROM clients;       -- 3
SELECT 'tools',    COUNT(*) FROM tools;          -- 5
SELECT 'rentals',  COUNT(*) FROM rentals;        -- 6
SELECT 'on_hands', COUNT(*) FROM rentals WHERE return_date IS NULL;  -- 2

PRAGMA foreign_key_check;                        -- пусто = связи целы

SELECT c.name, t.name, r.rent_date
FROM rentals r
JOIN clients c ON r.client_id = c.id
JOIN tools t   ON r.tool_id   = t.id
ORDER BY r.id
LIMIT 2;
