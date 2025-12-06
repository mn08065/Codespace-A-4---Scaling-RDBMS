## Performance Before vs After Partitioning

| Query Pattern | Pre-Partition Duration | Buffer Usage | Partition Strategy | Post-Partition Duration | Buffer Usage | Time Improvement |
|--------------|----------------------|--------------|-------------------|----------------------|--------------|-----------------|
| Recent Events (24h) | | | Weekly partition for recent data | | | |
| Monthly Analysis | | | Monthly partition (March 2024) | | | |
| User Activity (30d) | | | 4-5 recent partitions | | | |
| Time Range (Jan) | | | Single monthly partition | | | |

Notes for each column:
- Pre/Post Duration: Execution time from EXPLAIN (ANALYZE, BUFFERS)
- Buffer Usage: Total blocks accessed (shared hit + read)
- Time Improvement: ((old_time - new_time) / old_time) * 100

## Example

Here's an example analysis for the Monthly Analysis query:

1. Pre-Partition Performance:
```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT date_trunc('day', event_time) as day,
       event_type,
       COUNT(*) as count
FROM events
WHERE event_time >= '2024-03-01' 
  AND event_time < '2024-04-01'
GROUP BY 1, 2
ORDER BY 1;
```
```
GroupAggregate  (cost=5811.03..5861.84 rows=2232 width=134) (actual time=147.614..152.006 rows=155 loops=1)
  Group Key: (date_trunc('day'::text, event_time)), event_type
  Buffers: shared hit=6 read=9176 dirtied=9022
  ->  Sort  (cost=5811.03..5816.76 rows=2291 width=126) (actual time=147.577..149.222 rows=43386 loops=1)
        Sort Key: (date_trunc('day'::text, event_time)), event_type
        Sort Method: quicksort  Memory: 3096kB
        Buffers: shared hit=6 read=9176 dirtied=9022
        ->  Bitmap Heap Scan on events  (cost=59.91..5683.17 rows=2291 width=126)
              Recheck Cond: ((event_time >= '2024-03-01') AND (event_time < '2024-04-01'))
              Heap Blocks: exact=9022
              Buffers: shared read=9176 dirtied=9022
Planning Time: 1.082 ms
Execution Time: 152.262 ms
```

2. Post-Partition Performance:
```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT date_trunc('day', event_time) as day,
       event_type,
       COUNT(*) as count
FROM events_partitioned
WHERE event_time >= '2024-03-01' 
  AND event_time < '2024-04-01'
GROUP BY 1, 2
ORDER BY 1;
```
```
Sort  (cost=2190.03..2200.88 rows=4339 width=24) (actual time=11.544..11.549 rows=155 loops=1)
  Sort Key: (date_trunc('day'::text, event_time))
  Sort Method: quicksort  Memory: 31kB
  Buffers: shared hit=789
  ->  HashAggregate  (cost=1873.65..1927.89 rows=4339 width=24) (actual time=11.484..11.522 rows=155 loops=1)
        Group Key: date_trunc('day'::text, event_time), event_type
        Batches: 1  Memory Usage: 225kB
        Buffers: shared hit=789
        ->  Seq Scan on events_202403 events_partitioned  (cost=0.00..1548.25 rows=43386 width=16)
              Filter: ((event_time >= '2024-03-01') AND (event_time < '2024-04-01'))
              Buffers: shared hit=789
Planning Time: 0.576 ms
Execution Time: 11.632 ms
```

Key Improvements:

- Execution time: 152.262ms → 11.632ms (92% faster)
- Buffer behavior: 
  * Before: 9176 reads, 9022 dirty blocks
  * After: 789 hits, no reads or dirty blocks
- Memory efficiency:
  * Sort memory reduced: 3096kB → 31kB (99% less)
  * Hash aggregate memory: only 225kB
  * Better cache locality with partition-local data
- Query planning:
  * Planning time: 1.082ms → 0.576ms (47% faster)
  * Automatic partition pruning eliminates other months
