WITH orders AS (
    SELECT * FROM {{ ref('stg_olist_orders') }}
),

customers AS (
    SELECT * FROM {{ ref('stg_olist_customers') }}
),

payments AS (
    SELECT * FROM {{ ref('int_payment_aggregated') }}
),

reviews AS (
    SELECT order_id, max(review_score) as max_review_score FROM {{ ref('stg_olist_order_reviews') }} GROUP BY order_id
),

enriched AS (
    SELECT
        orders.order_id,
        orders.customer_id,
        orders.order_status,
        orders.order_at,
        orders.order_estimated_delivery_at,
        orders.order_approved_at,
        orders.order_delivered_customer_at,

        {{ dbt.datediff("orders.order_at", "orders.order_delivered_customer_at", "day") }} as delivery_days,
        {{ dbt.datediff("orders.order_estimated_delivery_at", "orders.order_delivered_customer_at", "day") }} as delivery_vs_estimated_days,

        customers.customer_unique_id,
        customers.customer_city,
        customers.customer_state,

        payments.total_paid,
        payments.nb_payment_lines,
        payments.main_payment_type,

        reviews.max_review_score
    FROM orders
    LEFT JOIN customers ON orders.customer_id = customers.customer_id
    LEFT JOIN payments ON orders.order_id = payments.order_id
    LEFT JOIN reviews ON orders.order_id = reviews.order_id
)

SELECT * FROM enriched
