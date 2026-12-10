WITH date_range AS (

    SELECT
        DATEFROMPARTS(
            YEAR(MIN(order_purchase_timestamp)),
            MONTH(MIN(order_purchase_timestamp)),
            1
        ) AS start_month,

        DATEFROMPARTS(
            YEAR(MAX(order_purchase_timestamp)),
            MONTH(MAX(order_purchase_timestamp)),
            1
        ) AS end_month

    FROM olist_orders_dataset
),

olistcalendar AS (

    -- Anchor Member
    SELECT
        start_month AS month_start,
        end_month
    FROM date_range

    UNION ALL

    -- Recursive Member
    SELECT
        DATEADD(MONTH, 1, month_start),
        end_month
    FROM olistcalendar
    WHERE month_start < end_month
)

SELECT
    month_start,
    YEAR(month_start) AS order_year,
    MONTH(month_start) AS order_month
FROM olistcalendar
ORDER BY month_start
OPTION (MAXRECURSION 0);
