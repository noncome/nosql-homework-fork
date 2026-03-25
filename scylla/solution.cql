-- Пользователи
CREATE TABLE users (
    user_id int PRIMARY KEY,
    username text,
    email text
);

-- Посты пользователя
CREATE TABLE user_posts (
    user_id int,
    created_at timestamp,
    post_id int,
    username text,
    content text,
    PRIMARY KEY (user_id, created_at)
) WITH CLUSTERING ORDER BY (created_at DESC);

-- Посты по теме и дню
CREATE TABLE user_posts_by_topic_day (
    topic_id int,
    post_day date,
    created_at timestamp,
    user_id int,
    username text,
    post_id int,
    PRIMARY KEY ((topic_id, post_day), created_at, user_id)
) WITH CLUSTERING ORDER BY (created_at DESC);

-- Посты заданного пользователя, упорядоченные по времени создания поста (сначала новые).
SELECT post_id, content, created_at
FROM user_posts
WHERE user_id = 1;

-- Последний пост заданного пользователя
SELECT post_id, content, created_at, username
FROM user_posts
WHERE user_id = 1
LIMIT 1;

-- Посты заданного пользователя после заданной даты
SELECT post_id, content, created_at
FROM user_posts
WHERE user_id = 1 AND created_at > '2026-03-01';

-- Пользователи, сделавшие пост в заданный день по заданной теме, сначала новые
SELECT user_id, username, post_id, created_at
FROM user_posts_by_topic_day
WHERE topic_id = 10 AND post_day = '2026-03-24';