-- Создайте схему базы данных: все таблицы, первичные и внешние ключи, ограничения
-- (UNIQUE, NOT NULL, CHECK) и типы данных по вашей ER-диаграмме.
--
-- Общее требование: оплата (payment) — отдельная сущность, а не поле заказа;
-- пассажир и пользователь — разные сущности (пассажир ≠ пользователь).
-- Правила целостности из negative_tests.sql должны обеспечиваться самой схемой.

CREATE TABLE countries (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE cities (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  -- RESTRICT: страну нельзя удалить, пока в ней есть города
  country_id INTEGER NOT NULL REFERENCES countries(id) ON DELETE RESTRICT,
  UNIQUE(name, country_id)
);

CREATE TABLE airlines (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE airports (
  iata VARCHAR(3) PRIMARY KEY CHECK (char_length(iata) = 3),
  name VARCHAR(100) NOT NULL,
  -- RESTRICT: город нельзя удалить, пока в нём есть аэропорты
  city_id INTEGER NOT NULL REFERENCES cities(id) ON DELETE RESTRICT,
  UNIQUE(name, city_id)
);

CREATE TABLE flight_routes (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  flight_no VARCHAR(20) NOT NULL UNIQUE,
  -- RESTRICT: авиакомпанию с маршрутами удалить нельзя
  airline_id INTEGER NOT NULL REFERENCES airlines(id) ON DELETE RESTRICT,
  -- RESTRICT: аэропорт, который используется в маршруте, удалить нельзя
  from_airport_iata VARCHAR(3) NOT NULL REFERENCES airports(iata) ON DELETE RESTRICT,
  to_airport_iata VARCHAR(3) NOT NULL REFERENCES airports(iata) ON DELETE RESTRICT
);

CREATE TABLE flights (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  -- RESTRICT: маршрут с вылетами в расписании удалить нельзя
  route_id INTEGER NOT NULL REFERENCES flight_routes(id) ON DELETE RESTRICT,
  departure_at TIMESTAMP NOT NULL,
  arrival_at TIMESTAMP NOT NULL,
  base_price NUMERIC(10,2) NOT NULL CHECK (base_price > 0),
  -- конкретный вылет = номер рейса + время вылета
  UNIQUE(route_id, departure_at),
  CHECK (arrival_at > departure_at)
);

CREATE TABLE users (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  email VARCHAR(255) NOT NULL UNIQUE,
  full_name VARCHAR(200) NOT NULL
);

CREATE TABLE user_phones (
  -- CASCADE: контактный телефон удаляется вместе с профилем
  user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
  phone_kind VARCHAR(5) CHECK (phone_kind IN ('main', 'extra')),
  phone_number VARCHAR(50) NOT NULL,
  -- Не более одного номера каждой роли. У автора отзыва телефонов может не быть.
  PRIMARY KEY (user_id, phone_kind)
);

CREATE TABLE passengers (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  passport VARCHAR(50) NOT NULL UNIQUE,
  full_name VARCHAR(200) NOT NULL,
  birth_date DATE NOT NULL,
  -- S1: дата рождения не позже «сегодня» (2026-11-01)
  CHECK (birth_date <= DATE '2026-11-01')
);

CREATE TABLE orders (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  order_number VARCHAR(30) NOT NULL UNIQUE,
  -- RESTRICT: пользователя с заказами удалить нельзя — заказы это финансовая история
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
  created_at TIMESTAMP NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'created'
    CHECK (status IN ('created', 'paid', 'cancelled'))
);

CREATE TABLE payments (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  -- UNIQUE: не больше одной оплаты на заказ (связь 1:0..1);
  -- CASCADE: оплата не существует без заказа
  order_id INTEGER NOT NULL UNIQUE REFERENCES orders(id) ON DELETE CASCADE,
  external_id VARCHAR(100) NOT NULL UNIQUE,
  method VARCHAR(50) NOT NULL,
  paid_at TIMESTAMP NOT NULL,
  amount NUMERIC(10,2) NOT NULL CHECK (amount > 0)
);

CREATE TABLE tickets (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  -- CASCADE: билет — часть заказа и удаляется вместе с ним
  order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  -- RESTRICT: пассажира с билетами удалить нельзя
  passenger_id INTEGER NOT NULL REFERENCES passengers(id) ON DELETE RESTRICT,
  -- RESTRICT: рейс с проданными билетами удалить нельзя (R12)
  flight_id INTEGER NOT NULL REFERENCES flights(id) ON DELETE RESTRICT,
  ticket_class VARCHAR(20) NOT NULL CHECK (ticket_class IN ('economy', 'comfort', 'business')),
  price NUMERIC(10,2) NOT NULL CHECK (price > 0),
  -- S3: один пассажир занимает не больше одного места на одном вылете
  UNIQUE(passenger_id, flight_id)
);

CREATE TABLE hotels (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  -- RESTRICT: город нельзя удалить, пока в нём есть отели
  city_id INTEGER NOT NULL REFERENCES cities(id) ON DELETE RESTRICT,
  stars SMALLINT NOT NULL CHECK (stars BETWEEN 1 AND 5),
  price_per_night NUMERIC(10,2) NOT NULL CHECK (price_per_night > 0),
  UNIQUE(name, city_id)
);

CREATE TABLE stays (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  -- CASCADE: проживание — часть заказа и удаляется вместе с ним
  order_id INTEGER NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
  -- RESTRICT: отель с бронированиями удалить нельзя
  hotel_id INTEGER NOT NULL REFERENCES hotels(id) ON DELETE RESTRICT,
  check_in DATE NOT NULL,
  check_out DATE NOT NULL,
  -- S2: от 1 до 20 гостей в одном проживании
  guests INTEGER NOT NULL CHECK (guests BETWEEN 1 AND 20),
  CHECK (check_out > check_in)
);

CREATE TABLE reviews (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  -- CASCADE: отзыв принадлежит автору и удаляется вместе с ним
  user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  -- RESTRICT: отель с отзывами удалить нельзя — рейтинги отелей сохраняются
  hotel_id INTEGER NOT NULL REFERENCES hotels(id) ON DELETE RESTRICT,
  rating SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
  review_text TEXT,
  reviewed_at TIMESTAMP NOT NULL
);
