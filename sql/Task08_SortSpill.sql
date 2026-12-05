USE LmsTrainingLab;
GO

-- 8
DROP TABLE IF EXISTS dbo.SpillDemo;

CREATE TABLE dbo.SpillDemo
(
    Id        INT IDENTITY(1, 1) NOT NULL CONSTRAINT PK_SpillDemo PRIMARY KEY,
    InvoiceId BIGINT        NOT NULL,
    Amount    DECIMAL(12,2) NOT NULL,
    Channel   VARCHAR(20)   NOT NULL,
    Note      CHAR(50)      NOT NULL
);

INSERT INTO dbo.SpillDemo (InvoiceId, Amount, Channel, Note)
SELECT TOP (1000) InvoiceId, Amount, 'Branch', 'old row'
FROM finance.Payments
ORDER BY Id;

CREATE STATISTICS ST_SpillDemo_Channel ON dbo.SpillDemo (Channel) WITH FULLSCAN, NORECOMPUTE;

INSERT INTO dbo.SpillDemo (InvoiceId, Amount, Channel, Note)
SELECT TOP (250000) InvoiceId, Amount, 'Online', 'new row'
FROM finance.Payments
ORDER BY Id;
GO

-- 8
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, InvoiceId, Amount, Channel, Note
FROM dbo.SpillDemo
WHERE Channel = 'Online'
ORDER BY Amount DESC
OPTION (RECOMPILE);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

-- 8
UPDATE STATISTICS dbo.SpillDemo ST_SpillDemo_Channel WITH FULLSCAN;
GO

-- 8
SET STATISTICS IO ON;
SET STATISTICS TIME ON;

SELECT Id, InvoiceId, Amount, Channel, Note
FROM dbo.SpillDemo
WHERE Channel = 'Online'
ORDER BY Amount DESC
OPTION (RECOMPILE);

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO
