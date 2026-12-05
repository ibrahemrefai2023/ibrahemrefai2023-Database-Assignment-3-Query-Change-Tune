USE LmsTrainingLab;
GO

-- 7
CREATE INDEX IX_Users_Email        ON [identity].Users (Email)        INCLUDE (FirstName, LastName);
CREATE INDEX IX_Users_LastName     ON [identity].Users (LastName)     INCLUDE (FirstName, Email);
CREATE INDEX IX_Users_CreatedAtUtc ON [identity].Users (CreatedAtUtc) INCLUDE (Email);
CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc)    INCLUDE (InvoiceId, Amount);
CREATE INDEX IX_Invoices_Number    ON finance.Invoices (InvoiceNumber);
GO

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- 7.1
SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
  AND MONTH(CreatedAtUtc) = 3;

SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >= '2026-03-01'
  AND CreatedAtUtc <  '2026-04-01';
GO

-- 7.2
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc, SYSUTCDATETIME()) <= 30;

SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(DAY, -30, CAST(SYSUTCDATETIME() AS DATE));
GO

-- 7.3
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';
GO

-- 7.4
SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;

SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;
GO

-- 7.5
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = N'LAB-INV-2026-000001';

SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';
GO

-- 7.6
DECLARE @Email NVARCHAR(320) = N'Dina.Hassan418728@gmail.com';

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);

SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email;
GO

-- 7.7
DECLARE @LastName NVARCHAR(100) = N'Hassan';

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName);

SELECT Id, FirstName, Email
FROM [identity].Users
WHERE (@LastName IS NULL OR LastName = @LastName)
OPTION (RECOMPILE);
GO

-- 7.8
SELECT Id, InvoiceId, Amount, PaidAtUtc
FROM finance.Payments
WHERE DATEADD(HOUR, 2, PaidAtUtc) >= '2026-10-01'
  AND DATEADD(HOUR, 2, PaidAtUtc) <  '2026-11-01';

SELECT Id, InvoiceId, Amount, PaidAtUtc
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(HOUR, -2, CAST('2026-10-01' AS DATETIME2))
  AND PaidAtUtc <  DATEADD(HOUR, -2, CAST('2026-11-01' AS DATETIME2));
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
