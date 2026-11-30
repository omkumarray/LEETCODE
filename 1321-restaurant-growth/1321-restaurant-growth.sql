# Write your MySQL query statement below
WITH sample AS (
    SELECT
        visited_on,
        SUM(amount) AS amount
    FROM Customer
    GROUP BY visited_on
),
cte AS (
    SELECT
        visited_on,
        amount,
        SUM(amount) OVER (
            ORDER BY visited_on
        ) AS running_sum
    FROM sample
),
week_details AS (
    SELECT
        visited_on,
        amount,
        running_sum,
        LAG(running_sum, 6) OVER (
            ORDER BY visited_on
        ) AS prev_amount,
        LAG(amount, 6) OVER (
            ORDER BY visited_on
        ) AS first_day_amount
    FROM cte
)
SELECT
    visited_on,
    running_sum - prev_amount + first_day_amount AS amount,
    ROUND(
        (running_sum - prev_amount + first_day_amount) / 7,
        2
    ) AS average_amount
FROM week_details
WHERE prev_amount IS NOT NULL
ORDER BY visited_on;