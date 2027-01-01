# Task 20 — Developer A vs. Developer B

## 1. Same result?
Rows returned by A: `419,597` Rows returned by B: `419,597` How I proved they are identical: Ran `A EXCEPT B` and `B EXCEPT A` in SSMS; both returned `0` rows.

## 2. Actual execution plans
![Developer A plan](screenshots/01-dev-a-actual-plan.png)
![Developer B plan](screenshots/02-dev-b-actual-plan.png)

## 3. Operators (every operator: what it does, why SQL Server chose it)
Both Developer A and Developer B produced the exact same execution plan:
- **Index Scan (NonClustered)** on `delivery.Enrollments` (`IX_Enrollments_Stude...`, 54%, `2,038,870` rows) — physical scan reading student IDs from a narrow ordered nonclustered index instead of the full table.
- **Stream Aggregate** (logical: Aggregate, 2%, `419,673` rows for A / `419,674` for B; est. `232,748`, `180%`) — removes duplicate `StudentId` values cheaply because the index is already sorted by `StudentId`.
- **Parallelism (Repartition Streams)** (1%) — distributes the distinct `StudentId` rows across threads by the join key.
- **Bitmap (Bitmap Create)** (0%) — creates a bitmap filter to eliminate non-matching rows early during the probe.
- **Index Scan (NonClustered)** on `[identity].StudentProfiles` (`UQ_StudentProfil...`, 7%, `419,597` rows) — reads `Id` and `StudentNumber` from a covering nonclustered index.
- **Parallelism (Repartition Streams)** (4%) — redistributes `StudentProfiles` rows across threads to match the join key.
- **Hash Match** (logical: Right Semi Join, 13%, `419,597` rows; est. `116,375`, `360%`) — keeps each student in `StudentProfiles` once if they exist in the deduplicated `Enrollments` input. Chosen because both inputs are large and not sorted relative to each other.
- **Sort** (17%, `419,597` rows; est. `116,375`, `360%`) ⚠️ — sorts by `StudentNumber, Id` for `ORDER BY`. Warning icon appears due to row-count underestimation (memory grant mismatch).
- **Parallelism (Gather Streams)** (3%) — merges parallel streams back into one ordered stream.
- **SELECT** (0%) — returns the final `419,597` rows.

## 4. Duplicate enrollments (where each plan removes them)
Both plans remove duplicate enrollments in the **Stream Aggregate** operator right after scanning `delivery.Enrollments` (`IX_Enrollments_Stude...`), collapsing `2,038,870` rows down to `419,673` (A) / `419,674` (B) distinct `StudentId` values before the join. The **Hash Match (Right Semi Join)** then returns each matching student only once.

## 5. Seek / Scan / Sort / Aggregate (which ones, on which table)
- **Index Seek:** None.
- **Index Scan (NonClustered):** `delivery.Enrollments` (`IX_Enrollments_Stude...`) and `[identity].StudentProfiles` (`UQ_StudentProfil...`).
- **Table Scan:** None.
- **Aggregate:** `Stream Aggregate` on `delivery.Enrollments`.
- **Sort:** `Sort` after `Hash Match (Right Semi Join)` for `ORDER BY s.StudentNumber, s.Id`.

## 6. STATISTICS IO and TIME
![Developer A statistics](screenshots/03-dev-a-statistics-io-time.png)
![Developer B statistics](screenshots/04-dev-b-statistics-io-time.png)

## 7. Five runs after warm-up
| Run | Order | A elapsed (ms) | B elapsed (ms) |
|-----|--------|----------------|----------------|
| 1 | A → B | 1318 | 1315 |
| 2 | B → A | 1564 | 1378 |
| 3 | A → B | 1536 | 1441 |
| 4 | B → A | 1561 | 1578 |
| 5 | A → B | 1537 | 1849 |
| Avg | | 1503 | 1512 |

## 8. Comparison
| Metric | Developer A | Developer B |
|---------------------------|-------------|-------------|
| Returned rows | 419,597 | 419,597 |
| Logical reads | 20,880 | 20,884 |
| Physical reads | 4 | 4 |
| Average CPU time (ms) | 3,591 | 3,188 |
| Average elapsed time (ms) | 1,503 | 1,512 |
| Main logical operators | Aggregate, Right Semi Join | Aggregate, Right Semi Join |
| Main physical operators | NonClustered Index Scan (×2), Stream Aggregate, Hash Match, Sort | NonClustered Index Scan (×2), Stream Aggregate, Hash Match, Sort |
| Estimated subtree cost | *(from SELECT hover)* | *(from SELECT hover)* |
| Final conclusion | Tie (identical plan) | Tie (identical plan) |

## 9. Conclusion
## Conclusion

Both queries returned exactly the same result set, verified using bidirectional EXCEPT operations.

SQL Server's optimizer generated the same physical execution plan for both queries, including Nonclustered Index Scans, Stream Aggregate, Hash Match (Right Semi Join), and Sort.

The performance measurements also showed very similar results:

- Developer A: 1,503 ms average elapsed time.
- Developer B: 1,512 ms average elapsed time.
- Logical reads were nearly identical.
- Both queries performed 4 physical reads.

Although Developer A had a slightly lower average elapsed time, the difference is too small to establish a meaningful performance advantage based on only five runs.

**Final Verdict:** Both queries are functionally equivalent and have effectively the same execution strategy and observed performance under the tested conditions.

Performance may change with different data distributions, indexes, statistics, or execution environments. Therefore, neither query can be considered universally faster than the other.