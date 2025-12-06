-- Part 2: PostgreSQL Partitioning Solution

-- 2.1 Create partitioned table for events

-- 2.2 Create partitions (12 queries)
-- Historical data (monthly partitions for 2024)
-- first as an example:
CREATE TABLE events_202401 PARTITION OF events_partitioned
    FOR VALUES FROM ('2024-01-01') TO ('2024-02-01');
-- then create the rest (from 2024-02-01 to 2025-01-01) (11 total):

-- Depending on current date, create two weekly partitions (2 queries)
-- You need to check what dates 2025 the data in your postgres got generated for
-- For example, if data was generated between 19th March 2025 to 2nd April 2025, 
-- you may create partitions for 23rd March (Sunday) to 29th March (Saturday)
-- and 30th March (Sunday) to 5th April (Saturday)

-- Create default partition for future data (1 query)


-- 2.3 Create Partition-Aware Indexes

-- Create the same indexes as the original table (3 index creation queries on partitioned table)
-- These will automatically be created on each partition

-- Benefits of partition-local indexes:
-- 1. Weekly partitions (recent data):
--    - Small, hot indexes
--    - High cache hit ratio for recent queries
--    - Reduced write amplification for inserts
--    - Better vacuum efficiency

-- 2. Monthly partitions (historical):
--    - Medium size
--    - Natural alignment with reporting
--    - Less frequent updates = less maintenance
--    - Efficient range scans within month

-- 3. Default partition (future data):
--    - Initially empty, grows slowly
--    - Automatic index creation for new data
--    - Periodic rotation into weekly partitions

-- 2.4 Migrate data
-- Move historical data (2024)
INSERT INTO events_partitioned 
SELECT * FROM events 
WHERE event_time >= '2024-01-01' 
  AND event_time < '2025-01-01';

-- Move recent data (last 2 weeks)
-- This query needs to be modified by you
INSERT INTO events_partitioned 
SELECT * FROM events 
WHERE event_time >= '2025-03-02';

-- Move future data (default partition)
-- This query needs to be modified by you
INSERT INTO events_partitioned 
SELECT * FROM events 
WHERE event_time >= '2025-03-02';

-- 2.5 Verify partitioning
-- Check partition count
SELECT count(*) FROM pg_partition;

-- Check partition distribution
SELECT 
    partition_name,
    partition_type,
    partition_description,
    partition_start,
    partition_end
FROM pg_partition;