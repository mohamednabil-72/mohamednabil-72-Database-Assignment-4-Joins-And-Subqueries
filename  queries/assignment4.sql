USE LmsTrainingLab;
GO

-- Task 01  
SELECT
    c.Code AS CourseCode,
    UPPER(c.Title) AS CourseTitle,
    d.Name AS DepartmentName,
    CAST(CAST(c.CreditHours AS INT) AS VARCHAR(10)) + ' credit hours' AS CreditHours,
    CAST(CAST(c.Price AS DECIMAL(10, 2)) AS VARCHAR(20)) + ' EGP' AS Price
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
ORDER BY c.Price DESC, c.Code ASC;


-- Task 02  
SELECT
    d.Code AS DeptCode,
    d.Name AS Department,
    c.Code AS CourseCode,
    ISNULL(c.Title, 'No Courses Available') AS Course
FROM academic.Departments AS d
LEFT JOIN academic.Courses AS c
    ON c.DepartmentId = d.Id
WHERE d.IsDeleted = 0
ORDER BY d.Name ASC, c.Title ASC;


-- Task 03  
SELECT
    sp.StudentNumber AS StudentNo,
    u.FirstName + ' ' + u.LastName AS FullName,
    u.Email AS Email,
    ISNULL(u.PhoneNumber, 'Not Provided') AS Phone,
    sp.AdmissionDate AS Admitted,
    DATEDIFF(DAY, sp.AdmissionDate, CAST(SYSUTCDATETIME() AS DATE)) AS DaysSinceAdmission,
    CAST(sp.CurrentGpa AS DECIMAL(3, 2)) AS GPA
FROM [identity].StudentProfiles AS sp
INNER JOIN [identity].Users AS u
    ON u.Id = sp.UserId
ORDER BY sp.AdmissionDate DESC, sp.StudentNumber ASC;


-- Task 04 
SELECT
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    CAST(c.Price AS DECIMAL(10, 2)) AS Price
FROM academic.Courses AS c
LEFT JOIN content.CourseModules AS m
    ON m.CourseId = c.Id
WHERE c.IsActive = 1
  AND m.Id IS NULL
ORDER BY c.CreditHours DESC, c.Title ASC;


-- Task 05  
SELECT
    sp.StudentNumber AS StudentNo,
    i.InvoiceNumber AS Invoice,
    CAST(i.TotalAmount AS DECIMAL(10, 2)) AS Total,
    CAST(i.PaidAmount AS DECIMAL(10, 2)) AS Paid,
    CAST(i.TotalAmount - i.PaidAmount AS DECIMAL(10, 2)) AS Remaining,
    CONVERT(VARCHAR(16), i.DueAtUtc, 120) AS DueUtc,
    DATEDIFF(DAY, CAST(SYSUTCDATETIME() AS DATE), CAST(i.DueAtUtc AS DATE)) AS DaysUntilDue
FROM finance.Invoices AS i
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = i.StudentId
WHERE i.TotalAmount - i.PaidAmount > 0
ORDER BY Remaining DESC, i.InvoiceNumber ASC;


-- Task 06  
SELECT
    i.InvoiceNumber AS Invoice,
    CAST(i.TotalAmount AS DECIMAL(10, 2)) AS InvoiceTotal,
    CAST(ISNULL(p.Amount, 0) AS DECIMAL(10, 2)) AS Payment,
    CONVERT(VARCHAR(16), p.PaidAtUtc, 120) AS PaidAtUtc,
    CASE
        WHEN p.Id IS NOT NULL THEN 'Payment Recorded'
        ELSE 'No Qualifying Payment'
    END AS Status
FROM finance.Invoices AS i
LEFT JOIN finance.Payments AS p
    ON p.InvoiceId = i.Id
   AND p.Amount >= 500
ORDER BY i.InvoiceNumber ASC, p.PaidAtUtc DESC;


-- Task 07  
SELECT
    c.Title AS Course,
    c.Code + '-' + s.SectionCode AS Section,
    t.Name AS Term,
    s.Capacity AS Seats,
    DATEDIFF(DAY, t.StartDate, t.EndDate) AS TermLengthDays
FROM delivery.Sections AS s
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
INNER JOIN delivery.AcademicTerms AS t
    ON t.Id = s.TermId
WHERE c.IsActive = 1
ORDER BY t.StartDate DESC, Section ASC;


-- Task 08  
SELECT
    sp.StudentNumber AS StudentNo,
    u.FirstName + ' ' + u.LastName AS FullName,
    s.SectionCode AS Section,
    CONVERT(VARCHAR(16), e.EnrolledAtUtc, 120) AS EnrolledAtUtc,
    CAST(e.FinalScore AS DECIMAL(5, 2)) AS FinalScore,
    ISNULL(e.FinalGrade, 'Pending') AS Grade
FROM delivery.Enrollments AS e
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = e.StudentId
INNER JOIN [identity].Users AS u
    ON u.Id = sp.UserId
INNER JOIN delivery.Sections AS s
    ON s.Id = e.SectionId
