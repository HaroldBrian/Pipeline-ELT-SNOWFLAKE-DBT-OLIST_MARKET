WITH payments AS (
    SELECT * FROM {{ ref('stg_olist_order_payments') }}
),

aggregated AS (
    SELECT
        order_id,
        SUM(payment_value) AS total_paid,
        COUNT(*) AS nb_payment_lines,
        MAX(nb_installments) AS max_installments,
        -- moyen de paiement de la plus grosse ligne : une commande peut en combiner plusieurs
        MAX_BY(payment_type, payment_value) AS main_payment_type
    FROM payments
    GROUP BY 1
)

SELECT * FROM aggregated
