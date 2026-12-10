select Top 10 *

from (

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
) as metrics
order by Total_revenue desc

/* Finding: November 2017 ranked first with approximately 987765 in revenue*/