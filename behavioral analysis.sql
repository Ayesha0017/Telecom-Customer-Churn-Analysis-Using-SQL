-- Factors Most Strongly Linked to Churn (SQL-based correlation)
SELECT 
  Contract,
  InternetService,
  TechSupport,
  COUNT(*) AS customers,
  SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned,
  ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0), 2) AS pct_churn
FROM telecom
GROUP BY Contract, InternetService, TechSupport
HAVING COUNT(*) >= 20
ORDER BY pct_churn DESC;

--High-risk customer list
SELECT TOP (100) 
  customerID, tenure, Contract, MonthlyCharges, TechSupport, OnlineSecurity, Churn
FROM telecom
WHERE tenure <= 6
  AND Contract = 'Month-to-month'
  AND TechSupport = 'No'
  AND Churn = 'No'
ORDER BY MonthlyCharges DESC


-- At-risk loyal customers (long tenure, no add-ons)
SELECT
  customerID, tenure, MonthlyCharges, OnlineSecurity, TechSupport, DeviceProtection, Churn
FROM telecom
WHERE tenure > 12
  AND OnlineSecurity = 'No'
  AND TechSupport = 'No'
  AND Churn = 'No'
ORDER BY tenure DESC;

-- Revenue lost from churned customers (monthly)
SELECT (SELECT SUM(MonthlyCharges) FROM telecom) AS monthly_revenue,
(SELECT COUNT(*) FROM telecom) AS total_customers,
  SUM(CAST(MonthlyCharges AS FLOAT)) AS monthly_revenue_lost,
  SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
  ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / (SELECT COUNT(*) FROM telecom), 2) AS pct_churn
FROM telecom
WHERE Churn = 'Yes'


-- Basic LTV estimate
SELECT
  customerID,
  MonthlyCharges,
  tenure,
  ROUND(CAST(MonthlyCharges AS FLOAT) * CAST(tenure AS FLOAT), 2) AS simple_LTV
FROM telecom

-- Average tenure: churned vs retained
SELECT
  Churn,
  ROUND(AVG(CAST(tenure AS FLOAT)), 2) AS avg_tenure
FROM telecom
GROUP BY Churn

-- Feature comparison: online services vs churn
SELECT
  OnlineSecurity,
  OnlineBackup,
  DeviceProtection,
  ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0),2) AS pct_churn
FROM telecom
GROUP BY OnlineSecurity, OnlineBackup, DeviceProtection
ORDER BY pct_churn DESC;

-- Churn by Payment Method & PaperlessBilling
SELECT
  PaymentMethod,
  PaperlessBilling,
  ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0),2) AS pct_churn,
  COUNT(*) AS customers
FROM telecom
GROUP BY PaymentMethod, PaperlessBilling
ORDER BY pct_churn DESC;

-- Churn by Partner & Dependents
SELECT
  Partner, Dependents,
  ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / NULLIF(COUNT(*),0),2) AS pct_churn,
  COUNT(*) AS customers
FROM telecom
GROUP BY Partner, Dependents
ORDER BY pct_churn DESC;



