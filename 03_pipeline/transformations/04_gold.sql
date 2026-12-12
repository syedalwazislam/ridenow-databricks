CREATE OR REFRESH MATERIALIZED VIEW ride.gold.city_daily_kpis AS
SELECT
city,
date(requested_at) AS trip_date,
count(*) AS total_trips,
sum(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS completed_trips,
round(sum(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) / count(*), 3)
AS cancellation_rate,
sum(CASE WHEN status = 'completed' THEN fare_pkr ELSE 0 END) AS
revenue_pkr,
round(avg(distance_km), 2) AS avg_distance_km
FROM ride.silver.trips
GROUP BY city, date(requested_at)
SORT BY completed_trips DESC;

CREATE OR REFRESH MATERIALIZED VIEW ride.gold.driver_performance AS
SELECT
t.driver_id,
d.name,
d.vehicle_type,
d.rating,
count(*) AS trips,
round(avg(d.rating),1) AS average_rating,
sum(CASE WHEN t.status = 'completed' THEN t.fare_pkr ELSE 0 END) AS
revenue_pkr
FROM ride.silver.trips t
JOIN ride.silver.drivers_scd2 d
ON t.driver_id = d.driver_id AND d.__END_AT IS NULL
GROUP BY t.driver_id, d.name, d.vehicle_type, d.rating;