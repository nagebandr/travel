-- q11. Летал и жил
--
-- Для пользователя с email traveler036@tmail.test выведите города, куда он
-- летал (город прилёта билетов его заказов) и где при этом жил
-- (flew_and_stayed), и города, куда летал, но не жил (flew_only). Заказы
-- учитываются в любом статусе заказа.
--
-- Параметры:
--   user_email = traveler036@tmail.test
--   categories = flew_and_stayed, flew_only
--
-- Вывод (колонки строго в этом порядке): city_name, category
-- Сортировка: category, city_name
-- Баллы: 10

SELECT tc.name AS city_name,
       CASE WHEN EXISTS (
         SELECT 1
         FROM stays s
         JOIN orders so ON so.id = s.order_id
         JOIN hotels h ON h.id = s.hotel_id
         WHERE so.user_id = u.id AND h.city_id = tc.id
       ) THEN 'flew_and_stayed'
         ELSE 'flew_only'
       END AS category
FROM tickets t
JOIN orders o ON o.id = t.order_id
JOIN users u ON u.id = o.user_id
JOIN flights f ON f.id = t.flight_id
JOIN flight_routes fr ON fr.id = f.route_id
JOIN airports ta ON ta.iata = fr.to_airport_iata
JOIN cities tc ON tc.id = ta.city_id
WHERE u.email = 'traveler036@tmail.test'
GROUP BY u.id, tc.id
ORDER BY category, city_name;
