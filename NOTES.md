# NOTES

The scripts are in `sql/` and should be run in order (Task01 to Task13) on LmsTrainingLab.
`identity` is a reserved word in T-SQL, so the schema is written as `[identity]` everywhere.
No JOIN is used in any answer, and Task 5 uses one table per query with no subqueries.
The numbers below are from my machine, they will be a bit different on another server.

## Task 1

The list is a temp table (`#LateInvoices`) made with `SELECT ... INTO`. It lives only in my session and is dropped when the session ends, and it is a copy, so changing it (adding Priority) does not touch `finance.Invoices`.
- "Who owes" is the StudentId (no JOIN allowed to get the name).
- Days late = `DATEDIFF(DAY, DueAtUtc, SYSUTCDATETIME())`.
- Urgent: more than 2 months late or more than 10,000 left. Medium: more than 1 month late. Otherwise Low.
- Sort: a CASE turns Urgent/Medium/Low into 1/2/3, then RemainingAmount DESC.

401,643 invoices are late and not fully paid.

## Task 2

Plain INSERTs. The department id is read into a variable by its code, so the course is linked to the right department without typing an id. The term status is 1 (planned). The announcement has `SectionId = NULL` so it goes to all students, status 2 (published) with a PublishedAtUtc as the check constraint requires. The role is not a system role (`IsSystem = 0`).

## Task 3

- 3.1: a SEQUENCE `finance.InvoiceNumberSeq` and a DEFAULT on `InvoiceNumber` that builds `LAB-INV-<year>-<6 digits>` from `NEXT VALUE FOR`. A sequence is a separate object, not tied to a table like IDENTITY, so any application or table can take numbers from it and they always increase.
- 3.2: the INSERT doesn't pass an InvoiceNumber, the default fills it: `LAB-INV-2026-000001`.
- 3.3: the number taken inside the transaction is **not given back** after ROLLBACK. Sequences are not transactional. Before: current value 1, inside the transaction we got 2, after rollback current value is still 2, and the next number is 3. So number 2 is a gap. This is normal: sequences and identity both guarantee increasing values, not values without gaps.

## Task 4

"Most recent term" = the last term that already started (`StartDate <= today`), which is Fall 2026. One `INSERT ... SELECT` copies all its 1,274 sections into Summer 2027 with status 1. Then a SELECT shows the new sections.

## Task 5

- 5.1: aliases with spaces (`[Course Code]`), ORDER BY CreditHours DESC, Title.
- 5.2: `ORDER BY NEWID()` gives a new random order every run.
- 5.3: the obvious `Email <> LTRIM(RTRIM(Email))` misses trailing spaces, because SQL Server ignores trailing spaces when comparing strings (and LEN ignores them too). It also misses tabs, new lines and non-breaking spaces. So I compare `DATALENGTH` (counts real bytes) of the email with the email trimmed of space, tab, CR, LF and CHAR(160).
- 5.4: the database collation is `SQL_Latin1_General_CP1_CI_AS` (case-insensitive), so `Email <> LOWER(Email)` is never true. A case-sensitive collation is needed for the comparison.
- 5.5: no `@`, starts with `@`, or no `.` after the `@`.
- 5.6: the part after `@`, lowercased and trimmed, with DISTINCT.
- 5.7: NULL is the smallest value, so with ASC it would come first. A CASE puts NULLs at the end, then LastLoginAtUtc DESC.
- 5.8: a half-open range `>= '2026-10-01' AND < '2026-11-01'`. `BETWEEN '2026-10-01' AND '2026-10-31'` would stop at 31 October 00:00 and miss the rest of that day.
- 5.9: `AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time'` converts to Cairo time and handles summer time, then hour < 5.
- 5.10: `DATEDIFF(DAY, '19000105', SessionDate) % 7 = 0`. 5 Jan 1900 was a Friday. This doesn't depend on the language or DATEFIRST setting like DATENAME/DATEPART(WEEKDAY) do.
- 5.11: Egyptian mobiles are 010 (Vodafone), 011 (Etisalat), 012 (Orange), 015 (WE) + 8 digits, in the formats `+20...`, `0020...` and `0...`. LIKE with `[0125]` and digit patterns.
- 5.12: first 3 digits + stars + last 2. For numbers that start with `+` the `+` is kept so the 3 digits are still visible.
- 5.13: `REVERSE` + `CHARINDEX` find the last dash, `RIGHT` takes what's after it, `TRY_CAST` makes it a number (NULL instead of an error if it isn't).
- 5.14: minutes / 60 for hours, minutes % 60 for minutes, NULL shows `Not set`.
- 5.15: `LIKE '%[0-9][%]%'`. The `%` has to be in brackets to be a real percent sign and not a wildcard.
- 5.16: `TOP (5) WITH TIES` returns 119,421 rows here because many invoices share the 5th highest amount.
- 5.17: `TOP (10) PERCENT` with ORDER BY Amount DESC.
- 5.18: `Location <> 'Hall A'` alone drops the NULL locations (NULL compared to anything is unknown), so `OR Location IS NULL` is needed.
- 5.19: `NULLIF(TotalAmount, 0)` makes the division NULL instead of a divide-by-zero error.
- 5.20: OFFSET 40 ROWS FETCH NEXT 20 (pages 1 and 2 are 40 rows). Id is a tie breaker so the order is stable.
- 5.21: keyset paging: `WHERE Id > @LastShownId ORDER BY Id` with TOP 50. It seeks straight to the id in the clustered index, so page 10,000 costs the same as page 1. OFFSET would have to read and throw away all the rows before the page.
- 5.22: **not correct**. A table has no order, so `TOP (10)` without ORDER BY returns any 10 rows SQL Server finds first (usually by the clustered index or whatever the plan reads). It is not "the latest". The fixed query orders by `PaidAtUtc DESC, Id DESC`.
- 5.23: trimmed and uppercased titles longer than 40, grouped so each title appears once, length and type from EstimatedMinutes. There are no published titles longer than 40 in my copy of the data, so it returns no rows here.
- 5.24: GROUP BY due month (`CONVERT(CHAR(7), DueAtUtc, 126)` gives `2026-09`), currency and payment state, TOP 12 newest month first.

