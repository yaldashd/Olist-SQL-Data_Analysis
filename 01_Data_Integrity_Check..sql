select * 
from olist_order_items_dataset oo
left join olist_products_dataset pp on oo.product_id = pp.product_id
where pp.product_id is null 
/* all products in order items table exist in products table*/

select *
from olist_order_items_dataset oo
left join olist_sellers_dataset ss on oo.seller_id = ss.seller_id
where ss.seller_id is null
/* all sellers in order items table exist in sellers table*/
