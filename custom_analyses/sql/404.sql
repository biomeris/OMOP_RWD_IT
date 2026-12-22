-- 404 Number of persons with at least one condition occurrence record, by ICD-9-CM chapter and 10-year age band at the event
-- (solo record dentro un observation_period, come le analisi 1xx-3xx)
WITH icd9 AS (
  -- codici ICD-9-CM del vocabolario, senza punto
  SELECT concept_id, UPPER(REPLACE(concept_code, '.', '')) AS icd9_code
  FROM @cdmDatabaseSchema.concept
  WHERE vocabulary_id = 'ICD9CM'
),
std_chapter AS (
  -- Il capitolo si ricava SOLO dal concept standard (condition_concept_id), come per i
  -- conteggi Achilles già aggregati: capitolo prevalente degli ICD-9-CM mappati su di
  -- esso ('Mapped from'), a parità di codici il capitolo con id minore.
  -- Source concept e source value NON vengono usati, per restare coerenti con quei conteggi.
  SELECT condition_concept_id, chapter_id
  FROM (
    SELECT s.condition_concept_id, s.chapter_id,
           ROW_NUMBER() OVER (PARTITION BY s.condition_concept_id
                              ORDER BY COUNT(*) DESC, s.chapter_id) AS rn
    FROM (
      SELECT DISTINCT cr.concept_id_1 AS condition_concept_id, i.icd9_code,
             CASE
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '001' AND '139' THEN 1
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '140' AND '239' THEN 2
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '240' AND '279' THEN 3
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '280' AND '289' THEN 4
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '290' AND '319' THEN 5
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '320' AND '389' THEN 6
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '390' AND '459' THEN 7
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '460' AND '519' THEN 8
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '520' AND '579' THEN 9
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '580' AND '629' THEN 10
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '630' AND '679' THEN 11
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '680' AND '709' THEN 12
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '710' AND '739' THEN 13
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '740' AND '759' THEN 14
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '760' AND '779' THEN 15
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '780' AND '799' THEN 16
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN '800' AND '999' THEN 17
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN 'V00' AND 'V99' THEN 18
               WHEN SUBSTRING(i.icd9_code, 1, 3) BETWEEN 'E00' AND 'E99' THEN 19
               ELSE 0
             END AS chapter_id
      FROM @cdmDatabaseSchema.concept_relationship cr
      JOIN icd9 i ON i.concept_id = cr.concept_id_2
      WHERE cr.relationship_id = 'Mapped from'
        AND cr.invalid_reason IS NULL
        AND cr.concept_id_1 IN (SELECT DISTINCT condition_concept_id
                                FROM @cdmDatabaseSchema.condition_occurrence
                                WHERE condition_concept_id <> 0)
    ) s
    WHERE s.chapter_id <> 0
    GROUP BY s.condition_concept_id, s.chapter_id
  ) x
  WHERE x.rn = 1
),
ev AS (
  -- 0 = concept standard senza ICD-9-CM mappati (o concept 0)
  SELECT co.person_id, co.condition_start_date AS event_date, co.visit_occurrence_id,
         COALESCE(m.chapter_id, 0) AS category
  FROM @cdmDatabaseSchema.condition_occurrence co
  JOIN @cdmDatabaseSchema.observation_period op
    ON op.person_id = co.person_id
   AND co.condition_start_date >= op.observation_period_start_date
   AND co.condition_start_date <= op.observation_period_end_date
  LEFT JOIN std_chapter m ON m.condition_concept_id = co.condition_concept_id
)
SELECT
  404 AS analysis_id,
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
