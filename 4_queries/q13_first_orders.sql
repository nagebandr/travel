-- q13. Первые заказы
--
-- Для каждого пользователя, сделавшего заказы, выведите его самый первый
-- заказ: email, номер заказа, дата создания. При равенстве created_at берите
-- заказ с меньшим номером.
--
-- Вывод (колонки строго в этом порядке): user_email, order_number, created_at
-- Сортировка: user_email
-- Баллы: 10

SELECT u.email AS user_email,
       o.order_number,
       o.created_at
FROM (
  SELECT o.*,
         ROW_NUMBER() OVER (PARTITION BY o.user_id ORDER BY o.created_at, o.order_number) AS rn
  FROM orders o
) o
JOIN users u ON u.id = o.user_id
WHERE o.rn = 1
ORDER BY u.email;
