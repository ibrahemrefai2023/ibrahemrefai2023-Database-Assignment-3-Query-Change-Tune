USE LmsTrainingLab;
GO

-- 5.1
SELECT  Code        AS [Course Code],
        Title       AS [Course Title],
        CreditHours AS [Credit Hours]
FROM    academic.Courses
WHERE   IsActive = 1
ORDER BY CreditHours DESC, Title ASC;

-- 5.2
SELECT TOP (5) Id, StudentNumber, UserId, EmergencyContactPhone
FROM   [identity].StudentProfiles
ORDER BY NEWID();

-- 5.3
SELECT  Id,
        '[' + Email + ']'  AS EmailWithBrackets,
        DATALENGTH(Email)  AS StoredBytes
FROM    [identity].Users
WHERE   DATALENGTH(Email)
     <> DATALENGTH(TRIM(CHAR(32) + CHAR(9) + CHAR(10) + CHAR(13) + NCHAR(160) FROM Email));

-- 5.4
SELECT  Id, Email
FROM    [identity].Users
WHERE   Email <> LOWER(Email) COLLATE Latin1_General_CS_AS;

-- 5.5
SELECT  Id, Email
FROM    [identity].Users
WHERE   Email NOT LIKE '%@%'
   OR   Email LIKE '@%'
   OR   SUBSTRING(Email, CHARINDEX('@', Email) + 1, LEN(Email)) NOT LIKE '%.%';

-- 5.6
SELECT DISTINCT LOWER(TRIM(SUBSTRING(Email, CHARINDEX('@', Email) + 1, LEN(Email)))) AS EmailProvider
FROM   [identity].Users
WHERE  Email LIKE '%_@_%'
ORDER BY EmailProvider;

-- 5.7
SELECT  Id, Email, FirstName, LastName, LastLoginAtUtc
FROM    [identity].Users
ORDER BY CASE WHEN LastLoginAtUtc IS NULL THEN 1 ELSE 0 END,
         LastLoginAtUtc DESC;

-- 5.8
SELECT  Id, InvoiceId, Amount, CurrencyCode, PaidAtUtc
FROM    finance.Payments
WHERE   PaidAtUtc >= '2026-10-01'
  AND   PaidAtUtc <  '2026-11-01'
ORDER BY PaidAtUtc;

-- 5.9
SELECT  Id,
        InvoiceId,
        Amount,
        PaidAtUtc,
        PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time' AS PaidAtCairo
FROM    finance.Payments
WHERE   DATEPART(HOUR, PaidAtUtc AT TIME ZONE 'UTC' AT TIME ZONE 'Egypt Standard Time') < 5
ORDER BY PaidAtUtc;

-- 5.10
SELECT  Id, SectionId, SessionDate, StartsAtUtc, EndsAtUtc, Topic
FROM    attendance.AttendanceSessions
WHERE   DATEDIFF(DAY, '19000105', SessionDate) % 7 = 0
  AND   SessionDate <= CAST(SYSUTCDATETIME() AS DATE)
ORDER BY SessionDate;

-- 5.11
SELECT  Id,
        FirstName,
        LastName,
        PhoneNumber,
        CASE RIGHT(LEFT(PhoneNumber, LEN(PhoneNumber) - 8), 2)
            WHEN '10' THEN 'Vodafone'
            WHEN '11' THEN 'Etisalat'
            WHEN '12' THEN 'Orange'
            WHEN '15' THEN 'WE'
        END AS Network
FROM    [identity].Users
WHERE   PhoneNumber LIKE '+201[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
   OR   PhoneNumber LIKE '00201[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]'
   OR   PhoneNumber LIKE '01[0125][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]';

-- 5.12
SELECT  Id,
        FirstName,
        LastName,
        CASE
            WHEN LEFT(PhoneNumber, 1) = '+'
                THEN LEFT(PhoneNumber, 4) + REPLICATE('*', LEN(PhoneNumber) - 6) + RIGHT(PhoneNumber, 2)
            ELSE LEFT(PhoneNumber, 3) + REPLICATE('*', LEN(PhoneNumber) - 5) + RIGHT(PhoneNumber, 2)
        END AS MaskedPhone
FROM    [identity].Users
WHERE   LEN(PhoneNumber) >= 7;

-- 5.13
SELECT  Id,
        InvoiceNumber,
        TRY_CAST(RIGHT(InvoiceNumber, CHARINDEX('-', REVERSE(InvoiceNumber)) - 1) AS BIGINT) AS RunningNumber
FROM    finance.Invoices
WHERE   InvoiceNumber LIKE '%-%'
ORDER BY RunningNumber;

