WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'olist_order_items') }}
),

renamed AS (
    SELECT
        order_id,
        order_item_id,
        product_id,
        seller_id,
        {{ to_timestamp_safe('shipping_limit_date') }} AS shipping_limit_at,
        price AS item_price,
        freight_value AS freight_value,
        (price + freight_value) AS total_item_value
    FROM source
)

SELECT * FROM renamed
