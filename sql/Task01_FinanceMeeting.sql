USE LmsTrainingLab;
GO

-- 1.1
DROP TABLE IF EXISTS #LateInvoices;

SELECT  Id                                          AS InvoiceId,
        InvoiceNumber,
        StudentId,
        TotalAmount                                 AS InvoiceAmount,
        PaidAmount,
        TotalAmount - PaidAmount                    AS RemainingAmount,
        DATEDIFF(DAY, DueAtUtc, SYSUTCDATETIME())   AS DaysLate,
        DueAtUtc
INTO    #LateInvoices
FROM    finance.Invoices
WHERE   DueAtUtc < SYSUTCDATETIME()
  AND   PaidAmount < TotalAmount;

SELECT * FROM #LateInvoices;

-- 1.2
ALTER TABLE #LateInvoices ADD Priority VARCHAR(10) NULL;

UPDATE #LateInvoices
SET Priority = CASE
                   WHEN DueAtUtc < DATEADD(MONTH, -2, SYSUTCDATETIME())
                     OR RemainingAmount > 10000                         THEN 'Urgent'
                   WHEN DueAtUtc < DATEADD(MONTH, -1, SYSUTCDATETIME()) THEN 'Medium'
                   ELSE 'Low'
               END;

-- 1.3
SELECT  InvoiceNumber,
        StudentId,
        InvoiceAmount,
        PaidAmount,
        RemainingAmount,
        DaysLate,
        Priority
FROM    #LateInvoices
ORDER BY CASE Priority WHEN 'Urgent' THEN 1 WHEN 'Medium' THEN 2 ELSE 3 END,
         RemainingAmount DESC;
