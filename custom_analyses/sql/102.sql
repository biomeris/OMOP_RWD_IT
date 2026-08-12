-- 102 Number of condition occurrence records, by condition_concept_id, age
SELECT
  102 as analysis_id,
    co.condition_concept_id as stratum_1,
    YEAR(co.condition_start_date) - p.year_of_birth AS stratum_2,
    COUNT(*) AS count_value
FROM @cdmDatabaseSchema.condition_occurrence co
JOIN @cdmDatabaseSchema.person p
    ON co.person_id = p.person_id
JOIN @cdmDatabaseSchema.observation_period op
    ON co.person_id = op.person_id
   AND co.condition_start_date >= op.observation_period_start_date
   AND co.condition_start_date <= op.observation_period_end_date
GROUP BY
    co.condition_concept_id,
    YEAR(co.condition_start_date) - p.year_of_birth
ORDER BY
    co.condition_concept_id,
    stratum_2;