ORDER BY e.FinalScore DESC, sp.StudentNumber ASC;


-- Task 09  
SELECT
    c.Title AS Course,
    m.Title AS Module,
    l.Title AS Lesson,
    ISNULL(l.EstimatedMinutes, 0) AS Minutes,
    CASE
        WHEN m.Id IS NULL THEN 'Module Missing'
        WHEN l.Id IS NULL THEN 'Lesson Missing'
        WHEN l.IsPublished = 0 THEN 'Draft'
        ELSE 'Ready'
    END AS Status
FROM academic.Courses AS c
LEFT JOIN content.CourseModules AS m
    ON m.CourseId = c.Id
LEFT JOIN content.Lessons AS l
    ON l.ModuleId = m.Id
ORDER BY c.Title ASC, m.SortOrder ASC, l.SortOrder ASC;


-- Task 10  
SELECT
    ip.EmployeeNumber AS EmployeeNo,
    u.FirstName + ' ' + u.LastName AS Instructor,
    ip.AcademicTitle AS Title,
    c.Title AS Course,
    s.SectionCode AS Section,
    DATEDIFF(MONTH, ip.HireDate, CAST(SYSUTCDATETIME() AS DATE)) AS MonthsOfService,
    CASE
        WHEN si.IsPrimary = 1 THEN 'Lead Instructor'
        ELSE 'Supporting Instructor'
    END AS Responsibility
FROM delivery.SectionInstructors AS si
INNER JOIN [identity].InstructorProfiles AS ip
    ON ip.Id = si.InstructorId
INNER JOIN [identity].Users AS u
    ON u.Id = ip.UserId
INNER JOIN delivery.Sections AS s
    ON s.Id = si.SectionId
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
ORDER BY ip.HireDate ASC, Instructor ASC;


-- Task 11 
SELECT
    sp.StudentNumber AS StudentNo,
    u.FirstName + ' ' + u.LastName AS Name,
    c.Code AS Code,
    c.Title AS Course,
    s.SectionCode AS Section,
    CAST(c.PassingScore AS DECIMAL(5, 2)) AS PassMark,
    CAST(e.FinalScore AS DECIMAL(5, 2)) AS Score,
    CAST(e.FinalScore - c.PassingScore AS DECIMAL(5, 2)) AS Difference,
    CASE
        WHEN e.FinalScore IS NULL THEN 'Pending'
        WHEN e.FinalScore >= c.PassingScore THEN 'Passed'
        ELSE 'Failed'
    END AS Result
FROM delivery.Enrollments AS e
INNER JOIN [identity].StudentProfiles AS sp
    ON sp.Id = e.StudentId
INNER JOIN [identity].Users AS u
    ON u.Id = sp.UserId
INNER JOIN delivery.Sections AS s
    ON s.Id = e.SectionId
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
ORDER BY c.Title ASC, e.FinalScore DESC;


-- Task 12  
SELECT
    c.Title AS Course,
    s.SectionCode AS Section,
    s.Capacity AS Capacity,
    COUNT(e.Id) AS SeatsTaken,
    s.Capacity - COUNT(e.Id) AS SeatsLeft,
    CASE
        WHEN s.Capacity = 0 THEN NULL
        ELSE CAST(COUNT(e.Id) * 100.0 / s.Capacity AS DECIMAL(5, 2))
    END AS OccupancyPercent
FROM delivery.Sections AS s
INNER JOIN academic.Courses AS c
    ON c.Id = s.CourseId
INNER JOIN delivery.Enrollments AS e
    ON e.SectionId = s.Id
INNER JOIN ref.EnrollmentStatuses AS es
    ON es.Id = e.EnrollmentStatusId
WHERE c.IsActive = 1
  AND es.CountsTowardCapacity = 1
GROUP BY
    c.Title,
    s.Id,
    s.SectionCode,
    s.Capacity
HAVING COUNT(e.Id) >= 20
ORDER BY OccupancyPercent DESC, s.SectionCode ASC;


-- Task 13 
SELECT
    c.Code AS Code,
    c.Title AS Course,
    COUNT(e.FinalScore) AS Graded,
    CAST(MAX(e.FinalScore) AS DECIMAL(5, 2)) AS Highest,
    CAST(MIN(e.FinalScore) AS DECIMAL(5, 2)) AS Lowest,
    CAST(AVG(1.0 * e.FinalScore) AS DECIMAL(5, 2)) AS Average,
    SUM(CASE WHEN e.FinalScore >= c.PassingScore THEN 1 ELSE 0 END) AS Passed,
    SUM(CASE WHEN e.FinalScore < c.PassingScore THEN 1 ELSE 0 END) AS Failed
FROM academic.Courses AS c
INNER JOIN delivery.Sections AS s
    ON s.CourseId = c.Id
INNER JOIN delivery.Enrollments AS e
    ON e.SectionId = s.Id
WHERE c.IsActive = 1
  AND e.FinalScore IS NOT NULL
