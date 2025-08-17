USE bank_campaign;

-- Conversion by Job & Education over Time

SELECT
  c.job,
  c.education,
  CASE
    WHEN c.age < 25 THEN '<25'
    WHEN c.age < 35 THEN '25–34'
    WHEN c.age < 50 THEN '35–49'
    WHEN c.age < 65 THEN '50–64'
    ELSE '65+' END                          AS age_group,
  cp.month,
  MONTH(STR_TO_DATE(cp.month, '%b'))       AS month_num,
  DATE(CONCAT('2025-', LPAD(MONTH(STR_TO_DATE(cp.month, '%b')),2,'0'),'-01'))
                                           AS first_of_month,
  cp.day_of_week,
  FIELD(cp.day_of_week,'mon','tue','wed','thu','fri','sat','sun')
                                           AS dow_num,
  COUNT(*)                                  AS total_contacts,
  SUM(o.y)                                  AS conversions,
  ROUND(100 * SUM(o.y) / COUNT(*), 2)       AS conversion_rate_pct
FROM customers c
JOIN campaigns cp ON c.customer_id = cp.customer_id
JOIN outcomes  o  ON cp.campaign_id = o.campaign_id
GROUP BY c.job, c.education, age_group, cp.month, month_num, first_of_month,
         cp.day_of_week, dow_num
ORDER BY conversion_rate_pct DESC;

-- Conversion by Age Bracket & Date

SELECT
  CASE
    WHEN c.age < 25 THEN '<25'
    WHEN c.age < 35 THEN '25–34'
    WHEN c.age < 50 THEN '35–49'
    WHEN c.age < 65 THEN '50–64'
    ELSE '65+' END                          AS age_group,
  cp.month,
  MONTH(STR_TO_DATE(cp.month, '%b'))       AS month_num,
  DATE(CONCAT('2025-', LPAD(MONTH(STR_TO_DATE(cp.month, '%b')),2,'0'),'-01'))
                                           AS first_of_month,
  COUNT(*)                                  AS total_contacts,
  SUM(o.y)                                  AS conversions,
  ROUND(100 * SUM(o.y) / COUNT(*), 2)       AS conversion_rate_pct
FROM customers c
JOIN campaigns cp ON c.customer_id = cp.customer_id
JOIN outcomes  o  ON cp.campaign_id = o.campaign_id
GROUP BY age_group, cp.month, month_num, first_of_month
ORDER BY FIELD(age_group,'<25','25–34','35–49','50–64','65+'), month_num;

--  Response Rate by Contact Method

SELECT
  cp.contact                                AS channel,
  cp.month,
  MONTH(STR_TO_DATE(cp.month, '%b'))       AS month_num,
  DATE(CONCAT('2025-', LPAD(MONTH(STR_TO_DATE(cp.month, '%b')),2,'0'),'-01'))
                                           AS first_of_month,
  COUNT(*)                                  AS total_contacts,
  SUM(o.y)                                  AS conversions,
  ROUND(100 * SUM(o.y) / COUNT(*), 2)       AS conversion_rate_pct
FROM campaigns cp
JOIN outcomes  o  ON cp.campaign_id = o.campaign_id
GROUP BY channel, cp.month, month_num, first_of_month
ORDER BY conversion_rate_pct DESC;

--  Monthly Conversion Trend

SELECT
  cp.month,
  MONTH(STR_TO_DATE(cp.month, '%b'))       AS month_num,
  DATE(CONCAT('2025-', LPAD(MONTH(STR_TO_DATE(cp.month, '%b')),2,'0'),'-01'))
                                           AS first_of_month,
  COUNT(*)                                  AS total_contacts,
  SUM(o.y)                                  AS conversions,
  ROUND(100 * SUM(o.y) / COUNT(*), 2)       AS conversion_rate_pct
FROM campaigns cp
JOIN outcomes o ON cp.campaign_id = o.campaign_id
GROUP BY cp.month, month_num, first_of_month
ORDER BY month_num;

-- Day-of-Week Performance

