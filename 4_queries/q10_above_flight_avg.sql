-- q10. Билеты дороже средней по рейсу
--
-- Выведите билеты, цена которых выше средней цены билетов своего рейса: номер
-- рейса, время вылета, паспорт пассажира, цена билета и средняя цена билетов
-- рейса (округлите до 2 знаков). Сравнение выполняйте с неокруглённой средней
-- ценой рейса; в колонке flight_avg_price выводится средняя, округлённая до 2
-- знаков. Рейс — конкретный вылет (номер рейса + дата и время вылета).
--
-- Вывод (колонки строго в этом порядке): flight_no, departure_at,
-- passenger_passport, ticket_price, flight_avg_price
-- Сортировка: flight_no, departure_at, passenger_passport, ticket_price
-- Баллы: 10

SELECT fr.flight_no,
       f.departure_at,
       p.passport AS passenger_passport,
       t.price AS ticket_price,
       ROUND(x.flight_avg_price, 2) AS flight_avg_price
FROM tickets t
JOIN passengers p ON p.id = t.passenger_id
JOIN flights f ON f.id = t.flight_id
JOIN flight_routes fr ON fr.id = f.route_id
JOIN (
  SELECT flight_id,
         AVG(price) AS flight_avg_price
  FROM tickets
  GROUP BY flight_id
) x ON x.flight_id = t.flight_id
WHERE t.price > x.flight_avg_price
ORDER BY fr.flight_no, f.departure_at, p.passport, t.price;
