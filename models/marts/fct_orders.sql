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
        total_paid,
        main_payment_type,
        max_review_score,

        -- reste NULL tant que la commande n'est pas livrée : ce n'est pas un retard
        delivery_vs_estimated_days <= 0 AS is_delivered_on_time,
        order_status = 'delivered' AS is_delivered

    FROM orders
)

SELECT * FROM final
