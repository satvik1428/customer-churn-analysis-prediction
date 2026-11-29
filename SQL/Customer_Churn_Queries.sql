-- Customer Churn Analysis and Prediction
-- SQL dialect: SQLite 3
-- Source: Telco Customer Churn CSV (7,043 rows, 21 columns)
--
-- STEP 1: Import Dataset/Telco_Customer_Churn.csv into a temporary/raw table
-- named telco_raw using your SQL client's CSV import feature.
-- Keep the source columns exactly as they appear in the CSV.
--
-- STEP 2: Run this script. The script creates the three logical tables
-- (customers, services, billing) and the combined view v_churn_master.

DROP VIEW IF EXISTS v_churn_master;
DROP TABLE IF EXISTS customers;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS billing;

CREATE TABLE customers (
    customerID TEXT PRIMARY KEY,
    gender TEXT,
    SeniorCitizen TEXT,
    Partner TEXT,
    Dependents TEXT,
    tenure INTEGER
);

CREATE TABLE services (
    customerID TEXT PRIMARY KEY,
    PhoneService TEXT,
    MultipleLines TEXT,
    InternetService TEXT,
    OnlineSecurity TEXT,
    OnlineBackup TEXT,
    DeviceProtection TEXT,
    TechSupport TEXT,
    StreamingTV TEXT,
    StreamingMovies TEXT,
    FOREIGN KEY (customerID) REFERENCES customers(customerID)
);

CREATE TABLE billing (
    customerID TEXT PRIMARY KEY,
    Contract TEXT,
    PaperlessBilling TEXT,
    PaymentMethod TEXT,
    MonthlyCharges REAL,
    TotalCharges REAL,
    Churn TEXT,
    FOREIGN KEY (customerID) REFERENCES customers(customerID)
);

-- Populate the three tables from the imported raw table.
-- NULLIF + CAST handles the 11 blank TotalCharges values as zero.
INSERT INTO customers (customerID, gender, SeniorCitizen, Partner, Dependents, tenure)
SELECT
    customerID,
    gender,
    CASE CAST(SeniorCitizen AS TEXT) WHEN '1' THEN 'Yes' WHEN '0' THEN 'No'
         ELSE SeniorCitizen END,
    Partner,
    Dependents,
    CAST(tenure AS INTEGER)
FROM telco_raw;

INSERT INTO services (
    customerID, PhoneService, MultipleLines, InternetService,
    OnlineSecurity, OnlineBackup, DeviceProtection, TechSupport,
    StreamingTV, StreamingMovies
)
SELECT
    customerID, PhoneService, MultipleLines, InternetService,
    OnlineSecurity, OnlineBackup, DeviceProtection, TechSupport,
    StreamingTV, StreamingMovies
FROM telco_raw;

INSERT INTO billing (
    customerID, Contract, PaperlessBilling, PaymentMethod,
    MonthlyCharges, TotalCharges, Churn
)
SELECT
    customerID,
    Contract,
    PaperlessBilling,
    PaymentMethod,
    CAST(MonthlyCharges AS REAL),
    COALESCE(CAST(NULLIF(TRIM(TotalCharges), '') AS REAL), 0),
    Churn
FROM telco_raw;

-- Combined master view (Data Combining stage).
CREATE VIEW v_churn_master AS
SELECT
    c.customerID,
    c.gender,
    c.SeniorCitizen,
    c.Partner,
    c.Dependents,
    c.tenure,
    s.PhoneService,
    s.MultipleLines,
    s.InternetService,
    s.OnlineSecurity,
    s.OnlineBackup,
    s.DeviceProtection,
    s.TechSupport,
    s.StreamingTV,
    s.StreamingMovies,
    b.Contract,
    b.PaperlessBilling,
    b.PaymentMethod,
    b.MonthlyCharges,
    b.TotalCharges,
    b.Churn
FROM customers AS c
INNER JOIN services AS s ON c.customerID = s.customerID
INNER JOIN billing AS b ON c.customerID = b.customerID;

-- ------------------------------------------------------------
-- SQL examples from the project presentation
-- ------------------------------------------------------------

