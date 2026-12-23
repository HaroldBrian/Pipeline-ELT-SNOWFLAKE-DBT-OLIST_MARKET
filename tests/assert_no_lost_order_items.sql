-- aucune vente ne doit disparaître entre la source et la table de faits

SELECT
    source_items.order_id,
    source_items.order_item_id
FROM {{ ref('stg_olist_order_items') }} AS source_items
LEFT JOIN {{ ref('fct_order_items') }} AS facts
    ON source_items.order_id = facts.order_id
    AND source_items.order_item_id = facts.order_item_id
WHERE facts.order_id IS NULL
