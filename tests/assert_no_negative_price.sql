-- le prix d'un article doit être positif et ses frais de port ne peuvent pas être négatifs

SELECT
    order_id,
    order_item_id,
    item_price,
    freight_value
FROM {{ ref('fct_order_items') }}
WHERE item_price <= 0
    OR freight_value < 0
