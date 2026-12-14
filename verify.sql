-- Read-only checks for the original source and the loaded data warehouse.
SELECT 'Source rental' AS check_name, COUNT(*) AS actual, 16044 AS expected FROM sakila_oltp.rental
UNION ALL SELECT 'Source payment', COUNT(*), 16044 FROM sakila_oltp.payment
UNION ALL SELECT 'Source inventory', COUNT(*), 4581 FROM sakila_oltp.inventory
UNION ALL SELECT 'Warehouse rental', COUNT(*), 16044 FROM movie_rental_dw.fact_rental
UNION ALL SELECT 'Warehouse payment', COUNT(*), 16044 FROM movie_rental_dw.fact_payment
UNION ALL SELECT 'Warehouse inventory', COUNT(*), 4581 FROM movie_rental_dw.fact_inventory;

SELECT (SELECT ROUND(SUM(amount), 2) FROM sakila_oltp.payment) AS source_revenue,
       (SELECT SUM(amount_cents)/100 FROM movie_rental_dw.fact_payment) AS warehouse_revenue;

SELECT COUNT(*) AS source_tables FROM information_schema.tables
WHERE table_schema = 'sakila_oltp' AND table_type = 'BASE TABLE';
SELECT COUNT(*) AS warehouse_tables FROM information_schema.tables
WHERE table_schema = 'movie_rental_dw' AND table_type = 'BASE TABLE';
SELECT table_name, constraint_type, COUNT(*) AS constraints_count
FROM information_schema.table_constraints
WHERE table_schema = 'movie_rental_dw'
GROUP BY table_name, constraint_type ORDER BY table_name, constraint_type;
