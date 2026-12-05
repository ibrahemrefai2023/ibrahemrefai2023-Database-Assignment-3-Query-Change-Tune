USE LmsTrainingLab;
GO

-- 13
CREATE TABLE academic.WebsiteCourseCatalog
(
    CourseId     INT            NOT NULL CONSTRAINT PK_WebsiteCourseCatalog PRIMARY KEY,
    Code         VARCHAR(30)    NOT NULL,
    Title        NVARCHAR(200)  NOT NULL,
    CreditHours  DECIMAL(5,2)   NOT NULL,
    IsVisible    BIT            NOT NULL CONSTRAINT DF_WebsiteCourseCatalog_IsVisible DEFAULT 1,
    LastSyncedAt DATETIME2(3)   NOT NULL CONSTRAINT DF_WebsiteCourseCatalog_LastSyncedAt DEFAULT SYSUTCDATETIME()
);
GO

CREATE OR ALTER PROCEDURE academic.SyncWebsiteCourseCatalog
AS
BEGIN
    SET NOCOUNT ON;

    MERGE academic.WebsiteCourseCatalog AS target
    USING academic.Courses AS source
        ON target.CourseId = source.Id
    WHEN NOT MATCHED BY TARGET AND source.IsActive = 1 THEN
        INSERT (CourseId, Code, Title, CreditHours, IsVisible, LastSyncedAt)
        VALUES (source.Id, source.Code, source.Title, source.CreditHours, 1, SYSUTCDATETIME())
    WHEN MATCHED AND (   (source.IsActive = 1
                          AND (   target.Code        COLLATE Latin1_General_BIN <> source.Code
                               OR target.Title       COLLATE Latin1_General_BIN <> source.Title
                               OR target.CreditHours <> source.CreditHours
                               OR target.IsVisible   = 0))
                      OR (source.IsActive = 0 AND target.IsVisible = 1)) THEN
        UPDATE SET target.Code         = source.Code,
                   target.Title        = source.Title,
                   target.CreditHours  = source.CreditHours,
                   target.IsVisible    = source.IsActive,
                   target.LastSyncedAt = SYSUTCDATETIME()
    WHEN NOT MATCHED BY SOURCE AND target.IsVisible = 1 THEN
        UPDATE SET target.IsVisible    = 0,
                   target.LastSyncedAt = SYSUTCDATETIME()
    OUTPUT $action          AS SyncAction,
           inserted.CourseId,
           deleted.Title    AS OldTitle,
           inserted.Title   AS NewTitle,
           deleted.IsVisible  AS WasVisible,
           inserted.IsVisible AS IsVisible;
END;
GO

-- 13
EXEC academic.SyncWebsiteCourseCatalog;
GO

-- 13
UPDATE academic.Courses
SET    Title = N'Introduction to Data Analysis with Python'
WHERE  Code = 'DSAI-101';

UPDATE academic.Courses
SET    IsActive = 0
WHERE  Code = 'CS301';

EXEC academic.SyncWebsiteCourseCatalog;
GO

-- 13
EXEC academic.SyncWebsiteCourseCatalog;
GO

SELECT * FROM academic.WebsiteCourseCatalog WHERE Code IN ('DSAI-101', 'CS301');
GO
