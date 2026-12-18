USE da_project;

DESCRIBE ibm_stocks;

-- CONVERTING DATE COLUMN TYPE
UPDATE ibm_stocks
SET date = STR_TO_DATE(date, '%Y-%m-%d');
ALTER TABLE ibm_stocks
MODIFY date DATE;

UPDATE msft_stocks
SET date = STR_TO_DATE(date, '%Y-%m-%d');
ALTER TABLE msft_stocks
MODIFY date DATE;

-- CONVERTING NUMERIC CALCULATED COLUMNS TYPE
UPDATE ibm_stocks
SET 
    daily_return = NULLIF(daily_return, ''),
    log_return = NULLIF(log_return, ''),
    cumulative_return = NULLIF(cumulative_return, ''),
    volatility_30d = NULLIF(volatility_30d, ''),
    volatility_90d = NULLIF(volatility_90d, '');
ALTER TABLE ibm_stocks
MODIFY daily_return DOUBLE,
MODIFY log_return DOUBLE,
MODIFY cumulative_return DOUBLE,
MODIFY volatility_30d DOUBLE,
MODIFY volatility_90d DOUBLE;

UPDATE msft_stocks
SET 
    daily_return = NULLIF(daily_return, ''),
    log_return = NULLIF(log_return, ''),
    cumulative_return = NULLIF(cumulative_return, ''),
    volatility_30d = NULLIF(volatility_30d, ''),
    volatility_90d = NULLIF(volatility_90d, '');
ALTER TABLE msft_stocks
MODIFY daily_return DOUBLE,
MODIFY log_return DOUBLE,
MODIFY cumulative_return DOUBLE,
MODIFY volatility_30d DOUBLE,
MODIFY volatility_90d DOUBLE;

-- Query 1 : Yearly Returns for IBM

SELECT 
    year,
    first_price,
    last_price,
    (last_price / first_price - 1) AS yearly_return
FROM (
    SELECT 
        year,
        MIN(date) AS first_day,
        MAX(date) AS last_day,
        (SELECT adj_close FROM ibm_stocks WHERE year = t.year ORDER BY date ASC LIMIT 1) AS first_price,
        (SELECT adj_close FROM ibm_stocks WHERE year = t.year ORDER BY date DESC LIMIT 1) AS last_price
    FROM ibm_stocks t
    GROUP BY year
) AS yearly_data
ORDER BY year;


-- Query 2 : Yearly Returns for Microsoft

SELECT 
    year,
    first_price,
    last_price,
    (last_price / first_price - 1) AS yearly_return
FROM (
    SELECT 
        year,
        MIN(date) AS first_day,
        MAX(date) AS last_day,
        (SELECT adj_close FROM msft_stocks WHERE year = t.year ORDER BY date ASC LIMIT 1) AS first_price,
        (SELECT adj_close FROM msft_stocks WHERE year = t.year ORDER BY date DESC LIMIT 1) AS last_price
    FROM msft_stocks t
    GROUP BY year
) AS yearly_data
ORDER BY year;

-- Query 3 : Best & Worst Year for IBM

# For best-performing year
WITH ibm_yearly AS (
    SELECT 
        year,
        MIN(date) AS first_day,
        MAX(date) AS last_day
    FROM ibm_stocks
    GROUP BY year
)
SELECT 
    y.year,
    (p_last.adj_close / p_first.adj_close - 1) AS yearly_return
FROM ibm_yearly y
JOIN ibm_stocks p_first ON p_first.date = y.first_day
JOIN ibm_stocks p_last ON p_last.date = y.last_day
ORDER BY yearly_return DESC
LIMIT 1;

# For worst-performing year
WITH ibm_yearly AS (
    SELECT 
        year,
        MIN(date) AS first_day,
        MAX(date) AS last_day
    FROM ibm_stocks
    GROUP BY year
)
SELECT 
    y.year,
    (p_last.adj_close / p_first.adj_close - 1) AS yearly_return
FROM ibm_yearly y
JOIN ibm_stocks p_first ON p_first.date = y.first_day
JOIN ibm_stocks p_last ON p_last.date = y.last_day
ORDER BY yearly_return ASC
LIMIT 1;

-- Query 4 : Volatility by Year

# IBM
SELECT 
    year,
    STDDEV(daily_return) AS yearly_volatility
FROM ibm_stocks
GROUP BY year
ORDER BY year;

# MICROSOFT
SELECT 
    year,
    STDDEV(daily_return) AS yearly_volatility
FROM msft_stocks
GROUP BY year
ORDER BY year;

-- COMBINED YEARLY COMPARISON TABLE

WITH ibm_stats AS (
    SELECT 
        year,
        ( (SELECT adj_close FROM ibm_stocks WHERE year = t.year ORDER BY date DESC LIMIT 1) /
          (SELECT adj_close FROM ibm_stocks WHERE year = t.year ORDER BY date ASC LIMIT 1) - 1
        ) AS ibm_return,
        STDDEV(daily_return) AS ibm_volatility
    FROM ibm_stocks t
    GROUP BY year
),
msft_stats AS (
    SELECT 
        year,
        ( (SELECT adj_close FROM msft_stocks WHERE year = t.year ORDER BY date DESC LIMIT 1) /
          (SELECT adj_close FROM msft_stocks WHERE year = t.year ORDER BY date ASC LIMIT 1) - 1
        ) AS msft_return,
        STDDEV(daily_return) AS msft_volatility
    FROM msft_stocks t
    GROUP BY year
)
SELECT 
    i.year,
    i.ibm_return,
    m.msft_return,
    i.ibm_volatility,
    m.msft_volatility
FROM ibm_stats i
JOIN msft_stats m ON i.year = m.year
ORDER BY i.year;














































