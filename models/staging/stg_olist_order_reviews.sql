WITH source AS (
    SELECT * FROM {{ source('olist_raw', 'olist_order_reviews') }}
),

renamed AS (
    SELECT
        review_id,
        order_id,
        review_score,
        review_comment_title AS comment_title,
        review_comment_message AS comment_message,
        try_to_timestamp_ntz(review_creation_date) AS review_created_at,
        try_to_timestamp_ntz(review_answer_timestamp) AS review_answered_at
    FROM source
)

SELECT * FROM renamed