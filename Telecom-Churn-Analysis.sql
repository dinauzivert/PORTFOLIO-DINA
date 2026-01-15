CREATE DATABASE IF NOT EXISTS telco_analysis;


CREATE TABLE customer_churn (
    customerID VARCHAR(50) PRIMARY KEY,
    gender VARCHAR(10),
    SeniorCitizen INT,
    Partner VARCHAR(5),
    Dependents VARCHAR(5),
    tenure INT,
    PhoneService VARCHAR(5),
    MultipleLines VARCHAR(20),
    InternetService VARCHAR(20),
    OnlineSecurity VARCHAR(20),
    OnlineBackup VARCHAR(20),
    DeviceProtection VARCHAR(20),
    TechSupport VARCHAR(20),
    StreamingTV VARCHAR(20),
    StreamingMovies VARCHAR(20),
    Contract VARCHAR(20),
    PaperlessBilling VARCHAR(5),
    PaymentMethod VARCHAR(40),
    MonthlyCharges DECIMAL(10, 2),
    TotalCharges VARCHAR(20), 
    Churn VARCHAR(5)
);

SELECT * FROM customer_churn;

-- Заменяем текстовые пробелы на цифровой ноль в TotalCharges
UPDATE customer_churn 
SET TotalCharges = '0' 
WHERE TotalCharges = ' ' OR TotalCharges IS NULL;

-- Теперь меняем тип колонки с ТЕКСТА на ЧИСЛО
ALTER TABLE customer_churn 
MODIFY COLUMN TotalCharges DECIMAL(10, 2);


# 1 ОБЩИЙ ОБЗОР БАЗЫ И ДЕМОГРАФИЯ
-- 1.1 Основные KPI компании
SELECT 
    COUNT(*) AS total_clients,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_clients,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_bill,
    ROUND(SUM(TotalCharges), 2) AS total_revenue
FROM customer_churn;

-- 1.2: Влияние пола на отток (Проверка гипотезы - Гендерные различия не влияют на лояльность)
SELECT 
    gender, 
    COUNT(*) AS total,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM customer_churn
GROUP BY gender;



# 2 АНАЛИЗ ЛОЯЛЬНОСТИ ПО УСЛОВИЯМ
-- 2.1 Анализ влияния типа контракта на отток 
SELECT
	Contract,
    COUNT(customerID) as total_clients,
    SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) AS churned_count,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(customerID), 2) AS churn_rate_pct
FROM customer_churn
GROUP BY Contract
ORDER BY churn_rate_pct DESC;

-- Клиенты с краткосрочными обязательствами (Month-to-month) — это основная зона риска, приносящая наибольший отток.

-- 2.2 Анализ «времени жизни» клиента (Tenure)
SELECT 
    Churn, 
    COUNT(*) AS total_clients,
    ROUND(AVG(tenure), 1) AS avg_tenure_months,
    MIN(tenure) AS min_tenure,
    MAX(tenure) AS max_tenure
FROM customer_churn
GROUP BY Churn;

-- Средний жизненный цикл ушедшего клиента составляет 18 месяцев, в то время как лояльные клиенты остаются с нами в среднем 37 месяцев (в 2 раза дольше).

-- 2.3 Анализ «критического периода» и выживаемости клиентов
SELECT 
    CASE 
        WHEN tenure <= 12 THEN '0-1 year (New)'
        WHEN tenure <= 24 THEN '1-2 years (Experienced)'
        WHEN tenure <= 48 THEN '2-4 years (Loyal)'
        ELSE '4+ years (VIP)'
    END AS tenure_group,
    COUNT(*) AS total_clients,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct
FROM customer_churn
GROUP BY tenure_group
ORDER BY churn_rate_pct DESC;



#3 Анализ зависимости оттока от технологий передачи данных
-- 3.1 Сравнение технологических сегментов
SELECT 
	InternetService AS Service_Type,
	COUNT(*) AS total_clients,
	ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
    ROUND(SUM(TotalCharges), 2) AS total_revenue
FROM customer_churn
GROUP BY InternetService
ORDER BY churn_rate_pct DESC;

-- 3.2 Влияние количества линий (MultipleLines) на удержание
SELECT 
    MultipleLines, 
    COUNT(*) AS total_clients,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_bill
FROM customer_churn
WHERE PhoneService = 'Yes'
GROUP BY MultipleLines
ORDER BY churn_rate_pct DESC;


SELECT * FROM customer_churn;
# 4 ЭКОСИСТЕМА СЕРВИСОВ (VAS ANALYSIS)
-- 4.1 Сравнительный анализ дополнительных услуг
SELECT 'OnlineSecurity' AS service_name, OnlineSecurity AS status, COUNT(*) AS total, 
       ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
       ROUND(AVG(MonthlyCharges), 2) AS avg_bill
FROM customer_churn GROUP BY OnlineSecurity
UNION ALL
SELECT 'OnlineBackup' AS service_name, OnlineBackup AS status, COUNT(*) AS total, 
       ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
       ROUND(AVG(MonthlyCharges), 2) AS avg_bill
FROM customer_churn GROUP BY OnlineBackup
UNION ALL
SELECT 'DeviceProtection' AS service_name, DeviceProtection AS status, COUNT(*) AS total, 
       ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
       ROUND(AVG(MonthlyCharges), 2) AS avg_bill
FROM customer_churn GROUP BY DeviceProtection
UNION ALL
SELECT 'TechSupport' AS service_name, TechSupport AS status, COUNT(*) AS total, 
       ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
       ROUND(AVG(MonthlyCharges), 2) AS avg_bill
FROM customer_churn GROUP BY TechSupport;



SELECT 'StreamingTV' AS service_name, StreamingTV AS status, COUNT(*) AS total, 
       ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
       ROUND(AVG(MonthlyCharges), 2) AS avg_bill
FROM customer_churn GROUP BY StreamingTV
UNION ALL
SELECT 'StreamingMovies' AS service_name, StreamingMovies AS status, COUNT(*) AS total, 
       ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
       ROUND(AVG(MonthlyCharges), 2) AS avg_bill
FROM customer_churn GROUP BY StreamingMovies;


# 5 ФИНАНСОВЫЕ РИСКИ И СПОСОБЫ ОПЛАТЫ
-- 5.1 Анализ зависимости оттока от метода оплаты
SELECT 
    PaymentMethod, 
    COUNT(*) AS total_clients,
    ROUND(SUM(CASE WHEN Churn = 'Yes' THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS churn_rate_pct,
    ROUND(AVG(MonthlyCharges), 2) AS avg_monthly_bill
FROM customer_churn
GROUP BY PaymentMethod
ORDER BY churn_rate_pct DESC;

-- 5.2 Расчет упущенной ежемесячной выручки (Monthly Revenue Loss)
SELECT 
    Contract,
    SUM(MonthlyCharges) AS revenue_at_risk,
    COUNT(*) AS churned_customers_count
FROM customer_churn
WHERE Churn = 'Yes'
GROUP BY Contract
ORDER BY revenue_at_risk DESC;