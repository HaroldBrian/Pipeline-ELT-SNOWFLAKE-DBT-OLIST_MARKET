{# Nom de ville homogène entre les tables : sans accents, avec des majuscules initiales. #}
{% macro clean_city(column_name) %}
    {{ return(adapter.dispatch('clean_city', 'olist_analytics')(column_name)) }}
{% endmacro %}

{% macro default__clean_city(column_name) %}
    INITCAP({{ clean_text(column_name) }})
{% endmacro %}

{# DuckDB (utilisé par la CI) n'a pas de fonction INITCAP. #}
{% macro duckdb__clean_city(column_name) %}
    ARRAY_TO_STRING(
        LIST_TRANSFORM(
            STRING_SPLIT({{ clean_text(column_name) }}, ' '),
            lambda mot : UPPER(mot[1]) || mot[2:]
        ),
        ' '
    )
{% endmacro %}
