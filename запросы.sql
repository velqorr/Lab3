-- ============================================================
-- Лабораторная №3 «Межтабличные связи (PostgreSQL)» — вариант 5
-- Вывод таблиц и запросы с левосторонним / правосторонним соединением
-- БД: product | Таблицы: product_table, placement_table
-- ============================================================

-- Вывод таблицы товар
SELECT * FROM product_table;

-- Вывод таблицы размещение
SELECT * FROM placement_table;

-- Первое условие
SELECT *
FROM product_table pr
LEFT JOIN placement_table p ON pr.product_id = p.product_id;

-- Второе условие
SELECT *
FROM product_table pr
RIGHT JOIN placement_table p ON pr.product_id = p.product_id;