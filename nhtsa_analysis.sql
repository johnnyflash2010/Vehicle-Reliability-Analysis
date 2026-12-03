-- Query 1 – Complaints by model year
SELECT v.model_year,
       COUNT(*) AS total_complaints
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
GROUP BY v.model_year
ORDER BY v.model_year;


-- Query 2 – Top 20 vehicle makes by complaints
SELECT v.make,
       COUNT(*) AS total_complaints
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
GROUP BY v.make
ORDER BY total_complaints DESC
FETCH FIRST 20 ROWS ONLY;


-- Query 3 – Top 20 vehicle models by complaints
SELECT v.make,
       v.model,
       COUNT(*) AS total_complaints
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
GROUP BY v.make, v.model
ORDER BY total_complaints DESC
FETCH FIRST 20 ROWS ONLY;


-- Query 4 - Complaints by make, model and year
SELECT v.make,
       v.model,
       v.model_year,
       COUNT(*) AS total_complaints
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
GROUP BY v.make, v.model, v.model_year
ORDER BY total_complaints DESC
FETCH FIRST 20 ROWS ONLY;


-- Query 5 - Most common component complaints
SELECT co.component_name,
       COUNT(*) AS total_complaints
FROM complaints c
JOIN components co
    ON c.component_id = co.component_id
GROUP BY co.component_name
ORDER BY total_complaints DESC
FETCH FIRST 20 ROWS ONLY;


-- Query 6 - Percentage of complaints by model year
SELECT v.model_year,
       COUNT(*) AS total_complaints,
       ROUND(
           COUNT(*) * 100 /
           SUM(COUNT(*)) OVER (), 2
       ) AS complaint_percentage
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
GROUP BY v.model_year
ORDER BY v.model_year;

-- Query 7 – Review the COMPLAINTS table structure
DESC complaints;


-- Query 8 - Unique complaints versus total records
-- Will help avoid counting the same complaint multiple times when it involves 
-- multiple components
SELECT COUNT(*) AS total_records,
       COUNT(DISTINCT odi_number) AS unique_complaints,
       COUNT(*) - COUNT(DISTINCT odi_number)
           AS additional_records
FROM complaints;


-- Query 9 - Average and median reported failure mileage
-- Will help identify makes with higher mileage at the time of reported 
-- problems.
SELECT v.make,
       COUNT(c.mileage) AS mileage_records,
       ROUND(AVG(c.mileage)) AS avg_mileage,
       ROUND(MEDIAN(c.mileage)) AS median_mileage
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
WHERE c.mileage > 0
GROUP BY v.make
HAVING COUNT(c.mileage) >= 100
ORDER BY avg_mileage DESC;


-- Query 10 - Reported failure mileage by model
SELECT v.make,
       v.model,
       COUNT(c.mileage) AS mileage_records,
       ROUND(AVG(c.mileage)) AS avg_mileage,
       ROUND(MEDIAN(c.mileage)) AS median_mileage
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
WHERE c.mileage > 0
GROUP BY v.make, v.model
HAVING COUNT(c.mileage) >= 100
ORDER BY avg_mileage DESC
FETCH FIRST 25 ROWS ONLY;


-- Query 11 - Mechanical reliability complaints
SELECT v.make,
       v.model,
       COUNT(DISTINCT c.odi_number)
           AS mechanical_complaints,
       ROUND(AVG(
           CASE WHEN c.mileage > 0
                THEN c.mileage END
       )) AS avg_mileage
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
JOIN components co
    ON c.component_id = co.component_id
WHERE co.component_name IN ('ENGINE', 'POWER TRAIN')
GROUP BY v.make, v.model
ORDER BY mechanical_complaints DESC
FETCH FIRST 25 ROWS ONLY;


-- Query 12 - Serious safety complaints by make
SELECT v.make,
       COUNT(DISTINCT c.odi_number) AS total_complaints,
       COUNT(DISTINCT CASE WHEN c.crash = 'Y'
           THEN c.odi_number END) AS crash_complaints,
       COUNT(DISTINCT CASE WHEN c.fire = 'Y'
           THEN c.odi_number END) AS fire_complaints,
       COUNT(DISTINCT CASE WHEN c.injuries > 0
           THEN c.odi_number END) AS injury_complaints,
       COUNT(DISTINCT CASE WHEN c.deaths > 0
           THEN c.odi_number END) AS fatality_complaints
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
GROUP BY v.make
ORDER BY crash_complaints DESC
FETCH FIRST 20 ROWS ONLY;