GROUP BY c.Id, c.Code, c.Title
HAVING COUNT(e.FinalScore) >= 10
   AND AVG(1.0 * e.FinalScore) >= 85
ORDER BY Average DESC, c.Code ASC;


-- Task 14  
SELECT
    YEAR(e.EnrolledAtUtc) AS [Year],
    MONTH(e.EnrolledAtUtc) AS MonthNumber,
    DATENAME(MONTH, e.EnrolledAtUtc) AS [Month],
    COUNT(*) AS Enrollments,
    COUNT(DISTINCT e.StudentId) AS Students,
    COUNT(DISTINCT s.CourseId) AS Courses
FROM delivery.Enrollments AS e
INNER JOIN delivery.Sections AS s
    ON s.Id = e.SectionId
WHERE e.EnrolledAtUtc >= DATEFROMPARTS(YEAR(SYSUTCDATETIME()), 1, 1)
  AND e.EnrolledAtUtc <  DATEFROMPARTS(YEAR(SYSUTCDATETIME()) + 1, 1, 1)
GROUP BY
    YEAR(e.EnrolledAtUtc),
    MONTH(e.EnrolledAtUtc),
    DATENAME(MONTH, e.EnrolledAtUtc)
HAVING COUNT(*) >= 20
ORDER BY [Year] ASC, MonthNumber ASC;


-- Task 15  
SELECT
    c.Code AS Code,
    c.Title AS Course,
    CAST(CAST(c.Price AS DECIMAL(10, 2)) AS VARCHAR(20)) + ' EGP' AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.Price > (
      SELECT AVG(c2.Price)
      FROM academic.Courses AS c2
      WHERE c2.IsActive = 1
  )
ORDER BY c.Price DESC, c.Code ASC;


-- Task 16  
SELECT
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    CAST(c.Price AS DECIMAL(10, 2)) AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.CreditHours IN (
      SELECT DISTINCT TOP (2) c2.CreditHours
      FROM academic.Courses AS c2
      WHERE c2.IsActive = 1
      ORDER BY c2.CreditHours DESC
  )
ORDER BY c.CreditHours DESC, c.Price DESC, c.Code ASC;


-- Task 17 
SELECT
    c.Code AS Code,
    c.Title AS Course,
    c.CreditHours AS CreditHours,
    CAST(c.Price AS DECIMAL(10, 2)) AS Price
FROM academic.Courses AS c
WHERE c.IsActive = 1
  AND c.Price = (
      SELECT MAX(c2.Price)
      FROM academic.Courses AS c2
      WHERE c2.IsActive = 1
        AND c2.Price < (
            SELECT MAX(c3.Price)
            FROM academic.Courses AS c3
            WHERE c3.IsActive = 1
        )
  )
ORDER BY c.CreditHours DESC, c.Title ASC, c.Code ASC;


-- Task 18 
SELECT
    UPPER(d.Name) AS Department,
    c.Code AS Code,
    c.Title AS Course,
    CAST(CAST(c.Price AS DECIMAL(10, 2)) AS VARCHAR(20)) + ' EGP' AS Price
FROM academic.Courses AS c
INNER JOIN academic.Departments AS d
    ON d.Id = c.DepartmentId
WHERE c.IsActive = 1
  AND c.Price = (
      SELECT MAX(c2.Price)
      FROM academic.Courses AS c2
      WHERE c2.DepartmentId = c.DepartmentId
        AND c2.IsActive = 1
  )
ORDER BY d.Name ASC, c.Title ASC, c.Code ASC;


-- Task 19  
SELECT
    d.Name AS Department,
    COUNT(*) AS GradedCourses,
    CAST(AVG(1.0 * ca.CourseAvg) AS DECIMAL(5, 2)) AS DepartmentAverage
FROM (
    SELECT
        c.DepartmentId,
        c.Id AS CourseId,
        AVG(1.0 * e.FinalScore) AS CourseAvg
    FROM academic.Courses AS c
    INNER JOIN delivery.Sections AS s
        ON s.CourseId = c.Id
    INNER JOIN delivery.Enrollments AS e
        ON e.SectionId = s.Id
    WHERE e.FinalScore IS NOT NULL
    GROUP BY c.DepartmentId, c.Id
) AS ca
INNER JOIN academic.Departments AS d
    ON d.Id = ca.DepartmentId
GROUP BY d.Id, d.Name
ORDER BY DepartmentAverage DESC, d.Name ASC;


-- Task 20 
SET STATISTICS IO, TIME ON;

-- Developer A
SELECT DISTINCT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
INNER JOIN delivery.Enrollments AS e
    ON e.StudentId = s.Id
ORDER BY s.StudentNumber, s.Id;

-- Developer B
SELECT
    s.Id,
    s.StudentNumber
FROM [identity].StudentProfiles AS s
WHERE EXISTS
(
    SELECT 1
    FROM delivery.Enrollments AS e
    WHERE e.StudentId = s.Id
)
ORDER BY s.StudentNumber, s.Id;

SET STATISTICS IO, TIME OFF;