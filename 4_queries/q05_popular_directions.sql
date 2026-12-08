-- q05. Популярные направления
--
-- Выведите направления (город вылета, город прилёта), на которые в октябре
-- 2026 года (по дате вылета) куплено строго больше 3 билетов только в заказах
-- в статусе paid, с числом пассажиров. Сначала самые популярные.
-- passengers_count — число билетов (каждый билет — один пассажир на одном
-- рейсе); направление — пара «город вылета → город прилёта» (аэропорты одного
-- города объединяются).
--
-- Параметры:
--   departure_month = 2026-10
--   order_status = paid
--   min_passengers_exclusive = 3
--
-- Вывод (колонки строго в этом порядке): from_city, to_city, passengers_count
-- Сортировка: passengers_count DESC, from_city, to_city
-- Баллы: 10

SELECT fa.name AS from_city,
       ta.name AS to_city,
       COUNT(*) AS passengers_count
FROM tickets t
JOIN orders o ON o.id = t.order_id
JOIN flights f ON f.id = t.flight_id
JOIN flight_routes fr ON fr.id = f.route_id
JOIN airports fa_air ON fa_air.iata = fr.from_airport_iata
JOIN cities fa ON fa.id = fa_air.city_id
JOIN airports ta_air ON ta_air.iata = fr.to_airport_iata
JOIN cities ta ON ta.id = ta_air.city_id
WHERE o.status = 'paid'
  AND f.departure_at >= TIMESTAMP '2026-10-01 00:00:00'
  AND f.departure_at < TIMESTAMP '2026-11-01 00:00:00'
GROUP BY fa.id, ta.id
HAVING COUNT(*) > 3
ORDER BY passengers_count DESC, fa.name, ta.name;