-- 1. SELECT: show the five highest monthly-charge churners.
SELECT customerID, Contract, MonthlyCharges, Churn
FROM v_churn_master
WHERE Churn = 'Yes' AND MonthlyCharges > 110
ORDER BY MonthlyCharges DESC
LIMIT 5;

-- 2. Aggregate churn by contract.
SELECT
    Contract,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
        AS churn_rate_pct,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charges,
    ROUND(AVG(tenure), 1) AS avg_tenure_months
FROM v_churn_master
GROUP BY Contract
ORDER BY churn_rate_pct DESC;

-- 3. HAVING: payment methods with churn rate above 20%.
SELECT
    PaymentMethod,
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
        AS churn_rate_pct
FROM v_churn_master
GROUP BY PaymentMethod
HAVING 1.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*) > 0.20
ORDER BY churn_rate_pct DESC;

-- 4. CASE: churn rate by tenure band.
SELECT
    CASE
        WHEN tenure <= 12 THEN '0-12'
        WHEN tenure <= 24 THEN '13-24'
        WHEN tenure <= 48 THEN '25-48'
        ELSE '49-72'
    END AS tenure_band,
    COUNT(*) AS total_customers,
    ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
        AS churn_rate_pct
FROM v_churn_master
GROUP BY tenure_band
ORDER BY
    CASE tenure_band
        WHEN '0-12' THEN 1
        WHEN '13-24' THEN 2
        WHEN '25-48' THEN 3
        ELSE 4
    END;

-- 5. JOIN: average monthly bill by internet service.
SELECT
    s.InternetService,
    COUNT(*) AS customers,
    ROUND(AVG(b.MonthlyCharges), 2) AS avg_monthly_charges
FROM services AS s
INNER JOIN billing AS b ON s.customerID = b.customerID
GROUP BY s.InternetService
ORDER BY avg_monthly_charges DESC;

-- 6. Subquery: churners whose monthly charges exceed the overall average.
SELECT COUNT(*) AS churners_above_average_bill
FROM v_churn_master
WHERE Churn = 'Yes'
  AND MonthlyCharges > (SELECT AVG(MonthlyCharges) FROM v_churn_master);

-- 7. Window function: rank contracts by number of churners.
SELECT
    Contract,
    COUNT(*) AS churned_customers,
    RANK() OVER (ORDER BY COUNT(*) DESC) AS churner_rank
FROM v_churn_master
WHERE Churn = 'Yes'
GROUP BY Contract;

-- 8. Data quality checks.
SELECT COUNT(*) AS row_count FROM telco_raw;

SELECT COUNT(*) - COUNT(DISTINCT customerID) AS duplicate_customer_ids
FROM telco_raw;

SELECT COUNT(*) AS blank_totalcharges
FROM telco_raw
WHERE TotalCharges IS NULL OR TRIM(TotalCharges) = '';

-- 9. Overall executive metrics.
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_customers,
    SUM(CASE WHEN Churn = 'No' THEN 1 ELSE 0 END) AS retained_customers,
    ROUND(100.0 * SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) / COUNT(*), 1)
        AS churn_rate_pct,
    ROUND(AVG(tenure), 1) AS avg_tenure_months,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_charges,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN MonthlyCharges ELSE 0 END), 2)
        AS monthly_revenue_at_risk
FROM v_churn_master;

-- 10. DDL example shown in the presentation: optional signup_date column.
-- Run only if you want to demonstrate ALTER TABLE.
-- ALTER TABLE customers ADD COLUMN signup_date TEXT;

-- 11. DML demonstration shown in the presentation.
-- These are examples only. Use a transaction and roll back the test insert
-- so that the project dataset remains unchanged.
-- BEGIN TRANSACTION;
-- INSERT INTO customers (customerID, gender, SeniorCitizen, Partner, Dependents, tenure)
-- VALUES ('TEST-CUSTOMER', 'Female', 'No', 'No', 'No', 0);
-- UPDATE billing SET PaymentMethod = 'Credit card'
-- WHERE customerID = '7590-VHVEG';
-- DELETE FROM customers WHERE customerID = 'TEST-CUSTOMER';
-- ROLLBACK;