-- Query 13 - Mileage data quality
-- Determine whether the dataset contains unrealistic mileage values
SELECT COUNT(*) AS total_records,
       COUNT(mileage) AS nonnull_mileage_records,
       MIN(mileage) AS min_mileage,
       MAX(mileage) AS max_mileage,
       ROUND(AVG(mileage)) AS avg_mileage,
       ROUND(MEDIAN(mileage)) AS median_mileage,
       COUNT(CASE WHEN mileage > 300000
                  THEN 1 END) AS over_300k,
       COUNT(CASE WHEN mileage > 500000
                  THEN 1 END) AS over_500k,
       COUNT(CASE WHEN mileage IS NULL OR mileage = 0
                  THEN 1 END) AS missing_or_zero
FROM complaints;


-- Query 14 - Identify vehicle makes
-- Separate everyday passenger vehicles from motorcycles, commercial trucks, 
-- trailers and RVs
SELECT v.make,
       COUNT(DISTINCT v.vehicle_id) AS vehicle_types,
       COUNT(DISTINCT c.odi_number) AS total_complaints
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
GROUP BY v.make
ORDER BY total_complaints DESC;


-- Query 15 - Mechanical component categories
SELECT co.component_name,
       COUNT(DISTINCT c.odi_number) AS total_complaints
FROM complaints c
JOIN components co
    ON c.component_id = co.component_id
WHERE co.component_name LIKE '%ENGINE%'
   OR co.component_name LIKE '%POWER TRAIN%'
   OR co.component_name LIKE '%TRANSMISSION%'
GROUP BY co.component_name
ORDER BY total_complaints DESC;


-- Query 16 - Mileage by unique complaint and model
-- Use CTE to consolidate repeated complaint numbers before calculating average
-- and median mileage.
WITH unique_complaints AS (
    SELECT v.make,
           v.model,
           c.odi_number,
           MEDIAN(c.mileage) AS mileage
    FROM vehicles v
    JOIN complaints c
        ON v.vehicle_id = c.vehicle_id
    WHERE c.mileage BETWEEN 1 AND 500000
    GROUP BY v.make, v.model, c.odi_number
)
SELECT make,
       model,
       COUNT(*) AS mileage_reports,
       ROUND(AVG(mileage)) AS avg_mileage,
       ROUND(MEDIAN(mileage)) AS median_mileage
FROM unique_complaints
GROUP BY make, model
HAVING COUNT(*) >= 100
ORDER BY median_mileage DESC
FETCH FIRST 25 ROWS ONLY;


-- Query 17 - Expanded mechanical complaints
SELECT v.make,
       v.model,
       COUNT(DISTINCT c.odi_number)
           AS mechanical_complaints
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
JOIN components co
    ON c.component_id = co.component_id
WHERE co.component_name LIKE '%ENGINE%'
   OR co.component_name LIKE '%POWER TRAIN%'
   OR co.component_name LIKE '%TRANSMISSION%'
GROUP BY v.make, v.model
ORDER BY mechanical_complaints DESC
FETCH FIRST 25 ROWS ONLY;


-- Query 18 - Mechanical complaint percentage
SELECT v.make,
       v.model,
       COUNT(DISTINCT c.odi_number)
           AS total_complaints,
       COUNT(DISTINCT CASE
           WHEN co.component_name LIKE '%ENGINE%'
             OR co.component_name LIKE '%POWER TRAIN%'
             OR co.component_name LIKE '%TRANSMISSION%'
           THEN c.odi_number
       END) AS mechanical_complaints,
       ROUND(
           COUNT(DISTINCT CASE
               WHEN co.component_name LIKE '%ENGINE%'
                 OR co.component_name LIKE '%POWER TRAIN%'
                 OR co.component_name LIKE '%TRANSMISSION%'
               THEN c.odi_number
           END) * 100 /
           COUNT(DISTINCT c.odi_number), 2
       ) AS mechanical_pct
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
JOIN components co
    ON c.component_id = co.component_id
GROUP BY v.make, v.model
HAVING COUNT(DISTINCT c.odi_number) >= 100
ORDER BY mechanical_pct ASC
FETCH FIRST 25 ROWS ONLY;


