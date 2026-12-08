-- Эволюция схемы: промокоды
--
-- Сервис запускает промокоды. Промокод — это код (уникален), скидка в
-- процентах (целое число от 1 до 50) и срок действия: дата начала valid_from и
-- дата окончания valid_until (тип DATE, valid_from не позже valid_until).
-- valid_until — дата, а не момент времени: промокод действует до конца дня
-- valid_until включительно, то есть заказ, созданный в день valid_until в
-- любое время, ещё в сроке. К заказу можно применить не больше одного
-- промокода (у заказа промокода может и не быть). В alter.sql добавьте
-- промокоды из списка промокодов ниже и примените их к заказам по списку
-- применений ниже (номер заказа → код). Промокод BLACKFRIDAY50 — акция,
-- которая ещё не началась (valid_from позже «сегодня», 2026-11-01), поэтому
-- заказов с ним пока нет: ни одного применения у него быть не должно.
--
-- Промокоды (code, discount_percent, valid_from, valid_until):
--   NEWYEAR10, 10, 2026-01-01, 2026-01-10
--   MAYDAY15, 15, 2026-04-25, 2026-05-02
--   SUMMER20, 20, 2026-06-01, 2026-08-31
--   AUTUMN5, 5, 2026-10-01, 2026-10-31
--   BLACKFRIDAY50, 50, 2026-11-27, 2026-11-30
--
-- Применение к заказам (номер заказа -> код):
--   TP-10001 -> NEWYEAR10
--   TP-10010 -> NEWYEAR10
--   TP-10013 -> NEWYEAR10
--   TP-10016 -> NEWYEAR10
--   TP-10053 -> MAYDAY15
--   TP-10054 -> MAYDAY15
--   TP-10057 -> MAYDAY15
--   TP-10060 -> MAYDAY15
--   TP-10061 -> MAYDAY15
--   TP-10097 -> SUMMER20
--   TP-10113 -> SUMMER20
--   TP-10125 -> SUMMER20
--   TP-10159 -> AUTUMN5
--   TP-10162 -> AUTUMN5

CREATE TABLE promos (
  id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  code VARCHAR(50) NOT NULL UNIQUE,
  discount_percent SMALLINT NOT NULL CHECK (discount_percent BETWEEN 1 AND 50),
  valid_from DATE NOT NULL,
  valid_until DATE NOT NULL,
  CHECK (valid_from <= valid_until)
);

ALTER TABLE orders
  ADD COLUMN promo_id INTEGER REFERENCES promos(id) ON DELETE SET NULL;

INSERT INTO promos (code, discount_percent, valid_from, valid_until) VALUES
('NEWYEAR10', 10, DATE '2026-01-01', DATE '2026-01-10'),
('MAYDAY15', 15, DATE '2026-04-25', DATE '2026-05-02'),
('SUMMER20', 20, DATE '2026-06-01', DATE '2026-08-31'),
('AUTUMN5', 5, DATE '2026-10-01', DATE '2026-10-31'),
('BLACKFRIDAY50', 50, DATE '2026-11-27', DATE '2026-11-30');

UPDATE orders o
SET promo_id = p.id
FROM promos p
JOIN (VALUES
 ('TP-10001','NEWYEAR10'), ('TP-10010','NEWYEAR10'), ('TP-10013','NEWYEAR10'), ('TP-10016','NEWYEAR10'),
 ('TP-10053','MAYDAY15'), ('TP-10054','MAYDAY15'), ('TP-10057','MAYDAY15'), ('TP-10060','MAYDAY15'), ('TP-10061','MAYDAY15'),
 ('TP-10097','SUMMER20'), ('TP-10113','SUMMER20'), ('TP-10125','SUMMER20'),
 ('TP-10159','AUTUMN5'), ('TP-10162','AUTUMN5')
) app(order_number, promo_code) ON app.promo_code = p.code
WHERE o.order_number = app.order_number;
