-- 302 Number of drug_exposure records, by drug_concept_id, age
SELECT
  302 as analysis_id,
    de.drug_concept_id as stratum_1,
    YEAR(de.drug_exposure_start_date) - p.year_of_birth AS stratum_2,
    COUNT(*) AS count_value
FROM @cdmDatabaseSchema.drug_exposure de
JOIN @cdmDatabaseSchema.person p
    ON de.person_id = p.person_id
JOIN @cdmDatabaseSchema.observation_period op
    ON de.person_id = op.person_id
   AND de.drug_exposure_start_date >= op.observation_period_start_date
   AND de.drug_exposure_start_date <= op.observation_period_end_date
GROUP BY
    de.drug_concept_id,
    YEAR(de.drug_exposure_start_date) - p.year_of_birth
ORDER BY
    de.drug_concept_id,
    stratum_2;
