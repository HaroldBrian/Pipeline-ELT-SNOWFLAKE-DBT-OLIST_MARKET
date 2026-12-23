WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'olist_orders') }}
),

renamed AS (
    SELECT
        order_id,
        customer_id,
        order_status,
        {{ to_timestamp_safe('order_purchase_timestamp') }} AS order_at,
        {{ to_timestamp_safe('order_approved_at') }} AS order_approved_at,
        {{ to_timestamp_safe('order_delivered_carrier_date') }} AS order_delivered_carrier_at,
        {{ to_timestamp_safe('order_delivered_customer_date') }} AS order_delivered_customer_at,
        {{ to_timestamp_safe('order_estimated_delivery_date') }} AS order_estimated_delivery_at
    FROM source
)

SELECT *
FROM renamed
