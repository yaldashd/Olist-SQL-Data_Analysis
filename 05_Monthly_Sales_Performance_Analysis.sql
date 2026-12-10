DROP TABLE IF EXISTS #MonthlySales;

select DATEFROMPARTS(YEAR(ordertable.order_purchase_timestamp),
                    month(ordertable.order_purchase_timestamp),1) as main_date

, sum(orderitem.price) as Total_revenue
, count(distinct(ordertable.order_id) ) as Total_orders
, sum(orderitem.freight_value) as Total_freight
, sum(orderitem.price) / count(distinct(ordertable.order_id)) as avg_order_value

INTO #MonthlySales

from olist_orders_dataset ordertable
left join olist_order_items_dataset orderitem
on ordertable.order_id=orderitem.order_id

where ordertable.order_status = 'delivered'

group by DATEFROMPARTS(YEAR(ordertable.order_purchase_timestamp),
                    month(ordertable.order_purchase_timestamp),1);


DROP TABLE IF EXISTS #Calendar;

;with date_range AS (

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

olistcalendar(start_month,end_month) AS (

    -- Anchor Member
    SELECT
        start_month,
        end_month
    FROM date_range

    UNION ALL

    -- Recursive Member
    SELECT
        DATEADD(MONTH, 1, start_month),
        end_month
    FROM olistcalendar
    WHERE start_month < end_month
)

SELECT start_month
INTO #Calendar
FROM olistcalendar

OPTION (MAXRECURSION 100);

;with supplementarycalendar as (

select calendar.start_month,

coalesce(main.total_revenue,0) as Total_revenue,
coalesce(main.total_freight,0) as Total_freight,
coalesce(main.total_orders,0) as Total_orders

from #Calendar calendar

left join #MonthlySales main
on calendar.start_month = main.main_date
),

previous_month as (

select *,
lag(total_revenue) over (order by start_month) as previous_month_revenue

from supplementarycalendar
)

select start_month,Total_revenue, previous_month_revenue

,(Total_revenue - previous_month_revenue) * 100.0
    / nullif(previous_month_revenue,0) as monthly_growth_percentage

,AVG (Total_revenue) over (
    order by start_month
    rows between 2 preceding and current row
) as three_month_average

,sum (Total_revenue) over (
    order by start_month
    rows between unbounded preceding and current row
) as cumulative_revenue

from previous_month

ORDER BY start_month;