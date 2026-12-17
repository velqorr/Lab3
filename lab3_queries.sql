-- ============================================================
-- Лабораторная №3 «Межтабличные связи (PostgreSQL)» — вариант 5
-- БД: product | Таблицы: product_table, placement_table
-- Вариант 5. Вывести на экран информацию обо всех товарах и их
-- размещении при условии, что:
--   1) если товар не был размещён ни на одном из складов —
--      оставить пустое поле;
--   2) если на складе размещён незарегистрированный товар —
--      оставить пустое поле.
-- Структура запросов пронумерована строго по шагам ТЗ:
--   шаг 1 — проверка ссылочной целостности (внешние ключи);
--   шаг 2 — нарушение ссылочной целостности;
--   шаг 3 — левостороннее соединение;
--   шаг 4 — правостороннее соединение (+ симметричное);
--   шаг 5 — выявление нарушения через NULL-значения;
--   шаг 6 — восстановление ссылочной целостности.
-- ============================================================

-- -------------------------------------------------------------
-- ШАГ 1. Проверить обеспечение ссылочной целостности данных:
-- вывести список внешних ключей таблицы placement_table из каталога.
-- Ожидаемый результат: fk_placement_product
--   FOREIGN KEY (product_id) REFERENCES product_table(product_id).
-- -------------------------------------------------------------
SELECT conname AS constraint_name,
       pg_get_constraintdef(oid) AS definition
FROM pg_constraint
WHERE conrelid = 'placement_table'::regclass
  AND contype = 'f';

-- -------------------------------------------------------------
-- ШАГ 2. Нарушить ссылочную целостность данных.
-- 2а. Добавить товар, который не размещён ни на одном складе
--     (условие 1 варианта — для него в соединении останется пустое поле).
-- 2б. Снять внешний ключ и добавить в зависимую таблицу placement_table
--     размещение незарегистрированного товара product_id = 99
--     (условие 2 варианта — у него останется пустое поле со стороны товара).
-- -------------------------------------------------------------

-- 2а. Товар без размещений ни на одном из складов (условие 1 варианта)
INSERT INTO product_table (product_name, pieces_per_package, color,
                           characteristics, country_of_origin, manufacturer,
                           expiration_date)
VALUES ('Чайник электрический Tefal', 10, 'белый',
        'Мощность 2200 Вт, объём 1,7 л', 'Китай', 'Tefal', '2029-06-30');

-- 2б. Снять внешний ключ и добавить сиротское размещение:
-- товар с product_id = 99 отсутствует в product_table
ALTER TABLE placement_table DROP CONSTRAINT fk_placement_product;
INSERT INTO placement_table (warehouse_number, product_id, package_quantity,
                             shipment_date, weight, received)
VALUES (4, 99, 10, '2026-11-15 10:00:00', 100.00, false);

-- -------------------------------------------------------------
-- ШАГ 3. Запрос с левосторонним соединением (LEFT JOIN):
-- все товары и их размещение. Если товар не размещён ни на одном
-- из складов — поля размещения остаются пустыми (NULL).
-- -------------------------------------------------------------
SELECT *
FROM product_table pr
LEFT JOIN placement_table p ON pr.product_id = p.product_id;

-- -------------------------------------------------------------
-- ШАГ 4. Запрос с правосторонним соединением (RIGHT JOIN):
-- все размещения и их товар. Если на складе размещён незарегистрированный
-- товар — поля товара остаются пустыми (NULL).
-- -------------------------------------------------------------
SELECT *
FROM product_table pr
RIGHT JOIN placement_table p ON pr.product_id = p.product_id;

-- 4б. Симметричное (полное внешнее) соединение — объединение результатов
-- левого и правого: видны обе стороны без потерь строк.
SELECT *
FROM product_table pr
FULL JOIN placement_table p ON pr.product_id = p.product_id;

-- -------------------------------------------------------------
-- ШАГ 5. Выявить нарушение ссылочной целостности: проанализировать
-- результаты выборок — NULL-значения указывают на записи, противоречащие
-- ссылочной целостности данных.
-- -------------------------------------------------------------

-- 5а. Нарушение целостности: размещения незарегистрированных товаров
-- (NULL в полях товара при правостороннем соединении).
SELECT pr.product_id AS registered_product_id,
       p.warehouse_number,
       p.product_id  AS unregistered_product_id,
       p.package_quantity,
       p.shipment_date,
       p.weight
FROM product_table pr
RIGHT JOIN placement_table p ON pr.product_id = p.product_id
WHERE pr.product_id IS NULL;

-- 5б. Товар без размещений (NULL в полях размещения при левостороннем
-- соединении) — не нарушение целостности, а выполнение условия 1 варианта.
SELECT pr.product_id,
       pr.product_name,
       p.warehouse_number
FROM product_table pr
LEFT JOIN placement_table p ON pr.product_id = p.product_id
WHERE p.product_id IS NULL;

-- -------------------------------------------------------------
-- ШАГ 6. Восстановить ссылочную целостность данных: удалить сиротское
-- размещение и вернуть внешний ключ на место. Проверка — запрос 5а
-- должен вернуть 0 строк, а список внешних ключей (шаг 1) снова
-- содержать fk_placement_product.
-- -------------------------------------------------------------
DELETE FROM placement_table p
WHERE NOT EXISTS (SELECT 1 FROM product_table pr WHERE pr.product_id = p.product_id);

ALTER TABLE placement_table
    ADD CONSTRAINT fk_placement_product
    FOREIGN KEY (product_id) REFERENCES product_table(product_id)
    ON UPDATE CASCADE ON DELETE CASCADE;

-- Контроль: сиротских размещений не осталось
SELECT count(*) AS orphaned_placements
FROM placement_table p
WHERE NOT EXISTS (SELECT 1 FROM product_table pr WHERE pr.product_id = p.product_id);