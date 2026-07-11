create database earthquake_db;
CREATE DATABASE earthquake_analysis;
USE earthquake_analysis;
#Main structure table name

CREATE TABLE earthquakes (
    id VARCHAR(50) PRIMARY KEY,
    place VARCHAR(255),
    country VARCHAR(100),
    continent VARCHAR(100),
    time DATETIME,
    updated DATETIME,
    mag FLOAT,
    magType VARCHAR(20),
    depth_km FLOAT,
    latitude FLOAT,
    longitude FLOAT,
    net VARCHAR(20),
    type VARCHAR(50),
    status VARCHAR(50),
    tsunami INT,
    alert VARCHAR(20),
    nst INT,
    gap FLOAT,
    dmin FLOAT,
    rms FLOAT,
    horizontalError FLOAT,
    depthError FLOAT,
    magError FLOAT,
    magNst INT,
    sig INT,
    types TEXT,
    casualties INT,
    economic_loss_million FLOAT
);

#Top 10 strongest earthquakes


SELECT place, country, mag, depth_km, time
FROM earthquakes
ORDER BY mag DESC
LIMIT 10;

#Top 10 deepest earthquakes
SELECT place, country, depth_km, mag
FROM earthquakes
ORDER BY depth_km DESC
LIMIT 10;

#Shallow earthquakes < 50 km and mag > 7.5
SELECT place, country, mag, depth_km
FROM earthquakes
WHERE depth_km < 50
AND mag > 7.5;
#Shallow earthquakes < 50 km and mag > 7.5
SELECT place, country, mag, depth_km
FROM earthquakes
WHERE depth_km < 50
AND mag > 7.5;
#4. Average depth per continent
SELECT continent,
       ROUND(AVG(depth_km),2) AS avg_depth
FROM earthquakes
GROUP BY continent;
#5. Average magnitude per magnitude type
SELECT magType,
       ROUND(AVG(mag),2) AS avg_magnitude
FROM earthquakes
GROUP BY magType;

#Time Analysis
#Year with most earthquakes
SELECT YEAR(time) AS year,
       COUNT(*) AS total_earthquakes
FROM earthquakes
GROUP BY year
ORDER BY total_earthquakes DESC
LIMIT 1;
# Month with highest number of earthquakes
SELECT MONTHNAME(time) AS month_name,
       COUNT(*) AS total
FROM earthquakes
GROUP BY month_name
ORDER BY total DESC
LIMIT 1;
# Day of week with most earthquakes
SELECT DAYNAME(time) AS day_name,
       COUNT(*) AS total
FROM earthquakes
GROUP BY day_name
ORDER BY total DESC
LIMIT 1;
# Count of earthquakes per hour
SELECT HOUR(time) AS hour_of_day,
       COUNT(*) AS total
FROM earthquakes
GROUP BY hour_of_day
ORDER BY hour_of_day;
#Most active reporting network
SELECT net,
       COUNT(*) AS total_reports
FROM earthquakes
GROUP BY net
ORDER BY total_reports DESC
LIMIT 1;
#Casualties & Economic Loss
#Top 5 places with highest casualties
SELECT place, country, casualties
FROM earthquakes
ORDER BY casualties DESC
LIMIT 5;
#Total economic loss per continent
SELECT continent,
       SUM(economic_loss_million) AS total_loss
FROM earthquakes
GROUP BY continent;
#Average economic loss by alert level
SELECT alert,
       ROUND(AVG(economic_loss_million),2) AS avg_loss
FROM earthquakes
GROUP BY alert;
#Event Type & Quality Metrics
#Reviewed vs automatic earthquakes
SELECT status,
       COUNT(*) AS total
FROM earthquakes
GROUP BY status;
15. Count by earthquake type
SELECT type,
       COUNT(*) AS total
FROM earthquakes
GROUP BY type;
16. Number of earthquakes by data type
SELECT types,
       COUNT(*) AS total
FROM earthquakes
GROUP BY types;
17. Average RMS and gap per continent
SELECT continent,
       ROUND(AVG(rms),2) AS avg_rms,
       ROUND(AVG(gap),2) AS avg_gap
