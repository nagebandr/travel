-- Негативные тесты: для каждого правила напишите оператор (INSERT/UPDATE/DELETE),
-- который нарушает правило; база должна отклонить его с указанным SQLSTATE.
-- Оператор пишите под маркером «-- test: ...».
-- Правила S1 и S2 обязательны, S3 — по желанию.

-- test: R01
-- Два пассажира с одним номером паспорта
-- Ожидаемый SQLSTATE: 23505
INSERT INTO passengers (passport, full_name, birth_date)
SELECT passport, 'Тестовый Пассажир', birth_date FROM passengers LIMIT 1;

-- test: R02
-- Два пользователя с одним email
-- Ожидаемый SQLSTATE: 23505
INSERT INTO users (email, full_name)
SELECT email, 'Тестовый Пользователь' FROM users LIMIT 1;

-- test: R03
-- Билет на несуществующий рейс
-- Ожидаемый SQLSTATE: 23503
INSERT INTO tickets (order_id, passenger_id, flight_id, ticket_class, price)
SELECT (SELECT id FROM orders LIMIT 1), (SELECT id FROM passengers LIMIT 1), 2147483647, 'economy', 1000;

-- test: R04
-- Прилёт не позже вылета
-- Ожидаемый SQLSTATE: 23514
UPDATE flights SET arrival_at = departure_at WHERE id = (SELECT id FROM flights LIMIT 1);

-- test: R05
-- Выезд из отеля не позже заезда
-- Ожидаемый SQLSTATE: 23514
UPDATE stays SET check_out = check_in WHERE id = (SELECT id FROM stays LIMIT 1);

-- test: R06
-- Звёзды отеля вне 1..5
-- Ожидаемый SQLSTATE: 23514
UPDATE hotels SET stars = 6 WHERE id = (SELECT id FROM hotels LIMIT 1);

-- test: R07
-- Оценка отзыва вне 1..5
-- Ожидаемый SQLSTATE: 23514
UPDATE reviews SET rating = 6 WHERE id = (SELECT id FROM reviews LIMIT 1);

-- test: R08
-- Отрицательная или нулевая цена билета
-- Ожидаемый SQLSTATE: 23514
UPDATE tickets SET price = 0 WHERE id = (SELECT id FROM tickets LIMIT 1);

-- test: R09
-- Вторая оплата одного и того же заказа
-- Ожидаемый SQLSTATE: 23505
INSERT INTO payments (order_id, external_id, method, paid_at, amount)
SELECT order_id, 'TEST-DUPLICATE-PAYMENT', 'card', TIMESTAMP '2026-11-01 12:00:00', 100
FROM payments LIMIT 1;

-- test: R10
-- Заказ без пользователя
-- Ожидаемый SQLSTATE: 23502
INSERT INTO orders (order_number, created_at, status)
VALUES ('TEST-NO-USER', TIMESTAMP '2026-11-01 12:00:00', 'created');

-- test: R11
-- Статус заказа не из списка (created, paid, cancelled)
-- Ожидаемый SQLSTATE: 23514
UPDATE orders SET status = 'refunded' WHERE id = (SELECT id FROM orders LIMIT 1);

-- test: R12
-- Удаление рейса, на который проданы билеты
-- Ожидаемый SQLSTATE: 23503
DELETE FROM flights WHERE id = (SELECT flight_id FROM tickets LIMIT 1);

-- test: S1
-- Дата рождения пассажира не может быть позже даты 2026-11-01
-- Ожидаемый SQLSTATE: 23514
INSERT INTO passengers (passport, full_name, birth_date)
VALUES ('TEST-FUTURE-BIRTH', 'Тестовый Ребёнок', DATE '2026-11-02');

-- test: S2
-- В одном проживании должно быть от 1 до 20 гостей
-- Ожидаемый SQLSTATE: 23514
UPDATE stays SET guests = 21 WHERE id = (SELECT id FROM stays LIMIT 1);

-- test: S3
-- Один пассажир не может иметь два билета на один и тот же вылет
-- (UNIQUE (passenger_id, flight_id) в tickets)
-- Ожидаемый SQLSTATE: 23505
INSERT INTO tickets (order_id, passenger_id, flight_id, ticket_class, price)
SELECT order_id, passenger_id, flight_id, ticket_class, price
FROM tickets LIMIT 1;
