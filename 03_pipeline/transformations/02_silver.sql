CREATE OR REFRESH STREAMING TABLE ride.silver.trips (
CONSTRAINT trip_id_present EXPECT (trip_id IS NOT NULL) ON VIOLATION FAIL
UPDATE,
CONSTRAINT fare_non_negative EXPECT (fare_pkr >= 0) ON VIOLATION DROP ROW,
CONSTRAINT city_present EXPECT (city IS NOT NULL) ON VIOLATION DROP ROW
)
COMMENT 'Cleaned, typed trips'
AS SELECT
trip_id,
rider_id,
driver_id,
city,
status,
CAST(distance_km AS DOUBLE) AS distance_km,
CAST(fare_pkr AS DOUBLE) AS fare_pkr,
payment_method,
to_timestamp(requested_at) AS requested_at,
ingested_at
FROM STREAM ride.bronze.trips;
