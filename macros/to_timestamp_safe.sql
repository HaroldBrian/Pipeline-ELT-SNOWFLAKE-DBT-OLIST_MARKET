{# Convertit en timestamp et renvoie NULL si la valeur est invalide, sans bloquer le modèle. #}
{% macro to_timestamp_safe(column_name) %}
    {{ return(adapter.dispatch('to_timestamp_safe', 'olist_analytics')(column_name)) }}
{% endmacro %}

{% macro default__to_timestamp_safe(column_name) %}
    TRY_TO_TIMESTAMP_NTZ({{ column_name }})
{% endmacro %}

{% macro duckdb__to_timestamp_safe(column_name) %}
    TRY_CAST({{ column_name }} AS TIMESTAMP)
{% endmacro %}
