{% macro clean_text(text) %}
    TRIM(LOWER(REPLACE(REPLACE(REPLACE(text, 'ç', 'c'), 'ã', 'a'), 'á', 'a'), 'é', 'e')))
{% endmacro %}