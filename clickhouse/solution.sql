-- Решение заданий по ClickHouse

-- 1. Создание таблицы
CREATE TABLE server_logs
(
    timestamp        DateTime,
    user_id          UInt32,
    endpoint         String,
    response_time_ms UInt32,
    status_code      UInt16
) ENGINE = MergeTree()
ORDER BY (endpoint, timestamp);


-- 2. Загрузка данных из CSV
-- Подсказка: можно использовать clickhouse-client с параметром --query
-- Пример команды (выполняется в терминале):
-- cat server_logs.csv | clickhouse-client --query="INSERT INTO server_logs FORMAT CSVWithNames"


-- 3. Запрос: Топ-5 самых медленных endpoint'ов (по среднему времени ответа)
SELECT
    endpoint,
    AVG(response_time_ms) AS avg_response_time
FROM server_logs
GROUP BY endpoint
ORDER BY avg_response_time DESC
LIMIT 5;


-- 4. Запрос: Количество запросов по часам за весь период в логах
SELECT
    toHour(timestamp) AS hour_of_day,
    COUNT(*) AS requests_count
FROM server_logs
GROUP BY hour_of_day
ORDER BY hour_of_day;


-- 5. Запрос: Процент ошибок (status_code >= 400) для каждого endpoint'а
SELECT
    endpoint,
    100.0 * SUM(CASE WHEN status_code >= 400 THEN 1 ELSE 0 END) / COUNT(*) AS error_percentage
FROM server_logs
GROUP BY endpoint
ORDER BY error_percentage DESC;