-- Query 19 - Serious safety complaint percentage
SELECT v.make,
       v.model,
       COUNT(DISTINCT c.odi_number)
           AS total_complaints,
       COUNT(DISTINCT CASE
           WHEN c.crash = 'Y'
             OR c.fire = 'Y'
             OR c.injuries > 0
             OR c.deaths > 0
           THEN c.odi_number
       END) AS serious_complaints,
       ROUND(
           COUNT(DISTINCT CASE
               WHEN c.crash = 'Y'
                 OR c.fire = 'Y'
                 OR c.injuries > 0
                 OR c.deaths > 0
               THEN c.odi_number
           END) * 100 /
           COUNT(DISTINCT c.odi_number), 2
       ) AS serious_pct
FROM vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
GROUP BY v.make, v.model
HAVING COUNT(DISTINCT c.odi_number) >= 100
ORDER BY serious_pct ASC
FETCH FIRST 25 ROWS ONLY;


-- Query 20 - Vehicle classification review
-- Which vehicles should be included in the final study
SELECT make,
       model,
       COUNT(DISTINCT model_year) AS model_years
FROM vehicles
GROUP BY make, model
ORDER BY make, model;


-- Query 21 - Create passenger vehicle view
-- Creates an SQL VIEW containing selected passenger vehicle makes
-- This will xclude most motorcycle, trailer and RV manufacturers
CREATE OR REPLACE VIEW passenger_vehicles AS
SELECT vehicle_id,
       manufacturer_id,
       CASE
           WHEN make = 'MERCEDES BENZ'
           THEN 'MERCEDES-BENZ'
           ELSE make
       END AS make,
       model,
       model_year
FROM vehicles
WHERE make IN (
    'ACURA', 'AUDI', 'BMW', 'BUICK',
    'CADILLAC', 'CHEVROLET', 'CHRYSLER',
    'DODGE', 'FORD', 'GMC', 'HONDA',
    'HUMMER', 'HYUNDAI', 'INFINITI',
    'ISUZU', 'JAGUAR', 'JEEP', 'KIA',
    'LAND ROVER', 'LEXUS', 'LINCOLN',
    'MAZDA', 'MERCEDES BENZ',
    'MERCEDES-BENZ', 'MERCURY', 'MINI',
    'MITSUBISHI', 'NISSAN', 'PONTIAC',
    'PORSCHE', 'RAM', 'SAAB', 'SATURN',
    'SCION', 'SUBARU', 'TOYOTA',
    'VOLKSWAGEN', 'VOLVO'
)
AND model_year BETWEEN 2006 AND 2011;


-- Query 22 - Verify passenger vehicle view dataset
SELECT COUNT(DISTINCT v.vehicle_id)
           AS vehicle_types,
       COUNT(DISTINCT v.make)
           AS total_makes,
       COUNT(*) AS complaint_records,
       COUNT(DISTINCT c.odi_number)
           AS unique_complaints
FROM passenger_vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id;
    
    
-- Query 23 - Review qualifying vehicle models to produces a more manageable 
-- list of models with at least 100 unique complaints.

SELECT v.make,
       v.model,
       COUNT(DISTINCT c.odi_number)
           AS total_complaints
FROM passenger_vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
GROUP BY v.make, v.model
HAVING COUNT(DISTINCT c.odi_number) >= 100
ORDER BY v.make, v.model;


-- Query 24 - Combined reliability indicators
-- This combines Common Table Expressions (CTEs), Multiple table joins, 
-- Conditional aggregation, Data quality filtering, Duplicate complaint 
-- consolidation, Average and median calculations, Percentage calculations, 
-- Minimum sample size requirements
-- Create reliability metrics view
CREATE OR REPLACE VIEW vehicle_reliability_metrics AS
WITH complaint_summary AS (
    SELECT v.make,
           v.model,
           c.odi_number,

           MEDIAN(CASE
               WHEN c.mileage BETWEEN 1 AND 500000
               THEN c.mileage
           END) AS mileage,

           MAX(CASE
               WHEN co.component_name LIKE '%ENGINE%'
                 OR co.component_name LIKE '%POWER TRAIN%'
                 OR co.component_name LIKE '%TRANSMISSION%'
               THEN 1 ELSE 0
           END) AS mechanical_flag,

           MAX(CASE
               WHEN c.crash = 'Y'
                 OR c.fire = 'Y'
                 OR c.injuries > 0
                 OR c.deaths > 0
               THEN 1 ELSE 0
           END) AS serious_flag

    FROM passenger_vehicles v
    JOIN complaints c
        ON v.vehicle_id = c.vehicle_id
    JOIN components co
        ON c.component_id = co.component_id

    GROUP BY v.make, v.model, c.odi_number
)

