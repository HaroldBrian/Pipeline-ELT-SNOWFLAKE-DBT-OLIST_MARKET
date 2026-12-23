WITH items AS (
    SELECT * FROM {{ ref('fct_order_items') }}
    WHERE order_status NOT IN ('canceled', 'unavailable')
),

orders AS (
    SELECT * FROM {{ ref('fct_orders') }}
),

monthly_sales AS (
    SELECT
        CAST({{ dbt.date_trunc('month', 'order_at') }} AS DATE) AS order_month,
        SUM(item_price) AS revenue,
        COUNT(DISTINCT order_id) AS nb_orders
    FROM items
    GROUP BY 1
),

monthly_deliveries AS (
    SELECT
        CAST({{ dbt.date_trunc('month', 'order_at') }} AS DATE) AS order_month,
        COUNT(*) AS nb_delivered_orders,
        AVG(CASE WHEN is_delivered_on_time THEN 1.0 ELSE 0.0 END) AS on_time_delivery_rate
    FROM orders
    WHERE is_delivered
        AND is_delivered_on_time IS NOT NULL
    GROUP BY 1
),

final AS (
    SELECT
        monthly_sales.order_month,
        monthly_sales.revenue,
        monthly_sales.nb_orders,
        monthly_sales.revenue / monthly_sales.nb_orders AS average_basket,
        COALESCE(monthly_deliveries.nb_delivered_orders, 0) AS nb_delivered_orders,
        monthly_deliveries.on_time_delivery_rate
    FROM monthly_sales
    LEFT JOIN monthly_deliveries
        ON monthly_sales.order_month = monthly_deliveries.order_month
)

SELECT * FROM final
