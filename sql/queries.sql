-- Egypt emigration analytics: analysis queries (SQLite)
-- Tables: stock_by_destination, wdi, brent, mobile_students, doctors_who

-- Q1. Headline stock: Egyptian-born population abroad, all destinations, 1990-2024
SELECT year, SUM(stock) AS egyptians_abroad
FROM stock_by_destination GROUP BY year ORDER BY year;

-- Q2. Growth rate per UN DESA round
SELECT year, SUM(stock) AS stock,
       ROUND(100.0 * (SUM(stock) - LAG(SUM(stock)) OVER (ORDER BY year)) / LAG(SUM(stock)) OVER (ORDER BY year), 1) AS pct_change
FROM stock_by_destination GROUP BY year ORDER BY year;

-- Q3. Top 12 destinations in 2024 with 1990 baseline and multiple
SELECT destination, MAX(CASE WHEN year=1990 THEN stock END) AS y1990,
       MAX(CASE WHEN year=2024 THEN stock END) AS y2024,
       ROUND(1.0*MAX(CASE WHEN year=2024 THEN stock END)/NULLIF(MAX(CASE WHEN year=1990 THEN stock END),0),1) AS multiple
FROM stock_by_destination GROUP BY destination
HAVING y2024 IS NOT NULL ORDER BY y2024 DESC LIMIT 12;

-- Q4. Gulf vs rest share of the diaspora
WITH t AS (SELECT year, SUM(stock) AS total FROM stock_by_destination GROUP BY year),
g AS (SELECT year, SUM(stock) AS gulf FROM stock_by_destination
      WHERE destination IN ('Saudi Arabia','United Arab Emirates','Kuwait','Qatar','Oman','Bahrain') GROUP BY year)
SELECT t.year, t.total, g.gulf, ROUND(100.0*g.gulf/t.total,1) AS gulf_share_pct
FROM t JOIN g USING (year) ORDER BY t.year;

-- Q5. Where the growth happened, 2010 -> 2024
SELECT destination, MAX(CASE WHEN year=2010 THEN stock END) AS y2010,
       MAX(CASE WHEN year=2024 THEN stock END) AS y2024,
       MAX(CASE WHEN year=2024 THEN stock END)-MAX(CASE WHEN year=2010 THEN stock END) AS added
FROM stock_by_destination GROUP BY destination
HAVING y2010 IS NOT NULL AND y2024 IS NOT NULL
ORDER BY added DESC LIMIT 10;

-- Q6. Push factors, Egypt: exchange rate, inflation, youth unemployment
SELECT year,
  MAX(CASE WHEN indicator_code='PA.NUS.FCRF' THEN value END) AS egp_per_usd,
  MAX(CASE WHEN indicator_code='FP.CPI.TOTL.ZG' THEN value END) AS cpi_inflation_pct,
  MAX(CASE WHEN indicator_code='SL.UEM.1524.ZS' THEN value END) AS youth_unemployment_pct,
  MAX(CASE WHEN indicator_code='NY.GDP.PCAP.CD' THEN value END) AS gdp_pc_usd
FROM wdi WHERE country_code='EGY' AND year BETWEEN 1990 AND 2024
GROUP BY year ORDER BY year;

-- Q7. Pull side: Brent annual average, and Gulf growth
SELECT b.year, b.usd_per_bbl AS brent,
  MAX(CASE WHEN w.country_code='SAU' AND w.indicator_code='NY.GDP.MKTP.KD.ZG' THEN w.value END) AS saudi_gdp_growth
FROM brent b LEFT JOIN wdi w ON w.year=b.year AND w.indicator_code='NY.GDP.MKTP.KD.ZG' AND w.country_code='SAU'
GROUP BY b.year ORDER BY b.year;

-- Q8. Five-year periods: stock change vs drivers (the core finding)
WITH s AS (SELECT year, SUM(stock) AS stock FROM stock_by_destination GROUP BY year),
r AS (SELECT year, stock, ROW_NUMBER() OVER (ORDER BY year) AS n FROM s),
p AS (SELECT a.year AS y0, b.year AS y1, a.stock AS s0, b.stock AS s1,
             (b.stock-a.stock)*1.0/(b.year-a.year) AS per_year
      FROM r a JOIN r b ON b.n = a.n + 1)
SELECT y0||'-'||y1 AS period, ROUND(per_year) AS added_per_year,
  (SELECT ROUND(AVG(usd_per_bbl),1) FROM brent WHERE year >= p.y0 AND year < p.y1) AS brent_avg,
  (SELECT ROUND(100.0*(MAX(CASE WHEN year=p.y1 THEN value END)/MAX(CASE WHEN year=p.y0 THEN value END)-1),0)
     FROM wdi WHERE country_code='EGY' AND indicator_code='PA.NUS.FCRF') AS egp_depreciation_pct,
  (SELECT ROUND(AVG(value),1) FROM wdi WHERE country_code='EGY' AND indicator_code='SL.UEM.1524.ZS' AND year >= p.y0 AND year < p.y1) AS youth_unemp_avg
FROM p ORDER BY y0;

-- Q9. Egyptian students abroad (UNESCO UIS, inbound mobile students from Egypt)
SELECT year, ROUND(SUM(students)) AS students_abroad FROM mobile_students
WHERE year BETWEEN 2010 AND 2023 GROUP BY year ORDER BY year;

-- Q10. Top study destinations, 2023
SELECT destination_iso3, ROUND(SUM(students)) AS students FROM mobile_students
WHERE year=2023 GROUP BY destination_iso3 ORDER BY students DESC LIMIT 12;

-- Q11. Doctors: WHO density and headcount (note the 2020 definition break)
SELECT year,
  MAX(CASE WHEN indicator='doctors_per_10k' THEN value END) AS per_10k,
  MAX(CASE WHEN indicator='doctors_number' THEN value END) AS headcount
FROM doctors_who GROUP BY year ORDER BY year;

-- Q12. Remittances as the financial mirror of the diaspora
SELECT year, ROUND(value/1e9,1) AS remittances_usd_bn FROM wdi
WHERE country_code='EGY' AND indicator_code='BX.TRF.PWKR.CD.DT' AND year BETWEEN 1990 AND 2024 ORDER BY year;
