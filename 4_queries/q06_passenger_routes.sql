-- q06. Маршруты пассажира
--
-- Выведите все билеты пассажира с паспортом 0000 000050 в порядке вылета:
-- время вылета, номер рейса, IATA и город вылета, IATA и город прилёта, класс
-- билета. Паспорт указан в том формате, в котором он хранится в исходных
-- данных raw.
--
-- Параметры:
--   passport = 0000 000050
--
-- Вывод (колонки строго в этом порядке): departure_at, flight_no, from_iata,
-- from_city, to_iata, to_city, ticket_class
-- Сортировка: departure_at
-- Баллы: 10

SELECT f.departure_at,
       fr.flight_no,
       fr.from_airport_iata AS from_iata,
       fc.name AS from_city,
       fr.to_airport_iata AS to_iata,
       tc.name AS to_city,
       t.ticket_class
FROM tickets t
JOIN passengers p ON p.id = t.passenger_id
JOIN flights f ON f.id = t.flight_id
JOIN flight_routes fr ON fr.id = f.route_id
JOIN airports fa ON fa.iata = fr.from_airport_iata
JOIN cities fc ON fc.id = fa.city_id
JOIN airports ta ON ta.iata = fr.to_airport_iata
JOIN cities tc ON tc.id = ta.city_id
WHERE p.passport = '0000 000050'
ORDER BY f.departure_at;
