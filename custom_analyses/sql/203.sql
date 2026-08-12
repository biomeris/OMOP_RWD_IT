-- 203 Number of measurement records, by measurement_concept_id, calendar year
SELECT
  203 as analysis_id,
    m.measurement_concept_id as stratum_1,
    YEAR(m.measurement_date) AS stratum_2,
    COUNT(*) AS count_value
FROM @cdmDatabaseSchema.measurement m
JOIN @cdmDatabaseSchema.observation_period op
    ON m.person_id = op.person_id
   AND m.measurement_date >= op.observation_period_start_date
   AND m.measurement_date <= op.observation_period_end_date
GROUP BY
    m.measurement_concept_id,
    YEAR(m.measurement_date)
ORDER BY
    m.measurement_concept_id,
    stratum_2;