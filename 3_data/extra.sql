-- Необязательный файл: добавьте свои данные под крайние случаи (пустые связи,
-- совпадения значений, граничные даты и т. п.), чтобы проверить свои запросы.
-- Используйте и одиночные INSERT, и множественные INSERT ... VALUES (...), (...).
-- Файл может остаться без операторов.
--
-- Крайние случаи:
--   q13 — два заказа пользователя с одинаковым created_at: первым должен быть TP-90001;
--   q07 — заезд ровно 2026-09-30 (граница периода) в «Отель Тихая Гавань»,
--         у которого раньше не было проживаний: отель должен пропасть из q07;
--   q02 — отзыв без текста с оценкой 1 от пользователя @tmail.test;
--   q03 — вылет из VKO в 2026-10-31 23:59 с ценой ровно 15000 (обе границы включительно);
--   q04/q08 — новая авиакомпания с рейсом, но без билетов: 0 билетов, средняя NULL;
--   q09 — у этого рейса вылет из Москвы: departures_count Москвы вырастет на 1.

-- одиночный INSERT: новый пользователь
INSERT INTO users (email, full_name)
VALUES ('edge.case@tmail.test', 'Граничный Тест Тестович');

INSERT INTO user_phones (user_id, phone_kind, phone_number)
SELECT id, 'main', '+1 202 555 0199'
FROM users
WHERE email = 'edge.case@tmail.test';

-- одиночный INSERT: авиакомпания без билетов
INSERT INTO airlines (name) VALUES ('Пустой Борт');

-- множественный INSERT: два заказа с одинаковым временем создания
INSERT INTO orders (order_number, user_id, created_at, status) VALUES
  ('TP-90002', (SELECT id FROM users WHERE email = 'edge.case@tmail.test'), TIMESTAMP '2026-09-20 12:00:00', 'created'),
  ('TP-90001', (SELECT id FROM users WHERE email = 'edge.case@tmail.test'), TIMESTAMP '2026-09-20 12:00:00', 'created');

-- проживание с заездом в последний день сентября
INSERT INTO stays (order_id, hotel_id, check_in, check_out, guests) VALUES
  ((SELECT id FROM orders WHERE order_number = 'TP-90001'),
   (SELECT id FROM hotels WHERE name = 'Отель Тихая Гавань'),
   DATE '2026-09-30', DATE '2026-10-02', 2);

-- отзыв без текста с низкой оценкой
INSERT INTO reviews (user_id, hotel_id, rating, review_text, reviewed_at) VALUES
  ((SELECT id FROM users WHERE email = 'edge.case@tmail.test'),
   (SELECT id FROM hotels WHERE name = 'Отель Тихая Гавань'),
   1, NULL, TIMESTAMP '2026-10-03 09:00:00');

INSERT INTO flight_routes (flight_no, airline_id, from_airport_iata, to_airport_iata) VALUES
  ('EX999', (SELECT id FROM airlines WHERE name = 'Пустой Борт'), 'VKO', 'AER');

-- вылет на границах q03: последняя минута октября, цена ровно 15000
INSERT INTO flights (route_id, departure_at, arrival_at, base_price)
SELECT id, TIMESTAMP '2026-10-31 23:59:00', TIMESTAMP '2026-11-01 02:30:00', 15000.00
FROM flight_routes
WHERE flight_no = 'EX999';
