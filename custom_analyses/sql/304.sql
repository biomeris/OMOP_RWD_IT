-- 304 Number of drug_exposure records, by drug_concept_id, visit_concept_id
select
	304 as analysis_id,
    de.drug_concept_id as stratum_1,
    vo.visit_concept_id as stratum_2,
    COUNT(*) AS count_value
FROM @cdmDatabaseSchema.drug_exposure de
JOIN @cdmDatabaseSchema.visit_occurrence vo
    ON de.visit_occurrence_id = vo.visit_occurrence_id
JOIN @cdmDatabaseSchema.observation_period op
    ON de.person_id = op.person_id
   AND de.drug_exposure_start_date >= op.observation_period_start_date
   AND de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY
    de.drug_concept_id,
    vo.visit_concept_id
ORDER BY
    de.drug_concept_id,
    vo.visit_concept_id;