-- 5.14
SELECT  Id,
        Title,
        CASE
            WHEN EstimatedMinutes IS NULL THEN 'Not set'
            ELSE CONCAT(EstimatedMinutes / 60, ' h ', EstimatedMinutes % 60, ' min')
        END AS LessonLength
FROM    content.Lessons;

-- 5.15
SELECT  Id, Title, Body, PublishedAtUtc
FROM    communication.Announcements
WHERE   Title LIKE '%[0-9][%]%'
   OR   Body  LIKE '%[0-9][%]%';

-- 5.16
SELECT TOP (5) WITH TIES Id, InvoiceNumber, StudentId, TotalAmount
FROM   finance.Invoices
ORDER BY TotalAmount DESC;

-- 5.17
SELECT TOP (10) PERCENT Id, InvoiceId, Amount, PaidAtUtc
FROM   finance.Payments
ORDER BY Amount DESC;

-- 5.18
SELECT  Id, CourseId, TermId, SectionCode, Location
FROM    delivery.Sections
WHERE   Location <> N'Hall A'
   OR   Location IS NULL;

-- 5.19
SELECT  Id,
        InvoiceNumber,
        TotalAmount,
        PaidAmount,
        TotalAmount - PaidAmount AS AmountOwed,
        CASE WHEN PaidAmount = 0 THEN 'Not paid' ELSE 'Partially paid' END AS PaymentState,
        CASE WHEN DueAtUtc < SYSUTCDATETIME() THEN 'Overdue' ELSE 'Not overdue' END AS DueState,
        CAST(ROUND(PaidAmount * 100.0 / NULLIF(TotalAmount, 0), 1) AS DECIMAL(5, 1)) AS PercentPaid
FROM    finance.Invoices
WHERE   PaidAmount < TotalAmount
ORDER BY AmountOwed DESC;

-- 5.20
SELECT  Id, Email, FirstName, LastName, CreatedAtUtc
FROM    [identity].Users
ORDER BY CreatedAtUtc DESC, Id DESC
OFFSET 40 ROWS FETCH NEXT 20 ROWS ONLY;

-- 5.21
DECLARE @LastShownId BIGINT = 5000000;

SELECT TOP (50) Id, OccurredAtUtc, ActorUserId, ActionCode, EntitySchema, EntityName, EntityKey
FROM   operations.AuditLogs
WHERE  Id > @LastShownId
ORDER BY Id;

-- 5.22
SELECT TOP (10) Id, InvoiceId, Amount, CurrencyCode, PaidAtUtc
FROM   finance.Payments;

SELECT TOP (10) Id, InvoiceId, Amount, CurrencyCode, PaidAtUtc
FROM   finance.Payments
WHERE  PaidAtUtc IS NOT NULL
ORDER BY PaidAtUtc DESC, Id DESC;

-- 5.23
SELECT TOP (10)
        UPPER(TRIM(Title))       AS LessonTitle,
        LEN(TRIM(Title))         AS TitleLength,
        CASE
            WHEN MAX(EstimatedMinutes) IS NULL THEN 'Not set'
            WHEN MAX(EstimatedMinutes) <= 15   THEN 'Quick'
            WHEN MAX(EstimatedMinutes) <= 45   THEN 'Standard'
            ELSE 'Long'
        END                      AS LessonType
FROM    content.Lessons
WHERE   IsPublished = 1
  AND   LEN(TRIM(Title)) > 40
GROUP BY UPPER(TRIM(Title)), LEN(TRIM(Title))
ORDER BY TitleLength DESC, LessonTitle;

-- 5.24
SELECT TOP (12)
        CONVERT(CHAR(7), DueAtUtc, 126)                                    AS DueMonth,
        CurrencyCode,
        CASE WHEN PaidAmount = 0 THEN 'Not paid' ELSE 'Partially paid' END AS PaymentState,
        COUNT(*)                                                           AS InvoiceCount,
        SUM(TotalAmount)                                                   AS TotalAmount,
        SUM(PaidAmount)                                                    AS PaidAmount,
        SUM(TotalAmount - PaidAmount)                                      AS AmountOwed
FROM    finance.Invoices
WHERE   DueAtUtc < SYSUTCDATETIME()
  AND   PaidAmount < TotalAmount
GROUP BY CONVERT(CHAR(7), DueAtUtc, 126),
         CurrencyCode,
         CASE WHEN PaidAmount = 0 THEN 'Not paid' ELSE 'Partially paid' END
ORDER BY DueMonth DESC, CurrencyCode, PaymentState;
