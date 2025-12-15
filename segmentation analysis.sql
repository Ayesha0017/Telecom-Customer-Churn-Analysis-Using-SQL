USE db
-- SEGMENTATION ANALYSIS

--Contract Type Churn
SELECT contract,
COUNT(*) AS total_customers,
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100)/COUNT(*) AS percentage_of_customers
FROM telecom
GROUP BY contract

--Churn by Tenure Group
WITH cte1 AS (SELECT *, 
	CASE
		WHEN tenure <= 6 THEN '0-6 months'
		WHEN tenure <= 18 THEN '7-18 months'
		WHEN tenure <= 30 THEN '19-30 months'
		ELSE '31+ months'
	END AS tenure_group
FROM telecom)

SELECT tenure_group,
COUNT(*) AS total_customers,
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0)/NULLIF(COUNT(*), 0) AS percentage_of_customers_churned
FROM cte1
GROUP BY tenure_group
ORDER BY percentage_of_customers_churned DESC


-- Internet Service Type Churn
SELECT InternetService,
COUNT(*) AS total_customers,
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0)/COUNT(*) AS percentage_of_customers_churned
FROM telecom
GROUP BY InternetService
ORDER BY percentage_of_customers_churned DESC

--Churn by Add-on Services
SELECT StreamingMovies,
COUNT(*) AS total_customers,
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0)/COUNT(*) AS percentage_of_customers_churned
FROM telecom
GROUP BY StreamingMovies
ORDER BY percentage_of_customers_churned DESC

-- Churn by Payment Method
SELECT PaymentMethod,
COUNT(*) AS total_customers,
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0)/COUNT(*) AS percentage_of_customers_churned
FROM telecom
GROUP BY PaymentMethod
ORDER BY percentage_of_customers_churned DESC

-- Senior Citizens Churn More?
SELECT SeniorCitizen,
COUNT(*) AS total_customers,
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0)/COUNT(*) AS percentage_of_customers_churned
FROM telecom
GROUP BY SeniorCitizen
ORDER BY percentage_of_customers_churned DESC

-- Churn by Monthly Charges (High Bill Customers Churn More)
WITH cte_segment AS (SELECT *,
	CASE
		WHEN MonthlyCharges > 70 THEN 'High_value'
		WHEN MonthlyCharges > 40 THEN 'Medium_value'
		ELSE 'Low_value'
	END AS segment
FROM telecom
)

SELECT segment,
COUNT(*) AS total_customers,
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0)/NULLIF(COUNT(*), 0) AS percentage_of_customers_churned
FROM cte_segment
GROUP BY segment


-- Customers With No Add-ons Churn More
SELECT 
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
(SELECT COUNT(*) FROM telecom) AS total_customers, 
(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0)/NULLIF(COUNT(*), 0) AS percentage_of_customers_churned
FROM telecom
WHERE StreamingMovies = 'No'
AND StreamingTV = 'No'
AND TechSupport = 'No'
AND DeviceProtection = 'No'
AND OnlineBackup = 'No'
AND OnlineSecurity = 'No'



SELECT 
  CASE 
    WHEN StreamingMovies = 'No' 
     AND StreamingTV = 'No'
     AND TechSupport = 'No'
     AND DeviceProtection = 'No'
     AND OnlineBackup = 'No'
     AND OnlineSecurity = 'No'
    THEN 'without add ons'
    ELSE 'with add ons'
  END AS add_on_status,

  COUNT(*) AS customers,

  -- % of total customers that belong to this group
  COUNT(*) * 100.0 / (SELECT COUNT(*) FROM telecom) AS perc_of_customers_out_of_total,

  -- how many in the group churned
  SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned,

  -- churn rate within the group (what you saw as 52.23%)
  SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0
    / NULLIF(COUNT(*), 0) AS churn_rate_within_group

FROM telecom
GROUP BY 
  CASE 
    WHEN StreamingMovies = 'No' 
     AND StreamingTV = 'No'
     AND TechSupport = 'No'
     AND DeviceProtection = 'No'
     AND OnlineBackup = 'No'
     AND OnlineSecurity = 'No'
    THEN 'without add ons'
    ELSE 'with add ons'
  END;


-- Gender-wise Churn
SELECT Gender,
COUNT(*) AS total_customers,
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0)/COUNT(*) AS percentage_of_customers_churned
FROM telecom
GROUP BY Gender
ORDER BY percentage_of_customers_churned DESC