SELECT make,
       model,
       COUNT(*) AS total_complaints,
       COUNT(mileage) AS mileage_reports,
       ROUND(AVG(mileage)) AS avg_mileage,
       ROUND(MEDIAN(mileage)) AS median_mileage,

       SUM(mechanical_flag) AS mechanical_complaints,
       ROUND(AVG(mechanical_flag) * 100, 2)
           AS mechanical_pct,

       SUM(serious_flag) AS serious_complaints,
       ROUND(AVG(serious_flag) * 100, 2)
           AS serious_pct

FROM complaint_summary
GROUP BY make, model
HAVING COUNT(mileage) >= 100


-- Query 26 - Weighted vehicle reliability rankings
WITH reliability_scores AS (
    SELECT make,
           model,
           total_complaints,
           mileage_reports,
           median_mileage,
           mechanical_pct,
           serious_pct,

           PERCENT_RANK() OVER (
               ORDER BY median_mileage
           ) * 100 AS mileage_score,

           PERCENT_RANK() OVER (
               ORDER BY mechanical_pct DESC
           ) * 100 AS mechanical_score,

           PERCENT_RANK() OVER (
               ORDER BY serious_pct DESC
           ) * 100 AS safety_score

    FROM vehicle_reliability_metrics
),
final_scores AS (
    SELECT reliability_scores.*,
           ROUND(
               mileage_score * 0.40 +
               mechanical_score * 0.40 +
               safety_score * 0.20, 2
           ) AS reliability_score
    FROM reliability_scores
)
SELECT RANK() OVER (
           ORDER BY reliability_score DESC
       ) AS reliability_rank,
       make,
       model,
       total_complaints,
       mileage_reports,
       median_mileage,
       mechanical_pct,
       serious_pct,
       reliability_score
FROM final_scores
ORDER BY reliability_rank, make, model
FETCH FIRST 25 ROWS ONLY;


-- Query 27 - Summary of qualifying vehicle models
SELECT COUNT(*) AS qualifying_models,
       COUNT(DISTINCT make) AS total_makes,
       SUM(total_complaints) AS total_complaints,
       SUM(mileage_reports) AS valid_mileage_reports,
       ROUND(AVG(median_mileage)) AS avg_median_mileage,
       ROUND(AVG(mechanical_pct), 2) AS avg_mechanical_pct,
       ROUND(AVG(serious_pct), 2) AS avg_serious_pct
FROM vehicle_reliability_metrics;


-- Query 28 - Reliability rankings by make
-- Compare manufacturers based on their qualifying models.
WITH reliability_scores AS (
    SELECT make,
           model,
           PERCENT_RANK() OVER (
               ORDER BY median_mileage
           ) * 100 AS mileage_score,

           PERCENT_RANK() OVER (
               ORDER BY mechanical_pct DESC
           ) * 100 AS mechanical_score,

           PERCENT_RANK() OVER (
               ORDER BY serious_pct DESC
           ) * 100 AS safety_score

    FROM vehicle_reliability_metrics
)
SELECT make,
       COUNT(*) AS qualifying_models,
       ROUND(AVG(
           mileage_score * 0.40 +
           mechanical_score * 0.40 +
           safety_score * 0.20
       ), 2) AS avg_reliability_score
FROM reliability_scores
GROUP BY make
HAVING COUNT(*) >= 3
ORDER BY avg_reliability_score DESC;


-- Query 29 - Vehicle make data quality review
SELECT make,
       COUNT(*) AS qualifying_models,
       SUM(total_complaints) AS total_complaints,
       SUM(mileage_reports) AS mileage_reports
FROM vehicle_reliability_metrics
GROUP BY make
ORDER BY make;


-- Query 30 - Final vehicle classification review
-- Check for inconsistent model names and any commercial vehicles
SELECT make,
       model,
       total_complaints,
       mileage_reports,
       median_mileage
FROM vehicle_reliability_metrics
ORDER BY make, model;


-- Query 31 - Identify inconsistent make names
SELECT REPLACE(REPLACE(make, '-', ''), ' ', '')
           AS normalized_make,
       COUNT(DISTINCT make) AS name_variations,
       LISTAGG(DISTINCT make, ', ')
           WITHIN GROUP (ORDER BY make) AS original_names
