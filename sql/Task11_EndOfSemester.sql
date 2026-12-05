USE LmsTrainingLab;
GO

-- 11.1
UPDATE academic.Courses
SET    PassingScore = 65
WHERE  DepartmentId = (SELECT Id FROM academic.Departments WHERE Code = 'DSAI');

SELECT Id, Code, Title, PassingScore
FROM   academic.Courses
WHERE  DepartmentId = (SELECT Id FROM academic.Departments WHERE Code = 'DSAI');
GO

-- 11.2
UPDATE delivery.Enrollments
SET    FinalGrade = CASE
                        WHEN FinalScore >= 90 THEN 'A'
                        WHEN FinalScore >= 80 THEN 'B'
                        WHEN FinalScore >= 70 THEN 'C'
                        WHEN FinalScore >= 60 THEN 'D'
                        ELSE 'F'
                    END
WHERE  FinalScore IS NOT NULL
  AND  EnrollmentStatusId IN (SELECT Id FROM ref.EnrollmentStatuses WHERE Code IN ('COMPLETED', 'FAILED'));

SELECT FinalGrade, COUNT(*) AS Enrollments, MIN(FinalScore) AS MinScore, MAX(FinalScore) AS MaxScore
FROM   delivery.Enrollments
WHERE  FinalScore IS NOT NULL
  AND  EnrollmentStatusId IN (SELECT Id FROM ref.EnrollmentStatuses WHERE Code IN ('COMPLETED', 'FAILED'))
GROUP BY FinalGrade
ORDER BY FinalGrade;
GO

-- 11.3
DELETE FROM [identity].Roles
WHERE  Code = 'TEACHING_ASSISTANT'
  AND  Id NOT IN (SELECT RoleId FROM [identity].UserRoles);

SELECT * FROM [identity].Roles;
GO

-- 11.4
CREATE TABLE finance.PaymentStaging
(
    InvoiceNumber     VARCHAR(30)   NOT NULL,
    Amount            DECIMAL(12,2) NOT NULL,
    CurrencyCode      CHAR(3)       NOT NULL,
    PaidAtUtc         DATETIME2(0)  NOT NULL,
    ExternalReference NVARCHAR(200) NULL,
    LoadedAtUtc       DATETIME2(0)  NOT NULL CONSTRAINT DF_PaymentStaging_LoadedAtUtc DEFAULT SYSUTCDATETIME()
);

INSERT INTO finance.PaymentStaging (InvoiceNumber, Amount, CurrencyCode, PaidAtUtc, ExternalReference)
VALUES ('LAB-INV-2026-000001', 1500.00, 'EGP', '2026-12-01 09:15:00', N'BANK-TRX-88120'),
       ('LAB-INV-2026-000001', 1000.00, 'EGP', '2026-12-02 11:40:00', N'BANK-TRX-88177'),
       ('LAB-INV-2026-000001',  500.00, 'EGP', '2026-12-03 18:05:00', N'FAWRY-552019');

SELECT * FROM finance.PaymentStaging;

TRUNCATE TABLE finance.PaymentStaging;

SELECT COUNT(*) AS RowsAfterTruncate FROM finance.PaymentStaging;
GO

-- 11.5
DROP TABLE IF EXISTS #LateInvoices;
DROP TABLE IF EXISTS dbo.SpillDemo;
GO
