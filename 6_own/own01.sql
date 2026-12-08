-- Вопрос: Какие клиенты действительно жили в отеле и поставили ему низкую оценку
-- (ниже 3)? Кому из них стоит позвонить отделу качества?
--
-- Требование: запрос должен использовать JOIN.
-- Свои запросы не должны использовать таблицы и колонки промокодов: во втором прогоне smoke alter.sql не выполняется.

SELECT DISTINCT u.email AS user_email,
       h.name AS hotel_name,
       r.rating
FROM users u
JOIN orders o ON o.user_id = u.id
JOIN stays s ON s.order_id = o.id
JOIN hotels h ON h.id = s.hotel_id
JOIN reviews r ON r.user_id = u.id AND r.hotel_id = h.id
WHERE r.rating < 3
ORDER BY u.email, h.name, r.rating;
