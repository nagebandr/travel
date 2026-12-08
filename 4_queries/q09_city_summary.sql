-- q09. Сводка по городам
--
-- Для каждого города, где был хотя бы один вылет или хотя бы одно проживание,
-- выведите число вылетов из него и число проживаний в нём (0, если нет).
-- departures_count — число рейсов по расписанию (в исходных данных —
-- raw_flights), вылетающих из аэропортов города, включая рейсы без проданных
-- билетов; stays_count — число проживаний в отелях города в любом статусе
-- заказа.
--
-- Вывод (колонки строго в этом порядке): city_name, departures_count,
-- stays_count
-- Сортировка: city_name
-- Колонки с нулём: departures_count, stays_count. Если значения нет, выведите
-- 0 (NULL тоже допустим).
-- Баллы: 10

SELECT c.name AS city_name,
       COUNT(DISTINCT d.flight_id) AS departures_count,
       COUNT(DISTINCT st.stay_id) AS stays_count
FROM cities c
LEFT JOIN (
  SELECT ap.city_id, f.id AS flight_id
  FROM flights f
  JOIN flight_routes fr ON fr.id = f.route_id
  JOIN airports ap ON ap.iata = fr.from_airport_iata
) d ON d.city_id = c.id
LEFT JOIN (
  SELECT h.city_id, s.id AS stay_id
  FROM stays s
  JOIN hotels h ON h.id = s.hotel_id
) st ON st.city_id = c.id
GROUP BY c.id, c.name
HAVING COUNT(DISTINCT d.flight_id) > 0
    OR COUNT(DISTINCT st.stay_id) > 0
ORDER BY c.name;
