-- d02. Удаление отменённых заказов
--
-- Удалите отменённые заказы (cancelled), созданные раньше 2026-03-01, вместе с
-- их билетами и проживаниями.

DELETE FROM orders
WHERE status = 'cancelled'
  AND created_at < TIMESTAMP '2026-03-01 00:00:00';
