-- 204 Number of measurement records, by measurement_concept_id, visit_concept_id
select
	204 as analysis_id,
    m.measurement_concept_id as stratum_1,
    vo.visit_concept_id as stratum_2,
    COUNT(*) AS count_value
FROM @cdmDatabaseSchema.measurement m
JOIN @cdmDatabaseSchema.visit_occurrence vo
    ON m.visit_occurrence_id = vo.visit_occurrence_id
JOIN @cdmDatabaseSchema.observation_period op
    ON m.person_id = op.person_id
   AND m.measurement_date >= op.observation_period_start_date
   AND m.measurement_date <= op.observation_period_end_date
GROUP BY
    m.measurement_concept_id,
    vo.visit_concept_id
ORDER BY
    m.measurement_concept_id,
    vo.visit_concept_id;
