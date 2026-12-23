WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'olist_products') }}
),

renamed AS (
    SELECT
        product_id,
        product_category_name AS category_name_pt,
        product_weight_g AS weight_g,
        product_length_cm AS length_cm,
        product_height_cm AS height_cm,
        product_width_cm AS width_cm,
        product_photos_qty AS nb_photos
    FROM source
)

SELECT * FROM renamed
