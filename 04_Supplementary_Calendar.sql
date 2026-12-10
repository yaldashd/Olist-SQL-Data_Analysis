with maintable as (

select YEAR(ordertable.order_purchase_timestamp) as order_year
, month(ordertable.order_purchase_timestamp) as order_month

, sum(orderitem.price) as Total_revenue
, count(distinct(ordertable.order_id) ) as Total_orders
, sum(orderitem.freight_value) as Total_freight
, sum(orderitem.price) / count(distinct(ordertable.order_id)) as avg_order_value

from olist_orders_dataset ordertable
left join olist_order_items_dataset orderitem on ordertable.order_id=orderitem.order_id
where ordertable.order_status = 'delivered'
group by YEAR(ordertable.order_purchase_timestamp), month(ordertable.order_purchase_timestamp)

/*monthly sales performance
grouped by purchase year and month for delivered orders
metrics:Total revenue, orders, freight and average orders value*/
),

date_range AS (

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


olistcalender AS (

    -- Anchor Member
    SELECT
        start_month AS month_start,
        end_month,
        year(start_month) as order_year,
        month(start_month) as order_month
    FROM date_range

    UNION ALL

    -- Recursive Member
    SELECT
        DATEADD(MONTH, 1, month_start),
        end_month,
        year(month_start) as order_year,
        month(month_start) as order_month
    FROM olistcalender
    WHERE month_start < end_month
),

supplementarycalender as (

select calender.month_start,
coalesce(main.total_revenue,0) as Total_revenue,
coalesce(main.total_freight,0) as Total_freight,
coalesce(main.total_orders,0) as Total_orders,
main.avg_order_value
from olistcalender calender
left join maintable main 
on calender.order_year = main.order_year 
AND calender.order_month = main.order_month)


select * 
from supplementarycalender

