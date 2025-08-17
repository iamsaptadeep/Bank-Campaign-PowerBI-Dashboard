-- CREATE TABLE customers (
--   customer_id SERIAL PRIMARY KEY,
--   age INT,
--   job VARCHAR(50),
--   marital VARCHAR(20),
--   education VARCHAR(50),
--   default_flag BOOLEAN,
--   housing BOOLEAN,
--   loan BOOLEAN
-- );

-- CREATE TABLE campaigns (
--   campaign_id SERIAL PRIMARY KEY,
--   customer_id INT REFERENCES customers(customer_id),
--   contact VARCHAR(10),
--   month VARCHAR(3),
--   day_of_week VARCHAR(3),
--   duration INT,
--   campaign INT,
--   pdays INT,
--   previous INT
-- );

-- CREATE TABLE economics (
--   econ_id SERIAL PRIMARY KEY,
--   campaign_id INT REFERENCES campaigns(campaign_id),
--   emp_var_rate REAL,
--   cons_price_idx REAL,
--   cons_conf_idx REAL,
--   euribor3m REAL,
--   nr_employed REAL
-- );

-- CREATE TABLE outcomes (
--   outcome_id SERIAL PRIMARY KEY,
--   campaign_id INT REFERENCES campaigns(campaign_id),
--   y BOOLEAN
-- );




-- -- Drop the table if it already exists to start fresh
-- DROP TABLE IF EXISTS staging_bank;

-- -- Create the table with column names matching the CSV header exactly
-- CREATE TABLE staging_bank (
--   staging_id      INT AUTO_INCREMENT PRIMARY KEY,
--   age             INT,
--   job             VARCHAR(50),
--   marital         VARCHAR(20),
--   education       VARCHAR(50),
--   `default`       VARCHAR(10),
--   housing         VARCHAR(10),
--   loan            VARCHAR(10),
--   contact         VARCHAR(20),
--   `month`         VARCHAR(10),
--   day_of_week     VARCHAR(10),
--   duration        INT,
--   campaign        INT,
--   pdays           INT,
--   previous        INT,
--   poutcome        VARCHAR(20), -- Renamed back to match the CSV header
--   `emp.var.rate`  DECIMAL(4, 1), -- Using DECIMAL for better precision
--   `cons.price.idx` DECIMAL(5, 3),
--   `cons.conf.idx` DECIMAL(4, 1),
--   euribor3m       DECIMAL(5, 3),
--   `nr.employed`   DECIMAL(6, 1),
--   y               VARCHAR(10)
-- );


-- --  Load the CSV into MySQL

-- USE bank_campaign;

-- -- 0) Truncate existing data
-- SET FOREIGN_KEY_CHECKS = 0;
-- TRUNCATE TABLE outcomes;
-- TRUNCATE TABLE economics;
-- TRUNCATE TABLE campaigns;
-- TRUNCATE TABLE customers;

-- -- 1) Insert into customers
-- INSERT INTO customers (
--   customer_id,
--   age,
--   job,
--   marital,
--   education,
--   default_flag,
--   housing,
--   loan
-- )
-- SELECT
--   staging_id               AS customer_id,
--   age,
--   job,
--   marital,
--   education,
--   IF(`default` = 'yes', TRUE, FALSE) AS default_flag,
--   IF(housing      = 'yes', TRUE, FALSE) AS housing,
--   IF(loan         = 'yes', TRUE, FALSE) AS loan
-- FROM staging_bank
-- ORDER BY staging_id;

-- -- 2) Insert into campaigns
-- INSERT INTO campaigns (
--   campaign_id,
--   customer_id,
--   contact,
--   month,
--   day_of_week,
--   duration,
--   campaign,
--   pdays,
--   previous
-- )
-- SELECT
--   staging_id               AS campaign_id,
--   staging_id               AS customer_id,
--   contact,
--   LEFT(month,3)            AS month,
--   LEFT(day_of_week,3)      AS day_of_week,
--   duration,
--   campaign,
--   pdays,
--   previous
-- FROM staging_bank
-- ORDER BY staging_id;

-- -- 3) Insert into economics

-- -- (Assuming FK checks are still off)
-- INSERT INTO economics (
--   campaign_id,
--   emp_var_rate,
--   cons_price_idx,
--   cons_conf_idx,
--   euribor3m,
--   nr_employed
-- )
-- SELECT
--   staging_id                            AS campaign_id,
--   `emp.var.rate`                        AS emp_var_rate,
--   `cons.price.idx`                      AS cons_price_idx,
--   `cons.conf.idx`                       AS cons_conf_idx,
--   euribor3m                             AS euribor3m,
--   `nr.employed`                         AS nr_employed
-- FROM staging_bank
-- ORDER BY staging_id;

-- -- 4) Insert into outcomes
-- INSERT INTO outcomes (
--   campaign_id,
--   y
-- )
-- SELECT
--   staging_id               AS campaign_id,
--   IF(y = 'yes', TRUE, FALSE) AS y
-- FROM staging_bank
-- ORDER BY staging_id;

-- -- 5) Re-enable FK checks
-- SET FOREIGN_KEY_CHECKS = 1;
