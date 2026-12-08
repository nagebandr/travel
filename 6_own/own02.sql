-- Вопрос: Какова выручка сервиса по месяцам (по оплатам) и как растёт
-- накопительный итог выручки с начала года?
--
-- Требование: запрос должен использовать оконную функцию (OVER).
-- Свои запросы не должны использовать таблицы и колонки промокодов: во втором прогоне smoke alter.sql не выполняется.

SELECT m.month,
       m.payments_count,
       m.revenue,
       SUM(m.revenue) OVER (ORDER BY m.month) AS revenue_running_total
FROM (
  SELECT DATE_TRUNC('month', p.paid_at)::DATE AS month,
         COUNT(*) AS payments_count,
         SUM(p.amount) AS revenue
  FROM payments p
  GROUP BY DATE_TRUNC('month', p.paid_at)
) m
ORDER BY m.month;