## Task 6 - Reading the plan

### What I expected before running it

- Clustered Index Scan on Invoices, because no index has InvoiceNumber and the filter compares two columns (PaidAmount < TotalAmount), so it can't seek.
- Compute Scalar for `Remaining` and `Urgency`.
- Hash Match join with StudentProfiles.
- Sort (Top N Sort) on Remaining and a Top.
- Maybe Parallelism because the table is big.

### Numbers (STATISTICS IO / TIME)

| Table | Scan count | Logical reads | Notes |
|---|---|---|---|
| Invoices | 9 | 11,007 | whole table read by 8 threads + the main thread |
| StudentProfiles | 0 | 333 | only seeks, no scans |
| Worktable | 0 | 0 (read-ahead 238) | the sort spilled to tempdb |

CPU time about 280 ms, elapsed about 2.3 s.
- Scan count = how many times the table was started being read (1 per thread).
- Logical reads = pages read from memory (8 KB each), 11,007 pages is about 86 MB.
- Physical reads = pages that had to come from disk (0, all in memory).
- Read-ahead reads = pages read in advance before they were needed.
- LOB reads = pages of big types like NVARCHAR(MAX) (none used here).
- CPU time is time on the processors, elapsed time is the wall clock. Elapsed is bigger because of waiting (tempdb writes and threads waiting for each other).

### Actual plan (right to left)

1. **Clustered Index Scan** (PK_Invoices): reads all 700,001 rows (Number of Rows Read) and returns 401,643 that match the Predicate `DueAtUtc < SYSUTCDATETIME() AND PaidAmount < TotalAmount`. Chosen because there is no index that can find these rows. Estimated rows 205,304, actual 401,643.
2. **Compute Scalar**: calculates `TotalAmount - PaidAmount` (Expr1002).
3. **Sort**: sorts by Expr1002 DESC. It had a **warning: spilled to tempdb, spill level 1, 8 threads**, 2,649 pages written and read back. The memory grant was based on 205,304 rows, but 401,643 came, so the memory wasn't enough.
4. **Nested Loops (Inner Join)**: for every sorted invoice it looks up the student. It was chosen because of the TOP 15: the optimizer knows it needs only a few rows (row goal, EstimateRowsWithoutRowGoal = 205,304, with the goal = 15), so 15 seeks are cheaper than building a hash table for 419,597 students.
5. **Clustered Index Seek** (PK_StudentProfiles): finds one student by Id (Seek Predicate `sp.Id = i.StudentId`). Executed 101 times in total across the threads.
6. **Parallelism (Gather Streams)**: collects the rows from the 8 threads into one stream, keeping the order by Remaining (Order By property).
7. **Top**: stops after 15 rows.
8. **Compute Scalar**: calculates the Urgency CASE only for the 15 final rows.
9. **SELECT**: the root. Properties: Degree of Parallelism 8, Memory Grant 36,096 KB (granted and all used), Cached plan size 56 KB, Compile time 157 ms, Optimization level FULL, Cardinality Estimation model 150, Query hash / plan hash (ids of the query and plan in the cache), Missing index suggestion (impact 62.9 %), Wait stats (LATCH_EX, PAGEIOLATCH_SH, CXSYNC_PORT, CXPACKET = parallel threads waiting), Statistics used (on PK_Invoices, StudentProfiles and the auto stats on DueAtUtc / PaidAmount).

