-- ============================================================
-- Banking Risk Analytics — SQL Queries
-- Dataset: Banking.csv (3,000+ client records, 25 columns)
-- ============================================================

CREATE TABLE banking (
    `Client ID` VARCHAR(20),
    `Name` VARCHAR(100),
    `Age` INT,
    `Location ID` INT,
    `Joined Bank` DATE,
    `Banking Contact` VARCHAR(100),
    `Nationality` VARCHAR(50),
    `Occupation` VARCHAR(100),
    `Fee Structure` VARCHAR(20),
    `Loyalty Classification` VARCHAR(20),
    `Estimated Income` DECIMAL(15,2),
    `Superannuation Savings` DECIMAL(15,2),
    `Amount of Credit Cards` INT,
    `Credit Card Balance` DECIMAL(15,2),
    `Bank Loans` DECIMAL(15,2),
    `Bank Deposits` DECIMAL(15,2),
    `Checking Accounts` DECIMAL(15,2),
    `Saving Accounts` DECIMAL(15,2),
    `Foreign Currency Account` DECIMAL(15,2),
    `Business Lending` DECIMAL(15,2),
    `Properties Owned` INT,
    `Risk Weighting` INT,
    `BRId` INT,
    `GenderId` INT,
    `IAId` INT
);

-- Load CSV (MySQL) — dates are DD-MM-YYYY, so use STR_TO_DATE on import
-- LOAD DATA INFILE 'Banking.csv'
-- INTO TABLE banking
-- FIELDS TERMINATED BY ',' ENCLOSED BY '"'
-- LINES TERMINATED BY '\n'
-- IGNORE 1 ROWS
-- (`Client ID`,`Name`,`Age`,`Location ID`,@jb,`Banking Contact`,`Nationality`,`Occupation`,
--  `Fee Structure`,`Loyalty Classification`,`Estimated Income`,`Superannuation Savings`,
--  `Amount of Credit Cards`,`Credit Card Balance`,`Bank Loans`,`Bank Deposits`,`Checking Accounts`,
--  `Saving Accounts`,`Foreign Currency Account`,`Business Lending`,`Properties Owned`,
--  `Risk Weighting`,`BRId`,`GenderId`,`IAId`)
-- SET `Joined Bank` = STR_TO_DATE(@jb, '%d-%m-%Y');


-- ============================================================
-- LOAN ANALYSIS
-- ============================================================

-- Total loan by nationality
SELECT `Nationality`,
       ROUND(SUM(`Bank Loans` + `Business Lending` + `Credit Card Balance`), 2) AS total_loan
FROM banking
GROUP BY `Nationality`
ORDER BY total_loan DESC;

-- Average bank loan by income band
SELECT
    CASE
        WHEN `Estimated Income` >= 300000 THEN 'High'
        WHEN `Estimated Income` >= 100000 THEN 'Mid'
        ELSE 'Low'
    END AS income_band,
    ROUND(AVG(`Bank Loans`), 2) AS avg_bank_loan,
    COUNT(*) AS num_clients
FROM banking
GROUP BY income_band
ORDER BY avg_bank_loan DESC;

-- Total loan by banking relationship (BRId)
SELECT `BRId`,
       ROUND(SUM(`Bank Loans` + `Business Lending` + `Credit Card Balance`), 2) AS total_loan,
       COUNT(*) AS num_clients
FROM banking
GROUP BY `BRId`
ORDER BY total_loan DESC;

-- Top 10 clients by total loan exposure
SELECT `Client ID`, `Name`, `Nationality`,
       ROUND(`Bank Loans` + `Business Lending` + `Credit Card Balance`, 2) AS total_loan
FROM banking
ORDER BY total_loan DESC
LIMIT 10;

-- Average loan by occupation (top 10 by client count)
SELECT `Occupation`,
       COUNT(*) AS num_clients,
       ROUND(AVG(`Bank Loans`), 2) AS avg_bank_loan
FROM banking
GROUP BY `Occupation`
ORDER BY num_clients DESC
LIMIT 10;


-- ============================================================
-- DEPOSIT ANALYSIS
-- ============================================================

-- Total deposits by nationality
SELECT `Nationality`,
       ROUND(SUM(`Bank Deposits` + `Saving Accounts` + `Checking Accounts` + `Foreign Currency Account`), 2) AS total_deposit
FROM banking
GROUP BY `Nationality`
ORDER BY total_deposit DESC;

-- Average savings by income band
SELECT
    CASE
        WHEN `Estimated Income` >= 300000 THEN 'High'
        WHEN `Estimated Income` >= 100000 THEN 'Mid'
        ELSE 'Low'
    END AS income_band,
    ROUND(AVG(`Saving Accounts`), 2) AS avg_savings
FROM banking
GROUP BY income_band;

-- Deposits split by gender
SELECT `GenderId`,
       ROUND(SUM(`Bank Deposits`), 2) AS total_bank_deposit,
       ROUND(SUM(`Checking Accounts`), 2) AS total_checking,
       ROUND(SUM(`Saving Accounts`), 2) AS total_savings
FROM banking
GROUP BY `GenderId`;


-- ============================================================
-- RISK & FEE ANALYSIS
-- ============================================================

-- Risk weighting by fee structure
SELECT `Fee Structure`,
       COUNT(*) AS num_clients,
       ROUND(AVG(`Risk Weighting`), 2) AS avg_risk_weighting
FROM banking
GROUP BY `Fee Structure`
ORDER BY avg_risk_weighting DESC;

-- High-risk clients
SELECT `Client ID`, `Name`, `Nationality`, `Risk Weighting`,
       `Estimated Income`, `Bank Loans`
FROM banking
WHERE `Risk Weighting` >= 3
ORDER BY `Risk Weighting` DESC, `Bank Loans` DESC;

-- Credit card balance by loyalty classification
SELECT `Loyalty Classification`,
       COUNT(*) AS num_clients,
       ROUND(AVG(`Credit Card Balance`), 2) AS avg_cc_balance,
       ROUND(AVG(`Amount of Credit Cards`), 2) AS avg_num_cards
FROM banking
GROUP BY `Loyalty Classification`
ORDER BY avg_cc_balance DESC;

-- Properties owned vs income
SELECT `Properties Owned`,
       COUNT(*) AS num_clients,
       ROUND(AVG(`Estimated Income`), 2) AS avg_income
FROM banking
GROUP BY `Properties Owned`
ORDER BY `Properties Owned`;


-- ============================================================
-- CLIENT ENGAGEMENT
-- ============================================================

-- Clients by year joined
SELECT YEAR(`Joined Bank`) AS join_year,
       COUNT(*) AS num_clients
FROM banking
GROUP BY join_year
ORDER BY join_year;

-- Advisor performance
SELECT `IAId`,
       COUNT(*) AS num_clients,
       ROUND(SUM(`Bank Deposits` + `Saving Accounts` + `Bank Loans`), 2) AS total_portfolio_value
FROM banking
GROUP BY `IAId`
ORDER BY total_portfolio_value DESC;

-- Overall KPI summary
SELECT
    COUNT(DISTINCT `Client ID`) AS total_clients,
    ROUND(SUM(`Bank Loans` + `Business Lending` + `Credit Card Balance`), 2) AS total_loan,
    ROUND(SUM(`Bank Deposits` + `Saving Accounts` + `Checking Accounts` + `Foreign Currency Account`), 2) AS total_deposit,
    ROUND(AVG(`Estimated Income`), 2) AS avg_estimated_income,
    ROUND(AVG(`Risk Weighting`), 2) AS avg_risk_weighting
FROM banking;