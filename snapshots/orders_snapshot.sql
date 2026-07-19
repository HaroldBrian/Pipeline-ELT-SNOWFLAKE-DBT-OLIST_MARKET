{% snapshot orders_snapshot %}

{{ config(
    target_schema='snapshots',
    unique_key='order_id',
    strategy='check',
    check_cols=['order_status']
) }}

    SELECT 
        order_id,
        customer_id,
        order_status,
        order_at,
        order_delivered_customer_at
    FROM {{ ref('stg_olist_orders') }}
    
{% endsnapshot %}