### Properties that appear on the operators

- Physical Operation / Logical Operation: how it is done and what it means (Nested Loops / Inner Join).
- Actual Execution Mode: Row (one row at a time, not batch mode).
- Estimated Number of Rows / Actual Number of Rows: guess vs what really happened. A big gap means a bad estimate.
- Estimated Number of Rows to be Read / Number of Rows Read: how many rows the operator looked at before filtering.
- Estimated Rows Without Row Goal: the estimate without the TOP 15.
- Actual Number of Executions / Estimated Number of Executions: how many times the operator ran (the seek ran once per invoice).
- Estimated I/O Cost, Estimated CPU Cost, Estimated Operator Cost, Estimated Subtree Cost: the optimizer's cost units. The Invoices scan is 7.8 of the 10.06 total, so it is the most expensive part.
- Estimated Row Size: average bytes per row (62 B for the scan).
- Actual Logical Reads / Physical Reads / Read-aheads per thread.
- Actual Elapsed Time / CPU Time per operator.
- Ordered: False for the scan (it doesn't need the key order), True for the seek.
- Parallel: True for the operators inside the parallel zone.
- Object: which index is used. Output List: which columns go to the next operator. Predicate: filter applied while reading. Seek Predicates: what is used to jump in the index.
- Memory Fractions / Used memory grant on the Sort.
- Rebinds / Rewinds on the inner side of the loop (how many times it was restarted).
- Node ID: the number of the operator in the plan.
- Warnings: the spill on the Sort.

### Where my guess was wrong

- I expected a Hash Match join, but it used Nested Loops because of the TOP 15 row goal.
- I expected the join first and the sort after. SQL Server sorted the invoices **before** the join, so it only looks up the students of the rows it needs.
- I expected a Top N Sort. It used a normal Sort under the loop join, and that sort spilled to tempdb because the estimate (205k) was half of the real rows (401k).

## Task 7 - Make it faster

All the slow versions wrap the column in something (a function, math or a type conversion), so SQL Server can't use the index order. It has to compute the expression for every row: an index **scan**. Leaving the column alone gives an index **seek**.

| # | Before | Reads | After | Reads |
|---|---|---|---|---|
| 7.1 | Index Scan IX_Users_CreatedAtUtc, predicate `datepart(year, ...)` | 4,623 | Index Seek on a range `>= '2026-03-01' AND < '2026-04-01'` | 77 |
| 7.2 | Index Scan IX_Payments_PaidAtUtc, `datediff(...)` with CONVERT_IMPLICIT to datetimeoffset | 1,871 | Index Seek `PaidAtUtc >= DATEADD(DAY, -30, today)` | 68 |
| 7.3 | Index Scan IX_Users_LastName, `substring(LastName,1,3)` | 5,684 | Index Seek with `LIKE N'Abd%'` | 204 |
| 7.4 | parallel Index Scan of the whole table + key lookup, `Id + 1 = 50001` | 130,937 | Clustered Index Seek `Id = 50000` | 4 |
| 7.5 | Index Scan IX_Invoices_Number, `CONVERT_IMPLICIT(nvarchar(30), InvoiceNumber)` + warning | 3,426 | Index Seek with a varchar literal | 6 |
| 7.6 | Index Scan, `upper(Email) = upper(@Email)` | 4,629 | Index Seek on IX_Users_Email | 3 |
| 7.7 | Index Scan, estimate 140,509 rows | 5,684 | Index Seek with `OPTION (RECOMPILE)` | 189 |
| 7.8 | Index Scan, `dateadd(hour, 2, PaidAtUtc)` | 1,871 | Index Seek, the 2 hours moved to the constants | 71 |

- 7.1: `YEAR()` and `MONTH()` run on every row. March 2026 as a range returns the same 6,928 rows.
- 7.2: the math is moved to the constant side. `DATEDIFF(DAY, x, now) <= 30` means x's date is on or after today minus 30 days, so `PaidAtUtc >= DATEADD(DAY, -30, CAST(SYSUTCDATETIME() AS DATE))` gives the same 13,916 rows.
- 7.3: LIKE with a fixed prefix turns into a seek range (`>= 'Abd' AND < 'Abe'`).
- 7.4: `Id = 50000` is a single seek on the primary key instead of reading 12 million rows.
- 7.5: InvoiceNumber is VARCHAR but `N'...'` is NVARCHAR. NVARCHAR has higher precedence, so the **column** is converted for every row. The SELECT operator shows the warning *Type conversion in expression (CONVERT_IMPLICIT ...) may affect "SeekPlan"*. With a SQL collation that conversion blocks the seek. Using `'...'` (varchar) fixes it.
- 7.6: the database collation is case-insensitive (`_CI_`), so `Email = @Email` already matches any case and UPPER is not needed. The result is the same 2 rows.
- 7.7: the plan is built once for any value of @LastName including NULL, so it has to scan and guesses 140,509 rows. `OPTION (RECOMPILE)` builds the plan for the actual value. The NULL check is removed and it seeks with `N'Hassan'`. (Dynamic SQL with only the needed condition works too.)
- 7.8: my own example: converting UTC to Cairo time on the column (`DATEADD(HOUR, 2, PaidAtUtc)`). The fix moves the 2 hours to the other side.

## Task 8 - Sort spill

How I made it: `dbo.SpillDemo` got 1,000 rows with Channel = 'Branch', then statistics on Channel with `NORECOMPUTE` (so they never auto-update), then 250,000 rows with Channel = 'Online'.

What happened: the query `WHERE Channel = 'Online' ORDER BY Amount DESC` was estimated at **501 rows** (the statistics only know 1,000 'Branch' rows) but **250,000** came. The memory grant is calculated from the estimate, so the Sort got only **1 MB**. It doesn't get more memory while running, so it wrote the sorted runs to tempdb. The Sort shows the warning *Operator used tempdb to spill data during execution with spill level 2 and 1 spilled thread*, 5,003 pages written and read back. STATISTICS IO shows them as Worktable read-ahead reads.

Spill level: level 1 means the sort wrote its data to tempdb once and merged it back. Level 2 means even the merge didn't fit in memory, so it needed another pass over tempdb. A higher level means more passes.

Why it is slow: tempdb is on disk, and memory is much faster. Every spilled page is written then read again (twice at level 2), and the query waits on I/O instead of sorting in memory.

Fix: the cause is the stale statistics, so `UPDATE STATISTICS dbo.SpillDemo ST_SpillDemo_Channel WITH FULLSCAN`. After that the estimate is 250,000, the grant is 48,704 KB (31,472 KB used), the plan goes parallel and the **warning is gone** (Worktable reads 0).

## Task 9 - DISTINCT

`SELECT DISTINCT InvoiceId FROM dbo.SpillDemo` (no index on InvoiceId) uses **Hash Match (Aggregate)**. It reads every row, hashes the InvoiceId and puts it in a hash table in memory. If the value is already in the table the row is dropped, otherwise it is added. At the end the hash table holds each value once (248,539 values from 251,000 rows). It needs a memory grant (31.6 MB here) and it can spill like the sort. Here it ran in parallel with a Repartition Streams so each thread gets its own set of values.

The cheaper way is **Stream Aggregate**. It needs the rows to come already **sorted** by InvoiceId. Then equal values are next to each other, so it only compares each row with the previous one and outputs it when the value changes. No hash table and no memory grant, and it is a streaming operator. SQL Server would use it if there was an index on InvoiceId (rows read in order), or if the data was already sorted for another reason, for example an ORDER BY on the same column with a cheap sort or a small number of rows.

`SELECT DISTINCT Id` (the primary key): the plan is only a **Clustered Index Scan**, no aggregate at all. Id is unique, so the optimizer knows there are no duplicates and removes the DISTINCT.

## Task 10 - Numbers or GUIDs

**Numbers (INT / BIGINT IDENTITY or a sequence)**
- Small: 4 or 8 bytes. Every nonclustered index and every FK carries the key, so smaller keys mean smaller indexes and less memory.
- Always increasing: new rows go at the end of the clustered index, so no page splits and little fragmentation.
- Easy to read and type (support calls, URLs, debugging).
- But: the database generates them, so the app has to insert first to know the id. They are hard to merge between databases or servers. They can be guessed (`/invoices/1001`), so they shouldn't be the only security. INT stops at 2.1 billion, BIGINT is needed for very big tables.

**GUIDs (UNIQUEIDENTIFIER)**
- Unique everywhere: can be generated in the app, on a phone or offline before reaching the database. Good for distributed systems, replication, merging data and sync.
- Not guessable, safer to show in URLs.
- But: 16 bytes, 4 times an INT, and that size is repeated in every index and FK. `NEWID()` is random, so inserts go to random pages in a clustered index: page splits, fragmentation and more I/O. `NEWSEQUENTIALID()` or sequential GUIDs from the app reduce that. They are hard to read and type.

**My answer:** use INT/BIGINT as the clustered primary key for normal internal tables (most of the LMS: courses, invoices, enrollments). Use GUIDs when the id must be created outside the database (mobile/offline apps, several services or databases) or must not be guessable. A common mix is a BIGINT clustered key inside the database plus a GUID column with a unique index as the public id in APIs and URLs.

## Task 11

- 11.1: UPDATE using the department code (subqueries are allowed outside Task 5).
- 11.2: finished = Completed or Failed status with a FinalScore. A CASE from the top down: >= 90 A, >= 80 B, >= 70 C, >= 60 D, else F. 444,588 rows.
- 11.3: DELETE with a check that no user has the role, so it can't break UserRoles.
- 11.4: `finance.PaymentStaging` and 3 rows, then **TRUNCATE TABLE**. It is the fastest because it only deallocates the data pages (logged per page, not per row), resets identity, and doesn't fire DELETE triggers. DELETE logs every row. TRUNCATE can't be used if the table is referenced by a FK, which is fine for a staging table.
- 11.5: `DROP TABLE IF EXISTS` for the practice tables (#LateInvoices and dbo.SpillDemo). It doesn't fail if a table is already gone, and only these tables are named, nothing real is dropped. The staging, history, archive and website tables are kept because the business needs them.

## Task 12

- 12.1: `academic.PassingScoreHistory`. The UPDATE has `OUTPUT deleted.PassingScore, inserted.PassingScore, SYSUTCDATETIME(), SUSER_SNAME() INTO` the history table, so the change and its history are one statement. Either both happen or neither.
- 12.2: `DELETE ... OUTPUT deleted.* INTO communication.AnnouncementsArchive WHERE ExpiresAtUtc < DATEADD(MONTH, -6, SYSUTCDATETIME())`. 3,330 announcements moved in one statement.

## Task 13

`academic.WebsiteCourseCatalog` is the website table. The sync is one MERGE (inside `academic.SyncWebsiteCourseCatalog` so it can be run every night):
- NOT MATCHED BY TARGET and active: INSERT.
- MATCHED and (code/title/credits changed or it was hidden and is active again, or it became inactive): UPDATE, `IsVisible = source.IsActive`. The comparison uses a binary collation so a change only in upper/lower case is also caught.
- NOT MATCHED BY SOURCE (course removed): only hide it (`IsVisible = 0`). Nothing is ever deleted.
- `OUTPUT $action, ...` shows what each run changed.

A MERGE can have only one WHEN MATCHED ... UPDATE (two are allowed only if one is DELETE), so both kinds of update are in one branch.

Test:
1. First run: 197 INSERTs (all active courses).
2. Renamed DSAI-101 and deactivated CS301, second run: 2 UPDATEs (new title for DSAI-101, IsVisible 1 to 0 for CS301).
3. Third run: nothing returned, no changes, because every branch has a condition that only matches rows that are different.

## Screenshots

`screenshots/` has the plans and warnings for Tasks 6 to 9.