FROM vehicles
GROUP BY REPLACE(REPLACE(make, '-', ''), ' ', '')
HAVING COUNT(DISTINCT make) > 1
ORDER BY normalized_make;


-- Query 32 - Standardize passenger vehicle data
-- This corrects Mercedes-Benz naming inconsistency and removes the identified 
-- BMW motorcycle .
CREATE OR REPLACE VIEW passenger_vehicles AS
SELECT vehicle_id,
       manufacturer_id,
       CASE
           WHEN make = 'MERCEDES BENZ'
           THEN 'MERCEDES-BENZ'
           ELSE make
       END AS make,
       model,
       model_year
FROM vehicles
WHERE make IN (
    'ACURA', 'AUDI', 'BMW', 'BUICK',
    'CADILLAC', 'CHEVROLET', 'CHRYSLER',
    'DODGE', 'FORD', 'GMC', 'HONDA',
    'HUMMER', 'HYUNDAI', 'INFINITI',
    'ISUZU', 'JAGUAR', 'JEEP', 'KIA',
    'LAND ROVER', 'LEXUS', 'LINCOLN',
    'MAZDA', 'MERCEDES BENZ',
    'MERCEDES-BENZ', 'MERCURY', 'MINI',
    'MITSUBISHI', 'NISSAN', 'PONTIAC',
    'PORSCHE', 'RAM', 'SAAB', 'SATURN',
    'SCION', 'SUBARU', 'TOYOTA',
    'VOLKSWAGEN', 'VOLVO'
)
AND model_year BETWEEN 2006 AND 2011
AND NOT (
    make = 'BMW'
    AND model = 'R1200 RT'
);


-- Query 33 - Investigate unusual GTO mileage (1,000 miles)
SELECT c.mileage,
       COUNT(DISTINCT c.odi_number) AS complaints
FROM passenger_vehicles v
JOIN complaints c
    ON v.vehicle_id = c.vehicle_id
WHERE v.make = 'PONTIAC'
AND v.model = 'GTO'
AND c.mileage BETWEEN 1 AND 500000
GROUP BY c.mileage
ORDER BY complaints DESC
FETCH FIRST 20 ROWS ONLY;


-- Query 34 - Verify corrected reliability dataset
SELECT COUNT(*) AS qualifying_models,
       COUNT(DISTINCT make) AS total_makes,
       SUM(total_complaints) AS total_complaints,
       SUM(mileage_reports) AS mileage_reports
FROM vehicle_reliability_metrics;


-- Query 35 - Updated vehicle reliability rankings
WITH reliability_scores AS (
    SELECT vehicle_reliability_metrics.*,
           PERCENT_RANK() OVER (
               ORDER BY median_mileage
           ) * 100 AS mileage_score,

           PERCENT_RANK() OVER (
               ORDER BY mechanical_pct DESC
           ) * 100 AS mechanical_score,

           PERCENT_RANK() OVER (
               ORDER BY serious_pct DESC
           ) * 100 AS safety_score

    FROM vehicle_reliability_metrics
),
final_scores AS (
    SELECT reliability_scores.*,
           ROUND(
               mileage_score * 0.40 +
               mechanical_score * 0.40 +
               safety_score * 0.20, 2
           ) AS reliability_score
    FROM reliability_scores
)
SELECT RANK() OVER (
           ORDER BY reliability_score DESC
       ) AS reliability_rank,
       make,
       model,
       total_complaints,
       mileage_reports,
       median_mileage,
       mechanical_pct,
       serious_pct,
       reliability_score
FROM final_scores
ORDER BY reliability_rank, make, model
FETCH FIRST 25 ROWS ONLY;


