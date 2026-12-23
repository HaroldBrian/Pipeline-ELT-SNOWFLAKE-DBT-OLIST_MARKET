{# Normalise un texte : sans espaces autour, en minuscules et sans accents.
   Exemple : ' São Paulo ' devient 'sao paulo'. #}
{% macro clean_text(column_name) %}
    TRANSLATE(LOWER(TRIM({{ column_name }})), 'áàâãäéèêíóôõöúüç', 'aaaaaeeeioooouuc')
{% endmacro %}
