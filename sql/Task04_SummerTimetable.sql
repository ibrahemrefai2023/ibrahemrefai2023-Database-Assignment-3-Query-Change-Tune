USE LmsTrainingLab;
GO

-- 4
DECLARE @LastTermId INT = (SELECT TOP (1) Id
                           FROM delivery.AcademicTerms
                           WHERE StartDate <= CAST(SYSUTCDATETIME() AS DATE)
                           ORDER BY StartDate DESC);

DECLARE @Summer2027Id INT = (SELECT Id
                             FROM delivery.AcademicTerms
                             WHERE AcademicYear = 2027 AND TermCode = 'SUMMER');

INSERT INTO delivery.Sections (CourseId, TermId, SectionCode, Capacity, Location, DeliveryMode, Status)
SELECT CourseId, @Summer2027Id, SectionCode, Capacity, Location, DeliveryMode, 1
FROM   delivery.Sections
WHERE  TermId = @LastTermId;

SELECT Id, CourseId, TermId, SectionCode, Capacity, Location, DeliveryMode, Status, CreatedAtUtc
FROM   delivery.Sections
WHERE  TermId = @Summer2027Id
ORDER BY CourseId, SectionCode;
