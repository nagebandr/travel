-- q14. Лучший отель города
--
-- Для каждого города выведите отель с наивысшей средней оценкой отзывов
-- (округлите среднюю до 2 знаков). Если лучших несколько с одинаковой оценкой,
-- выведите все. Сравнивайте точные средние, округляйте только при выводе;
-- отели без отзывов и города без отзывов не выводятся.
--
-- Вывод (колонки строго в этом порядке): city_name, hotel_name, avg_rating
-- Сортировка: city_name, hotel_name
-- Баллы: 15

SELECT c.name AS city_name,
       h.name AS hotel_name,
       ROUND(avg_table.avg_rating, 2) AS avg_rating
FROM (
  SELECT h.id AS hotel_id,
         h.city_id,
         AVG(r.rating) AS avg_rating
  FROM hotels h
  JOIN reviews r ON r.hotel_id = h.id
  GROUP BY h.id, h.city_id
) avg_table
JOIN hotels h ON h.id = avg_table.hotel_id
JOIN cities c ON c.id = h.city_id
WHERE avg_table.avg_rating = (
  SELECT MAX(avg2.avg_rating)
  FROM (
    SELECT h2.city_id, AVG(r2.rating) AS avg_rating
    FROM hotels h2
    JOIN reviews r2 ON r2.hotel_id = h2.id
    GROUP BY h2.id, h2.city_id
  ) avg2
  WHERE avg2.city_id = avg_table.city_id
)
ORDER BY c.name, h.name;
