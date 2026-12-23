-- une commande ne peut pas être livrée avant d'avoir été passée

SELECT 
    order_id,
    order_at,
    order_delivered_customer_at
FROM {{ ref('fct_orders') }}
WHERE order_delivered_customer_at < order_at
