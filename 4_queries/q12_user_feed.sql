-- q12. Лента активностей
--
-- Для пользователя с email traveler029@mail.test выведите единую ленту
-- активностей по дате: перелёты (дата вылета, номер рейса, цена билета) и
-- проживания (дата заезда, название отеля, стоимость). В колонке kind укажите
-- flight или hotel. Каждый билет и каждое проживание — отдельная строка ленты.
-- activity_at — дата и время; для проживания — полночь дня заезда.
--
-- Параметры:
--   user_email = traveler029@mail.test
--   kinds = flight, hotel
--
-- Вывод (колонки строго в этом порядке): activity_at, kind, title, amount
-- Сортировка: activity_at, kind, title, amount
-- Баллы: 10

SELECT activity_at, kind, title, amount
FROM (
  SELECT f.departure_at AS activity_at,
         'flight' AS kind,
         fr.flight_no AS title,
         t.price AS amount
  FROM tickets t
  JOIN flights f ON f.id = t.flight_id
  JOIN flight_routes fr ON fr.id = f.route_id
  JOIN orders o ON o.id = t.order_id
  JOIN users u ON u.id = o.user_id
  WHERE u.email = 'traveler029@mail.test'
  UNION ALL
  SELECT s.check_in::TIMESTAMP AS activity_at,
         'hotel' AS kind,
         h.name AS title,
         (s.check_out - s.check_in) * h.price_per_night AS amount
  FROM stays s
  JOIN hotels h ON h.id = s.hotel_id
  JOIN orders o ON o.id = s.order_id
  JOIN users u ON u.id = o.user_id
  WHERE u.email = 'traveler029@mail.test'
) feed
ORDER BY activity_at, kind, title, amount;
