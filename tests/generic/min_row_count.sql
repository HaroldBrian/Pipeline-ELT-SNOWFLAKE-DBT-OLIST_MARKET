{# Échoue si la table contient moins de lignes que prévu, par exemple après un chargement incomplet. #}
{% test min_row_count(model, min_rows) %}
    SELECT COUNT(*) AS nb_rows
    FROM {{ model }}
    HAVING COUNT(*) < {{ min_rows }}
{% endtest %}
