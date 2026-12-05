USE LmsTrainingLab;
GO

-- 12.1
CREATE TABLE academic.PassingScoreHistory
(
    Id               INT IDENTITY(1, 1) NOT NULL CONSTRAINT PK_PassingScoreHistory PRIMARY KEY,
    CourseId         INT           NOT NULL,
    CourseCode       VARCHAR(30)   NOT NULL,
    OldPassingScore  DECIMAL(5,2)  NOT NULL,
    NewPassingScore  DECIMAL(5,2)  NOT NULL,
    ChangedAtUtc     DATETIME2(3)  NOT NULL,
    ChangedBy        NVARCHAR(128) NOT NULL
);
GO

-- 12.1
UPDATE academic.Courses
SET    PassingScore = 70
OUTPUT inserted.Id,
       inserted.Code,
       deleted.PassingScore,
       inserted.PassingScore,
       SYSUTCDATETIME(),
       SUSER_SNAME()
INTO   academic.PassingScoreHistory (CourseId, CourseCode, OldPassingScore, NewPassingScore, ChangedAtUtc, ChangedBy)
WHERE  DepartmentId = (SELECT Id FROM academic.Departments WHERE Code = 'DSAI');

SELECT * FROM academic.PassingScoreHistory ORDER BY Id;
GO

-- 12.2
CREATE TABLE communication.AnnouncementsArchive
(
    Id              BIGINT         NOT NULL CONSTRAINT PK_AnnouncementsArchive PRIMARY KEY,
    SectionId       BIGINT         NULL,
    Title           NVARCHAR(200)  NOT NULL,
    Body            NVARCHAR(MAX)  NOT NULL,
    PublishedAtUtc  DATETIME2      NULL,
    ExpiresAtUtc    DATETIME2      NULL,
    CreatedByUserId BIGINT         NOT NULL,
    CreatedAtUtc    DATETIME2      NOT NULL,
    UpdatedAtUtc    DATETIME2      NOT NULL,
    Status          TINYINT        NOT NULL,
    ArchivedAtUtc   DATETIME2(3)   NOT NULL
);
GO

-- 12.2
DELETE FROM communication.Announcements
OUTPUT deleted.Id,
       deleted.SectionId,
       deleted.Title,
       deleted.Body,
       deleted.PublishedAtUtc,
       deleted.ExpiresAtUtc,
       deleted.CreatedByUserId,
       deleted.CreatedAtUtc,
       deleted.UpdatedAtUtc,
       deleted.Status,
       SYSUTCDATETIME()
INTO   communication.AnnouncementsArchive
       (Id, SectionId, Title, Body, PublishedAtUtc, ExpiresAtUtc, CreatedByUserId,
        CreatedAtUtc, UpdatedAtUtc, Status, ArchivedAtUtc)
WHERE  ExpiresAtUtc < DATEADD(MONTH, -6, SYSUTCDATETIME());

SELECT COUNT(*) AS ArchivedAnnouncements FROM communication.AnnouncementsArchive;
SELECT COUNT(*) AS OldAnnouncementsLeft
FROM   communication.Announcements
WHERE  ExpiresAtUtc < DATEADD(MONTH, -6, SYSUTCDATETIME());
GO
