-- 104 Number of condition occurrence records, by condition_concept_id, visit_concept_id
select
	104 as analysis_id,
    co.condition_concept_id as stratum_1,
    vo.visit_concept_id as stratum_2,
    COUNT(*) AS count_value
FROM @cdmDatabaseSchema.condition_occurrence co
JOIN @cdmDatabaseSchema.visit_occurrence vo
    ON co.visit_occurrence_id = vo.visit_occurrence_id
JOIN @cdmDatabaseSchema.observation_period op
    ON co.person_id = op.person_id
   AND co.condition_start_date >= op.observation_period_start_date
   AND co.condition_start_date <= op.observation_period_end_date
GROUP BY
    co.condition_concept_id,
    vo.visit_concept_id
ORDER BY
    co.condition_concept_id,
    vo.visit_concept_id;