FROM earthquakes
GROUP BY continent;
18. High station coverage events
SELECT place, country, nst, mag
FROM earthquakes
WHERE nst > 100
ORDER BY nst DESC;
Tsunamis & Alerts
19. Tsunamis triggered per year
SELECT YEAR(time) AS year,
       COUNT(*) AS tsunami_events
FROM earthquakes
WHERE tsunami = 1
GROUP BY year;
20. Earthquakes by alert level
SELECT alert,
       COUNT(*) AS total
FROM earthquakes
GROUP BY alert;
#Seismic Pattern & Trend Analysis
#21 Top 5 countries with highest average magnitude in past 10 years
SELECT country,
       ROUND(AVG(mag),2) AS avg_mag
FROM earthquakes
WHERE YEAR(time) >= YEAR(CURDATE()) - 10
GROUP BY country
ORDER BY avg_mag DESC
LIMIT 5;
#LIMIT 5;
#22. Countries with shallow and deep earthquakes in same month
SELECT country,
       YEAR(time) AS yr,
       MONTH(time) AS mn
FROM earthquakes
GROUP BY country, yr, mn
HAVING SUM(depth_km < 70) > 0
AND SUM(depth_km > 300) > 0;
#23. Year-over-year growth rate
WITH yearly_counts AS (
    SELECT YEAR(time) AS yr,
           COUNT(*) AS total_eq
    FROM earthquakes
    GROUP BY yr
)

SELECT a.yr,
       a.total_eq,
       b.total_eq AS prev_year,
       ROUND(
          ((a.total_eq - b.total_eq) / b.total_eq) * 100,
          2
       ) AS growth_rate
FROM yearly_counts a
JOIN yearly_counts b
ON a.yr = b.yr + 1;
#24. Top 3 seismically active regions
SELECT place,
       COUNT(*) AS frequency,
       ROUND(AVG(mag),2) AS avg_mag,
       ROUND(COUNT(*) * AVG(mag),2) AS activity_score
FROM earthquakes
GROUP BY place
ORDER BY activity_score DESC
LIMIT 3;
#Depth & Location Analysis
#25. Average depth near equator
SELECT country,
       ROUND(AVG(depth_km),2) AS avg_depth
FROM earthquakes
WHERE latitude BETWEEN -5 AND 5
GROUP BY country;
#26. Highest shallow-to-deep ratio
SELECT country,
       SUM(depth_km < 70) AS shallow_eq,
       SUM(depth_km > 300) AS deep_eq,
       ROUND(
          SUM(depth_km < 70) /
          NULLIF(SUM(depth_km > 300),0),
          2
       ) AS ratio
FROM earthquakes
GROUP BY country
ORDER BY ratio DESC;
#27. Average magnitude difference with tsunami alerts
SELECT tsunami,
       ROUND(AVG(mag),2) AS avg_mag
FROM earthquakes
GROUP BY tsunami;
#28. Lowest data reliability
SELECT id,
       place,
       gap,
       rms,
       ROUND((gap + rms)/2,2) AS reliability_score
FROM earthquakes
ORDER BY reliability_score DESC
LIMIT 20;
#29. Consecutive earthquakes within 50 km and 1 hour
SELECT a.id AS quake1,
       b.id AS quake2,
       a.place,
       a.time,
       b.time
FROM earthquakes a
JOIN earthquakes b
ON a.id <> b.id
AND ABS(TIMESTAMPDIFF(HOUR,a.time,b.time)) <= 1
AND (
    6371 * ACOS(
        COS(RADIANS(a.latitude)) *
        COS(RADIANS(b.latitude)) *
        COS(RADIANS(b.longitude) - RADIANS(a.longitude)) +
        SIN(RADIANS(a.latitude)) *
        SIN(RADIANS(b.latitude))
    )
) <= 50;
#30. Regions with highest deep-focus earthquakes
SELECT country,
       COUNT(*) AS deep_focus_count
FROM earthquakes
WHERE depth_km > 300
GROUP BY country
ORDER BY deep_focus_count DESC;










