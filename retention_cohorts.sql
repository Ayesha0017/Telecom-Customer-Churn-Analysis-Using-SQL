USE db

--Tenure-based retention table (Retention curve by month)
WITH totals AS (
  SELECT COUNT(*) AS total_customers FROM telecom
),
distinct_t AS (
  SELECT DISTINCT tenure FROM telecom
)
SELECT t.tenure AS month_number,
(SELECT COUNT(*) FROM telecom WHERE tenure >= t.tenure) AS survicing_customers,
ROUND(100 * (SELECT COUNT(*) FROM telecom WHERE tenure >= t.tenure)/(totals.total_customers), 2) AS pct_surviving
FROM distinct_t t
CROSS JOIN totals AS totals
ORDER BY t.tenure


-- Retention % by tenure buckets (coarse cohorts)
SELECT
  CASE
    WHEN tenure BETWEEN 0 AND 6 THEN '0-6 months'
    WHEN tenure BETWEEN 7 AND 18 THEN '7-18 months'
    WHEN tenure BETWEEN 19 AND 30 THEN '19-30 months'
    ELSE '31+ months'
  END AS tenure_bucket,
  COUNT(*) AS total_customers,
  SUM(CASE WHEN Churn = 'No' THEN 1 ELSE 0 END) AS retained_customers,
  ROUND(100.0 * SUM(CASE WHEN Churn = 'No' THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0),2) AS pct_retained
FROM telecom
GROUP BY
  CASE
    WHEN tenure BETWEEN 0 AND 6 THEN '0-6 months'
    WHEN tenure BETWEEN 7 AND 18 THEN '7-18 months'
    WHEN tenure BETWEEN 19 AND 30 THEN '19-30 months'
    ELSE '31+ months'
  END
ORDER BY MIN(tenure);


-- Monthly cohort-like retention
WITH max_t AS (SELECT MAX(tenure) AS max_t FROM telecom),

ages AS (
  SELECT TOP (1000) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS month_number
  FROM sys.all_objects -- generates rows; adjust if max_t < 1000
)
SELECT
  a.month_number,
  (SELECT COUNT(*) FROM telecom WHERE tenure >= a.month_number) AS customers_alive_at_month,
  ROUND(100.0 * (SELECT COUNT(*) FROM telecom WHERE tenure >= a.month_number) / NULLIF((SELECT COUNT(*) FROM telecom),0),2) AS pct_alive
FROM ages a
CROSS JOIN max_t
WHERE a.month_number <= max_t.max_t
ORDER BY a.month_number;


-- Cohort bucket churn drivers
WITH bucket AS (
  SELECT *,
    CASE
      WHEN tenure BETWEEN 0 AND 6 THEN '0-6'
      WHEN tenure BETWEEN 7 AND 18 THEN '7-18'
      WHEN tenure BETWEEN 19 AND 30 THEN '19-30'
      ELSE '31+'
    END AS tenure_bucket
  FROM telecom
)
SELECT
  tenure_bucket,
  InternetService,
  ROUND(100.0 * SUM(CASE WHEN Churn='Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0),2) AS pct_churn,
  COUNT(*) AS customers
FROM bucket
GROUP BY tenure_bucket, InternetService
ORDER BY tenure_bucket, pct_churn DESC;
