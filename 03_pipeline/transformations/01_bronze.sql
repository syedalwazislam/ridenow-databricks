CREATE OR REFRESH STREAMING TABLE ride.bronze.trips
COMMENT 'Raw trip events from landing volume'
AS SELECT
*,
_metadata.file_path AS source_file,
current_timestamp() AS ingested_at
FROM STREAM read_files(
'/Volumes/ride/landing/raw/trips/',
format => 'json'
);
CREATE OR REFRESH STREAMING TABLE ride.bronze.drivers
COMMENT 'Raw driver profile updates'
AS SELECT
*,
_metadata.file_path AS source_file,
current_timestamp() AS ingested_at
FROM STREAM read_files(
'/Volumes/ride/landing/raw/drivers/',
format => 'json'
);