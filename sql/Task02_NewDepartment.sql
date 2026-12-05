USE LmsTrainingLab;
GO

-- 2.1
INSERT INTO academic.Departments (Code, Name, Description)
VALUES ('DSAI', N'Data Science & Artificial Intelligence', N'Department of Data Science and Artificial Intelligence');

SELECT * FROM academic.Departments WHERE Code = 'DSAI';

-- 2.2
DECLARE @DsaiDepartmentId INT = (SELECT Id FROM academic.Departments WHERE Code = 'DSAI');

INSERT INTO academic.Courses (DepartmentId, Code, Title, CreditHours, PassingScore)
VALUES (@DsaiDepartmentId, 'DSAI-101', N'Introduction to Data Analysis', 3, 60);

SELECT * FROM academic.Courses WHERE Code = 'DSAI-101';

-- 2.3
INSERT INTO delivery.AcademicTerms
    (AcademicYear, TermCode, Name, StartDate, EndDate, RegistrationStartDate, RegistrationEndDate, Status)
VALUES
    (2027, 'SUMMER', N'Summer 2027', '2027-06-15', '2027-08-31', '2027-05-01', '2027-06-10', 1);

SELECT * FROM delivery.AcademicTerms WHERE AcademicYear = 2027 AND TermCode = 'SUMMER';

-- 2.4
DECLARE @AdminUserId BIGINT = (SELECT TOP (1) UserId
                               FROM [identity].UserRoles
                               WHERE RoleId = (SELECT Id FROM [identity].Roles WHERE Code = 'ACADEMIC_ADMIN')
                               ORDER BY UserId);

INSERT INTO communication.Announcements
    (SectionId, Title, Body, PublishedAtUtc, ExpiresAtUtc, CreatedByUserId, Status)
VALUES
    (NULL,
     N'Summer 2027 registration opens on 1 May',
     N'Dear students, registration for the Summer 2027 term opens on 1 May 2027 and closes on 10 June 2027. Classes run from 15 June to 31 August 2027.',
     SYSUTCDATETIME(),
     '2027-06-10',
     @AdminUserId,
     2);

SELECT * FROM communication.Announcements WHERE Title = N'Summer 2027 registration opens on 1 May';

-- 2.5
INSERT INTO [identity].Roles (Code, Name, Description, IsSystem)
VALUES ('TEACHING_ASSISTANT', N'Teaching assistant', N'Helps instructors with sections, grading and attendance.', 0);

SELECT * FROM [identity].Roles WHERE Code = 'TEACHING_ASSISTANT';
