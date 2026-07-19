WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'olist_orders') }}
),

renamed AS (
    SELECT
        order_id,
        customer_id,
        order_status,
        try_to_timestamp_ntz(order_purchase_timestamp) AS order_at,
        try_to_timestamp_ntz(order_approved_at) AS order_approved_at,
        try_to_timestamp_ntz(order_delivered_carrier_date) AS order_delivered_carrier_at,
        try_to_timestamp_ntz(order_delivered_customer_date) AS order_delivered_customer_at,
        try_to_timestamp_ntz(order_estimated_delivery_date) AS order_estimated_delivery_at
    FROM source
)

SELECT *
FROM renamed