SELECT
  cp.day_of_week,
  FIELD(cp.day_of_week,'mon','tue','wed','thu','fri','sat','sun')
                                           AS dow_num,
  COUNT(*)                                  AS total_contacts,
  SUM(o.y)                                  AS conversions,
  ROUND(100 * SUM(o.y) / COUNT(*), 2)       AS conversion_rate_pct
FROM campaigns cp
JOIN outcomes o ON cp.campaign_id = o.campaign_id
GROUP BY cp.day_of_week, dow_num
ORDER BY dow_num;

-- Economic Indicators Trend

SELECT
  cp.month,
  MONTH(STR_TO_DATE(cp.month, '%b'))        AS month_num,
  DATE(CONCAT('2025-', LPAD(MONTH(STR_TO_DATE(cp.month, '%b')),2,'0'),'-01'))
                                            AS first_of_month,
  ROUND(AVG(e.euribor3m), 3)                AS avg_euribor3m,
  ROUND(AVG(e.cons_conf_idx), 2)            AS avg_cons_conf_idx,
  ROUND(AVG(e.cons_price_idx), 2)           AS avg_cons_price_idx,
  ROUND(AVG(e.nr_employed), 0)              AS avg_nr_employed
FROM economics e
JOIN campaigns cp ON e.campaign_id = cp.campaign_id
GROUP BY cp.month, month_num, first_of_month
ORDER BY month_num;

-- Euribor³ᵖᵗʰ Quartile Conversion

WITH eur_ranked AS (
  SELECT
    o.y,
    e.euribor3m,
    NTILE(4) OVER (ORDER BY e.euribor3m)    AS eur_quartile
  FROM economics e
  JOIN campaigns cp ON e.campaign_id = cp.campaign_id
  JOIN outcomes  o  ON cp.campaign_id = o.campaign_id
)
SELECT
  CONCAT('Q', eur_quartile)                 AS euribor_quartile,
  COUNT(*)                                  AS total_contacts,
  SUM(y)                                    AS conversions,
  ROUND(100 * SUM(y) / COUNT(*), 2)         AS conversion_rate_pct
FROM eur_ranked
GROUP BY eur_quartile
ORDER BY eur_quartile;

--  Consumer-Confidence Quartile Conversion

WITH conf_ranked AS (
  SELECT
    o.y,
    e.cons_conf_idx,
    NTILE(4) OVER (ORDER BY e.cons_conf_idx) AS conf_quartile
  FROM economics e
  JOIN campaigns cp ON e.campaign_id = cp.campaign_id
  JOIN outcomes  o  ON cp.campaign_id = o.campaign_id
)
SELECT
  CONCAT('Q', conf_quartile)                AS confidence_quartile,
  COUNT(*)                                  AS total_contacts,
  SUM(y)                                    AS conversions,
  ROUND(100 * SUM(y) / COUNT(*), 2)         AS conversion_rate_pct
FROM conf_ranked
GROUP BY conf_quartile
ORDER BY conf_quartile;

-- Average Call Duration & Cost by Job/Education

SELECT
  c.job,
  c.education,
  ROUND(AVG(cp.duration), 2)                AS avg_duration_secs,
  ROUND(AVG(cp.duration) * 0.008333, 2)     AS avg_call_cost_usd
FROM customers c
JOIN campaigns cp ON c.customer_id = cp.customer_id
GROUP BY c.job, c.education
ORDER BY avg_call_cost_usd DESC;

--  LTV-Proxy Segment Performance

SELECT
  CASE
    WHEN c.housing AND c.loan AND NOT c.default_flag THEN 'High LTV'
    WHEN (c.housing OR c.loan) AND NOT c.default_flag THEN 'Medium LTV'
    WHEN c.default_flag THEN 'At-Risk'
    ELSE 'Low LTV'
  END                                        AS ltv_segment,
  COUNT(*)                                  AS total_contacts,
  SUM(o.y)                                  AS conversions,
  ROUND(100 * SUM(o.y) / COUNT(*), 2)       AS conversion_rate_pct
FROM customers c
JOIN campaigns cp ON c.customer_id = cp.customer_id
JOIN outcomes  o  ON cp.campaign_id = o.campaign_id
GROUP BY ltv_segment
ORDER BY FIELD(ltv_segment,'High LTV','Medium LTV','Low LTV','At-Risk');


