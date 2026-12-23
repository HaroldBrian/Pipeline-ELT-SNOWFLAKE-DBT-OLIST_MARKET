WITH orders AS (
    SELECT * FROM {{ ref('int_orders_enriched') }}
),

customer_orders AS (
    SELECT
        customer_unique_id,

        -- un client peut avoir déménagé : on garde l'adresse de sa dernière commande
        MAX_BY(customer_city, order_at) AS customer_city,
        MAX_BY(customer_state, order_at) AS customer_state,

        COUNT(DISTINCT order_id) AS nb_orders,
        SUM(total_paid) AS lifetime_value,
        MIN(order_at) AS first_order_at,
        MAX(order_at) AS last_order_at,
        AVG(max_review_score) AS avg_review_score
    FROM orders
    GROUP BY customer_unique_id
),

final AS (
    SELECT
        customer_unique_id,
        customer_state,
        customer_city,
        nb_orders,
        lifetime_value,
        first_order_at,
        last_order_at,
        avg_review_score,
        CASE
            WHEN nb_orders >= 3 THEN 'loyal'
            WHEN nb_orders = 2 THEN 'repeat'
            ELSE 'one time'
        END AS customer_segment
    FROM customer_orders
)

SELECT * FROM final
