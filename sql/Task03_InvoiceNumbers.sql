USE LmsTrainingLab;
GO

-- 3.1
CREATE SEQUENCE finance.InvoiceNumberSeq
    AS BIGINT
    START WITH 1
    INCREMENT BY 1
    NO CYCLE;
GO

-- 3.1
ALTER TABLE finance.Invoices
    ADD CONSTRAINT DF_Invoices_InvoiceNumber
    DEFAULT ('LAB-INV-' + CONVERT(CHAR(4), YEAR(SYSUTCDATETIME())) + '-'
             + RIGHT('000000' + CONVERT(VARCHAR(20), NEXT VALUE FOR finance.InvoiceNumberSeq), 6))
    FOR InvoiceNumber;
GO

-- 3.2
DECLARE @StudentId BIGINT = (SELECT TOP (1) Id FROM [identity].StudentProfiles ORDER BY Id);
DECLARE @TermId INT = (SELECT TOP (1) Id FROM delivery.AcademicTerms
                       WHERE StartDate <= CAST(SYSUTCDATETIME() AS DATE)
                       ORDER BY StartDate DESC);

INSERT INTO finance.Invoices
    (StudentId, TermId, CurrencyCode, IssuedAtUtc, DueAtUtc, TotalAmount, PaidAmount, Status)
OUTPUT inserted.Id, inserted.InvoiceNumber, inserted.StudentId, inserted.TotalAmount,
       inserted.PaidAmount, inserted.IssuedAtUtc, inserted.DueAtUtc
VALUES
    (@StudentId, @TermId, 'EGP', SYSUTCDATETIME(), DATEADD(DAY, 30, SYSUTCDATETIME()), 4500, 0, 2);
GO

-- 3.3
SELECT current_value AS CurrentValueBefore FROM sys.sequences WHERE name = 'InvoiceNumberSeq';

BEGIN TRANSACTION;
    SELECT NEXT VALUE FOR finance.InvoiceNumberSeq AS NumberTakenInsideTransaction;
ROLLBACK TRANSACTION;

SELECT current_value AS CurrentValueAfterRollback FROM sys.sequences WHERE name = 'InvoiceNumberSeq';

SELECT NEXT VALUE FOR finance.InvoiceNumberSeq AS NextNumberAfterRollback;
GO
