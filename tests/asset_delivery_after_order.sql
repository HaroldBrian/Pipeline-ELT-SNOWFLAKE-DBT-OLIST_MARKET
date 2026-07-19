-- une commande ne peut etre livrée avant qu'elle n'ait été payée

SELECT 
    order_id,
    order_at,
    order_delivered_customer_at
FROM {{ ref('fct_orders') }}
WHERE order_delivered_customer_at < order_at