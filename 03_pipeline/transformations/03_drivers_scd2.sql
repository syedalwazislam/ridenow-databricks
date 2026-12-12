CREATE OR REFRESH STREAMING TABLE ride.silver.drivers_scd2;
CREATE FLOW drivers_cdc AS AUTO CDC INTO ride.silver.drivers_scd2
FROM STREAM ride.bronze.drivers
KEYS (driver_id)
SEQUENCE BY updated_at
STORED AS SCD TYPE 2;