-- Query 36 - Create reliability metrics by model year
-- So far, I have grouped vehicles by make and model, combining all years from 
-- 2006 through 2011. However, someone purchasing a used vehicle would also want
-- to know which specific model year performed best.
CREATE OR REPLACE VIEW vehicle_year_reliability AS
WITH complaint_summary AS (
    SELECT v.make,
           v.model,
           v.model_year,
           c.odi_number,

           MEDIAN(
               CASE
                   WHEN c.mileage BETWEEN 1 AND 500000
                   THEN c.mileage
               END
           ) AS mileage,

           MAX(
               CASE
                   WHEN co.component_name LIKE '%ENGINE%'
                   OR co.component_name LIKE '%POWER TRAIN%'
                   OR co.component_name LIKE '%TRANSMISSION%'
                   THEN 1
                   ELSE 0
               END
           ) AS mechanical_flag,

           MAX(
               CASE
                   WHEN c.crash = 'Y'
                   OR c.fire = 'Y'
                   OR c.injuries > 0
                   OR c.deaths > 0
                   THEN 1
                   ELSE 0
               END
           ) AS serious_flag

    FROM passenger_vehicles v
    JOIN complaints c
        ON v.vehicle_id = c.vehicle_id
    JOIN components co
        ON c.component_id = co.component_id

    GROUP BY v.make,
             v.model,
             v.model_year,
             c.odi_number
)
SELECT make,
       model,
       model_year,
       COUNT(*) AS total_complaints,
       COUNT(mileage) AS mileage_reports,
       ROUND(AVG(mileage)) AS avg_mileage,
       ROUND(MEDIAN(mileage)) AS median_mileage,
       SUM(mechanical_flag) AS mechanical_complaints,
       ROUND(AVG(mechanical_flag) * 100, 2)
           AS mechanical_pct,
       SUM(serious_flag) AS serious_complaints,
       ROUND(AVG(serious_flag) * 100, 2)
           AS serious_pct
FROM complaint_summary
GROUP BY make, model, model_year
HAVING COUNT(mileage) >= 100;


-- Query 37 - Verify model year reliability dataset
SELECT COUNT(*) AS qualifying_vehicle_years,
       COUNT(DISTINCT make) AS total_makes,
       SUM(total_complaints) AS total_complaints,
       SUM(mileage_reports) AS mileage_reports
FROM vehicle_year_reliability;


-- Query 38 - Top 25 vehicle model years
-- Ranked using weighted reliability indicators
-- Which 15–20-year-old vehicles demonstrate the strongest reliability 
-- indicators based on historical NHTSA consumer complaint data?
WITH reliability_scores AS (
    SELECT vehicle_year_reliability.*,

           PERCENT_RANK() OVER (
               ORDER BY median_mileage
           ) * 100 AS mileage_score,

           PERCENT_RANK() OVER (
               ORDER BY mechanical_pct DESC
           ) * 100 AS mechanical_score,

           PERCENT_RANK() OVER (
               ORDER BY serious_pct DESC
           ) * 100 AS safety_score

    FROM vehicle_year_reliability
),
final_scores AS (
    SELECT reliability_scores.*,
           ROUND(
               mileage_score * 0.40 +
               mechanical_score * 0.40 +
               safety_score * 0.20, 2
           ) AS reliability_score
    FROM reliability_scores
)
SELECT RANK() OVER (
           ORDER BY reliability_score DESC
       ) AS reliability_rank,
       make,
       model,
       model_year,
       total_complaints,
       mileage_reports,
       median_mileage,
       mechanical_pct,
       serious_pct,
       reliability_score
FROM final_scores
ORDER BY reliability_rank, make, model, model_year
FETCH FIRST 25 ROWS ONLY;


-- Query 39 - Bottom 25 vehicle model years
-- Ranked using weighted reliability indicators
-- Vehicles to avoid
-- Interesting that the 2006 Toyota Avalon model year performed poorly under 
-- the scoring methodology despite Toyota's general reputation for reliability.
WITH reliability_scores AS (
    SELECT vehicle_year_reliability.*,

           PERCENT_RANK() OVER (
               ORDER BY median_mileage
           ) * 100 AS mileage_score,

           PERCENT_RANK() OVER (
               ORDER BY mechanical_pct DESC
           ) * 100 AS mechanical_score,

           PERCENT_RANK() OVER (
               ORDER BY serious_pct DESC
           ) * 100 AS safety_score

    FROM vehicle_year_reliability
),
final_scores AS (
    SELECT reliability_scores.*,
           ROUND(
               mileage_score * 0.40 +
               mechanical_score * 0.40 +
               safety_score * 0.20, 2
           ) AS reliability_score
    FROM reliability_scores
)
SELECT RANK() OVER (
           ORDER BY reliability_score ASC
       ) AS lowest_reliability_rank,
       make,
       model,
       model_year,
       total_complaints,
       mileage_reports,
       median_mileage,
       mechanical_pct,
       serious_pct,
       reliability_score
FROM final_scores
ORDER BY lowest_reliability_rank,
         make, model, model_year
FETCH FIRST 25 ROWS ONLY;