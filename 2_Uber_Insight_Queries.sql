-- Uber Supply Demand Gap | STEP 2: insight queries (MySQL 8.0)
-- Demand = all requests | Supply = 'Trip Completed' | Gap = Demand - Supply
USE uber_analysis;

-- A view with the extra columns every query needs
CREATE OR REPLACE VIEW uber_clean AS
SELECT request_id, pickup_point, driver_id, status, request_time, drop_time,
       DATE(request_time)    AS request_date,
       DAYNAME(request_time) AS weekday_name,
       HOUR(request_time)    AS request_hour,
       CASE WHEN HOUR(request_time) < 5  THEN '1 Early Morning'
            WHEN HOUR(request_time) < 10 THEN '2 Morning Rush'
            WHEN HOUR(request_time) < 17 THEN '3 Daytime'
            WHEN HOUR(request_time) < 22 THEN '4 Evening Rush'
            ELSE '5 Night' END AS time_slot,
       TIMESTAMPDIFF(SECOND, request_time, drop_time) / 60 AS trip_minutes
FROM uber_requests;

-- Q1. Data check: total rows, missing drivers, missing drop times
SELECT COUNT(*) AS total_requests,
       SUM(driver_id IS NULL) AS missing_driver,
       SUM(drop_time IS NULL) AS missing_drop_time
FROM uber_clean;

-- Q2. Are the missing values explained by the status?
SELECT status, COUNT(*) AS requests,
       SUM(driver_id IS NULL) AS missing_driver,
       SUM(drop_time IS NULL) AS missing_drop_time
FROM uber_clean GROUP BY status;

-- Q3. Share of each request status
SELECT status, COUNT(*) AS requests,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS percent_share
FROM uber_clean GROUP BY status ORDER BY requests DESC;

-- Q4. Demand, supply and gap by pickup point
SELECT pickup_point, COUNT(*) AS demand,
       SUM(status = 'Trip Completed') AS supply,
       SUM(status <> 'Trip Completed') AS gap,
       ROUND(100 * AVG(status <> 'Trip Completed'), 1) AS gap_percent
FROM uber_clean GROUP BY pickup_point;

-- Q5. Why do requests fail at each pickup point?
SELECT pickup_point, status, COUNT(*) AS failed_requests,
       ROUND(100 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY pickup_point), 1) AS percent_of_failures
FROM uber_clean WHERE status <> 'Trip Completed'
GROUP BY pickup_point, status ORDER BY pickup_point, failed_requests DESC;

-- Q6. Demand, supply and gap by time slot
SELECT time_slot, COUNT(*) AS demand,
       SUM(status = 'Trip Completed') AS supply,
       SUM(status <> 'Trip Completed') AS gap,
       ROUND(100 * AVG(status <> 'Trip Completed'), 1) AS gap_percent
FROM uber_clean GROUP BY time_slot ORDER BY time_slot;

-- Q7. Main result: gap by pickup point and time slot, with share of the total gap
SELECT pickup_point, time_slot, COUNT(*) AS demand,
       SUM(status = 'Cancelled') AS cancelled,
       SUM(status = 'No Cars Available') AS no_cars,
       SUM(status <> 'Trip Completed') AS gap,
       ROUND(100 * AVG(status <> 'Trip Completed'), 1) AS gap_percent,
       ROUND(100 * SUM(status <> 'Trip Completed') / SUM(SUM(status <> 'Trip Completed')) OVER (), 1) AS share_of_total_gap
FROM uber_clean GROUP BY pickup_point, time_slot ORDER BY gap DESC;

-- Q8. Five hours with the largest gap
SELECT request_hour, COUNT(*) AS demand,
       SUM(status = 'Trip Completed') AS supply,
       SUM(status <> 'Trip Completed') AS gap
FROM uber_clean GROUP BY request_hour ORDER BY gap DESC LIMIT 5;

-- Q9. Hours when City drivers cancel most
SELECT request_hour, COUNT(*) AS city_requests,
       SUM(status = 'Cancelled') AS cancelled,
       ROUND(100 * AVG(status = 'Cancelled'), 1) AS cancel_percent
FROM uber_clean WHERE pickup_point = 'City'
GROUP BY request_hour ORDER BY cancelled DESC LIMIT 5;

-- Q10. Is the problem the same every day?
SELECT request_date, weekday_name, COUNT(*) AS demand,
       SUM(status <> 'Trip Completed') AS gap,
       ROUND(100 * AVG(status <> 'Trip Completed'), 1) AS gap_percent
FROM uber_clean GROUP BY request_date, weekday_name ORDER BY request_date;

-- Q11. Trip duration by pickup point (completed trips only)
SELECT pickup_point, COUNT(*) AS trips, ROUND(AVG(trip_minutes), 1) AS avg_minutes,
       ROUND(MIN(trip_minutes), 1) AS min_minutes, ROUND(MAX(trip_minutes), 1) AS max_minutes
FROM uber_clean WHERE status = 'Trip Completed' GROUP BY pickup_point;

-- Q12. Is there an imbalance between the two directions in the rush hours?
SELECT time_slot,
       SUM(pickup_point = 'City') AS city_demand,
       SUM(pickup_point = 'Airport') AS airport_demand,
       ROUND(SUM(pickup_point = 'City') / SUM(pickup_point = 'Airport'), 1) AS city_to_airport_ratio
FROM uber_clean WHERE time_slot IN ('2 Morning Rush', '4 Evening Rush')
GROUP BY time_slot ORDER BY time_slot;

-- Q13. Five drivers with the most cancellations
WITH driver_stats AS (
    SELECT driver_id, SUM(status = 'Cancelled') AS cancelled, SUM(status = 'Trip Completed') AS completed
    FROM uber_clean WHERE driver_id IS NOT NULL GROUP BY driver_id
)
SELECT driver_id, cancelled, completed,
       RANK() OVER (ORDER BY cancelled DESC) AS cancel_rank
FROM driver_stats ORDER BY cancelled DESC, driver_id LIMIT 5;
