-- 201 Number of measurement records, by measurement_concept_id, gender_concept_id
select
	201 as analysis_id,
    m.measurement_concept_id as stratum_1,
    p.gender_concept_id as stratum_2,
    COUNT(*) AS count_value
FROM @cdmDatabaseSchema.measurement m
JOIN @cdmDatabaseSchema.person p
    ON m.person_id = p.person_id
JOIN @cdmDatabaseSchema.observation_period op
    ON m.person_id = op.person_id
   AND m.measurement_date >= op.observation_period_start_date
   AND m.measurement_date <= op.observation_period_end_date
GROUP BY
    m.measurement_concept_id,
    p.gender_concept_id
ORDER BY
    m.measurement_concept_id,
    p.gender_concept_id;