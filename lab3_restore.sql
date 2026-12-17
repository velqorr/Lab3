-- ============================================================
-- Лабораторная №3 «Межтабличные связи (PostgreSQL)» — вариант 5
-- Шаг 6 ТЗ: восстановление ссылочной целостности данных
-- БД: product | Таблицы: product_table, placement_table
-- Запускать после lab3_queries_1_2.sql и lab3_joins.sql
-- ============================================================

-- Удалить сиротское размещение незарегистрированного товара
DELETE FROM placement_table p
WHERE NOT EXISTS (SELECT 1 FROM product_table pr WHERE pr.product_id = p.product_id);

-- Вернуть внешний ключ на место
ALTER TABLE placement_table
    ADD CONSTRAINT fk_placement_product
    FOREIGN KEY (product_id) REFERENCES product_table(product_id)
    ON UPDATE CASCADE ON DELETE CASCADE;