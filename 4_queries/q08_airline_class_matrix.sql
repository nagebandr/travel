-- q08. Матрица авиакомпания × класс
--
-- Постройте матрицу «авиакомпания × класс билета» (economy, comfort,
-- business): для каждой пары выведите число проданных билетов, включая нули.
-- Учитываются все билеты независимо от статуса заказа.
--
-- Параметры:
--   classes = economy, comfort, business
--
-- Вывод (колонки строго в этом порядке): airline_name, ticket_class,
-- tickets_count
-- Сортировка: airline_name, ticket_class
-- Баллы: 10

SELECT a.name AS airline_name,
       cls.ticket_class,
       COUNT(t.id) AS tickets_count
FROM airlines a
CROSS JOIN (VALUES ('economy'), ('comfort'), ('business')) cls(ticket_class)
LEFT JOIN flight_routes fr ON fr.airline_id = a.id
LEFT JOIN flights f ON f.route_id = fr.id
LEFT JOIN tickets t ON t.flight_id = f.id AND t.ticket_class = cls.ticket_class
GROUP BY a.id, a.name, cls.ticket_class
ORDER BY a.name, cls.ticket_class;
