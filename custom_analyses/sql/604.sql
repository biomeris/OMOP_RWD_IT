-- 604 Number of persons with at least one drug exposure record, by ATC 2nd level and 10-year age band at the event
-- (solo record dentro un observation_period, come le analisi 1xx-3xx)
WITH atc2 AS (
  -- classi ATC di 2° livello di ogni drug_concept_id (gerarchia ATC -> RxNorm)
  SELECT DISTINCT ca.descendant_concept_id AS drug_concept_id, a.concept_code AS atc2_code
  FROM @cdmDatabaseSchema.concept_ancestor ca
  JOIN @cdmDatabaseSchema.concept a
    ON a.concept_id = ca.ancestor_concept_id
   AND a.vocabulary_id = 'ATC'
   AND a.concept_class_id = 'ATC 2nd'
  WHERE ca.descendant_concept_id IN (SELECT DISTINCT drug_concept_id
                                     FROM @cdmDatabaseSchema.drug_exposure)
),
ev AS (
  -- un'esposizione con più classi ATC2 conta in ognuna; '0' = senza ATC
  SELECT de.person_id, de.drug_exposure_start_date AS event_date, de.visit_occurrence_id,
         COALESCE(a.atc2_code, '0') AS category
  FROM @cdmDatabaseSchema.drug_exposure de
  JOIN @cdmDatabaseSchema.observation_period op
    ON op.person_id = de.person_id
   AND de.drug_exposure_start_date >= op.observation_period_start_date
   AND de.drug_exposure_start_date <= op.observation_period_end_date
  LEFT JOIN atc2 a ON a.drug_concept_id = de.drug_concept_id
)
SELECT
  604 AS analysis_id,
  ev.category AS stratum_1,
  CAST(FLOOR((YEAR(ev.event_date) - p.year_of_birth) / 10) * 10 AS INT) AS stratum_2,
  COUNT(DISTINCT ev.person_id) AS count_value
FROM ev
JOIN @cdmDatabaseSchema.person p
  ON p.person_id = ev.person_id
GROUP BY
  ev.category,
  CAST(FLOOR((YEAR(ev.event_date) - p.year_of_birth) / 10) * 10 AS INT)
ORDER BY
  ev.category,
  CAST(FLOOR((YEAR(ev.event_date) - p.year_of_birth) / 10) * 10 AS INT);
