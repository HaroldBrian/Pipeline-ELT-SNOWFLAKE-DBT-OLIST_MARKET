WITH orders AS (
    SELECT * FROM {{ ref('int_orders_enriched') }}
),

final AS (
    SELECT
        order_id,
        customer_unique_id,
        order_status,
        order_at,
        order_estimated_delivery_at,
        order_approved_at,
        order_delivered_customer_at,
        delivery_days,
        delivery_vs_estimated_days,
        max_review_score,

        CASE 
            WHEN delivery_vs_estimated_days <= 0 THEN true else false end as is_delivered_on_time,
        CASE 
            WHEN order_status = 'delivered' THEN true else false end as is_delivered

    FROM orders
)

SELECT * FROM final