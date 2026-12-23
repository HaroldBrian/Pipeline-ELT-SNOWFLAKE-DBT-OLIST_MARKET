WITH days AS (
    {{ dbt_utils.date_spine(
        datepart="day",
        start_date="CAST('2016-01-01' AS DATE)",
        end_date="CAST('2019-01-01' AS DATE)"
    ) }}
)

SELECT CAST(date_day AS DATE) AS date_day
FROM days
