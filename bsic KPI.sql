-- BASIC KPI
USE db

-- OVERALL CHURN RATE
SELECT COUNT(*) * 100/(SELECT COUNT(*) FROM telecom) AS churn_percentage
FROM telecom 
WHERE Churn = 'Yes'

-- Total Customers & Churned Customers
SELECT COUNT(*) AS total_customers, 
SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers
FROM telecom

-- Retention Rate
SELECT COUNT(*) * 100/(SELECT COUNT(*) FROM telecom) AS retension_percentage
FROM telecom 
WHERE Churn = 'No'