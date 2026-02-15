CREATE DATABASE IF NOT EXISTS hw7;
USE hw7;

-- Таблица с полями user_id, action, expense
CREATE TABLE IF NOT EXISTS hw7.user_actions
(
    user_id UInt64,
    action  String,
    expense UInt64
) ENGINE = MergeTree
      ORDER BY (user_id, action, expense);

INSERT INTO hw7.user_actions (user_id, action, expense)
VALUES (1, 'view', 10),
       (1, 'view', 20),
       (1, 'click', 50),
       (1, 'purchase', 100),
       (2, 'view', 5),
       (2, 'click', 30),
       (2, 'click', 25),
       (2, 'purchase', 200),
       (3, 'view', 15),
       (3, 'view', 10),
       (3, 'purchase', 150);

select * from hw7.user_actions

DROP DICTIONARY IF EXISTS hw7.dict_user_emails_file;

CREATE DICTIONARY IF NOT EXISTS hw7.dict_user_emails_file
(
    user_id UInt64,
    email   String
)
PRIMARY KEY user_id
SOURCE(FILE(path '/var/lib/clickhouse/user_files/user_emails.tsv' format 'TabSeparated'))
LIFETIME(MIN 0 MAX 0)
LAYOUT(HASHED());

select * from hw7.dict_user_emails_file

SELECT
user_id,    
dictGet('hw7.dict_user_emails_file', 'email', user_id) AS email,
    action,
    expense,
    sum(expense) OVER (
        PARTITION BY action
        ORDER BY dictGet('hw7.dict_user_emails_file', 'email', user_id), user_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS expense_cumulative
FROM hw7.user_actions
ORDER BY email, action;