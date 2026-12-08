-- Перенесите данные из таблиц raw_* в ваши таблицы запросами INSERT ... SELECT.
-- Правила (подробно — PROJECT.md, раздел 8):
--   - никаких данных руками: ни email, ни номеров заказов, ни id в VALUES;
--     вручную можно задать только справочные значения (например, статусы);
--   - каждая сущность — ровно одна строка (DISTINCT);
--   - внешние ключи — через JOIN по натуральному ключу, а не числами 1, 2, 3;
--   - порядок вставки — по внешним ключам: сначала родители, потом дети;
--   - ничего не потерять: перенесите каждую строку выгрузки, NULL оставьте NULL;
--   - значения натуральных ключей (email, паспорт, номер рейса, IATA, названия) — как есть;
--   - таблицы raw_* не изменяйте и не удаляйте;
--   - файл выполняется целиком на чистой базе сразу после ddl.sql, без ошибок.

INSERT INTO countries (name)
SELECT s.name FROM (
  SELECT from_country AS name FROM raw_flights
  UNION
  SELECT to_country FROM raw_flights
  UNION
  SELECT country FROM raw_hotels
) s;

INSERT INTO cities (name, country_id)
SELECT s.name, c.id
FROM (
  SELECT from_city AS name, from_country AS country FROM raw_flights
  UNION
  SELECT to_city, to_country FROM raw_flights
  UNION
  SELECT city, country FROM raw_hotels
) s
JOIN countries c ON c.name = s.country;

INSERT INTO airlines (name)
SELECT DISTINCT airline_name FROM raw_flights;

INSERT INTO airports (iata, name, city_id)
SELECT iata, airport_name, ci.id
FROM (
  SELECT from_iata AS iata, from_airport AS airport_name, from_city AS city_name, from_country AS country_name FROM raw_flights
  UNION
  SELECT to_iata, to_airport, to_city, to_country FROM raw_flights
) s
JOIN countries co ON co.name = s.country_name
JOIN cities ci ON ci.name = s.city_name AND ci.country_id = co.id;

INSERT INTO flight_routes (flight_no, airline_id, from_airport_iata, to_airport_iata)
SELECT DISTINCT r.flight_no, a.id, r.from_iata, r.to_iata
FROM raw_flights r
JOIN airlines a ON a.name = r.airline_name;

INSERT INTO flights (route_id, departure_at, arrival_at, base_price)
SELECT DISTINCT fr.id, r.departure_at, r.arrival_at, r.base_price
FROM raw_flights r
JOIN flight_routes fr ON fr.flight_no = r.flight_no;

INSERT INTO hotels (name, city_id, stars, price_per_night)
SELECT DISTINCT r.hotel_name, ci.id, r.stars, r.price_per_night
FROM raw_hotels r
JOIN countries co ON co.name = r.country
JOIN cities ci ON ci.name = r.city AND ci.country_id = co.id;

INSERT INTO users (email, full_name)
SELECT user_email, user_full_name FROM raw_flight_orders
UNION
SELECT user_email, user_full_name FROM raw_hotel_orders
UNION
SELECT user_email, user_full_name FROM raw_reviews;

INSERT INTO user_phones (user_id, phone_kind, phone_number)
SELECT DISTINCT u.id, p.phone_kind, p.phone_number
FROM (
  SELECT user_email, user_phone_main, user_phone_extra FROM raw_flight_orders
  UNION ALL
  SELECT user_email, user_phone_main, user_phone_extra FROM raw_hotel_orders
) s
JOIN users u ON u.email = s.user_email
CROSS JOIN LATERAL (VALUES
  ('main', s.user_phone_main),
  ('extra', s.user_phone_extra)
) p(phone_kind, phone_number)
WHERE p.phone_number IS NOT NULL;

INSERT INTO passengers (passport, full_name, birth_date)
SELECT DISTINCT passenger_passport, passenger_full_name, passenger_birth_date
FROM raw_flight_orders;

INSERT INTO orders (order_number, user_id, created_at, status)
SELECT s.order_number, u.id, s.created_at, s.status
FROM (
  SELECT DISTINCT order_number, order_created_at AS created_at, order_status AS status, user_email FROM raw_flight_orders
  UNION
  SELECT DISTINCT order_number, order_created_at, order_status, user_email FROM raw_hotel_orders
) s
JOIN users u ON u.email = s.user_email;

INSERT INTO payments (order_id, external_id, method, paid_at, amount)
SELECT o.id, s.external_id, s.method, s.paid_at, s.amount
FROM (
  SELECT DISTINCT order_number, payment_id AS external_id, payment_method AS method, paid_at, payment_amount AS amount FROM raw_flight_orders WHERE payment_id IS NOT NULL
  UNION
  SELECT DISTINCT order_number, payment_id, payment_method, paid_at, payment_amount FROM raw_hotel_orders WHERE payment_id IS NOT NULL
) s
JOIN orders o ON o.order_number = s.order_number;

INSERT INTO tickets (order_id, passenger_id, flight_id, ticket_class, price)
SELECT o.id, p.id, f.id, r.ticket_class, r.ticket_price
FROM raw_flight_orders r
JOIN orders o ON o.order_number = r.order_number
JOIN passengers p ON p.passport = r.passenger_passport
JOIN flight_routes fr ON fr.flight_no = r.flight_no
JOIN flights f ON f.route_id = fr.id AND f.departure_at = r.departure_at;

INSERT INTO stays (order_id, hotel_id, check_in, check_out, guests)
SELECT o.id, h.id, r.check_in, r.check_out, r.guests
FROM raw_hotel_orders r
JOIN orders o ON o.order_number = r.order_number
JOIN countries co ON co.name = r.hotel_country
JOIN cities ci ON ci.name = r.hotel_city AND ci.country_id = co.id
JOIN hotels h ON h.name = r.hotel_name AND h.city_id = ci.id;

INSERT INTO reviews (user_id, hotel_id, rating, review_text, reviewed_at)
SELECT u.id,
       (
         -- В raw_reviews страны нет. Для переноса нужен ровно один отель
         -- с указанными названием и городом.
         SELECT h.id
         FROM hotels h
         JOIN cities ci ON ci.id = h.city_id
         WHERE h.name = r.hotel_name AND ci.name = r.hotel_city
       ),
       r.rating, r.review_text, r.reviewed_at
FROM raw_reviews r
JOIN users u ON u.email = r.user_email;
