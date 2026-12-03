USE GIUConnect;
GO

GO
CREATE FUNCTION ViewPersonInfo
(
@person_id INT
)
RETURNS TABLE
AS
RETURN
(
SELECT
p.person_id,
p.full_name,
p.email,
p.phone,
p.account_status,
CASE
WHEN s.person_id  IS NOT NULL THEN 'Student'
WHEN ga.person_id IS NOT NULL THEN 'GIU Academic'
WHEN pp.person_id IS NOT NULL THEN 'Partner Professor'
WHEN cr.person_id IS NOT NULL THEN 'Company Representative'
ELSE 'No role assigned'
END AS role,
s.student_no,
s.current_semester,
s.gpa,
s.language_level,
s.cv,
s.program_id,
ga.academic_rank,
ga.dept_id AS giu_dept_id,
pp.title AS partner_prof_title,
pp.pdept_id AS partner_dept_id,
cr.company_name,
cr.sector,
cr.position,
cr.location,
i.role AS interviewer_role,
CASE WHEN tp.person_id IS NOT NULL THEN 'Registered' ELSE 'Not registered' END AS topic_provider_status
FROM Person AS p
LEFT JOIN Student AS s              ON p.person_id = s.person_id
LEFT JOIN GIU_Academic AS ga        ON p.person_id = ga.person_id
LEFT JOIN Partner_Professor AS pp   ON p.person_id = pp.person_id
LEFT JOIN Company_Rep AS cr         ON p.person_id = cr.person_id
LEFT JOIN Interviewer AS i          ON p.person_id = i.person_id
LEFT JOIN Topic_Provider AS tp      ON p.person_id = tp.person_id
WHERE p.person_id = @person_id
)
GO

GO
CREATE PROCEDURE AddStudent
@full_name VARCHAR(150),
@email VARCHAR(150),
@phone VARCHAR(30),
@student_no VARCHAR(20),
@current_semester INT,
@gpa DECIMAL(3,2),
@language_level VARCHAR(30),
@cv VARCHAR(300),
@program_id INT
AS
BEGIN
BEGIN TRY
BEGIN TRANSACTION;

INSERT INTO Person (full_name, email, phone, account_status)
VALUES (@full_name, @email, @phone, 'Active');

DECLARE @new_person_id INT = SCOPE_IDENTITY();

INSERT INTO Student
(person_id, student_no, current_semester, gpa,
language_level, cv, program_id)
VALUES
(@new_person_id, @student_no, @current_semester, @gpa,
@language_level, @cv, @program_id);

COMMIT TRANSACTION;

SELECT @new_person_id AS NewPersonID;
PRINT 'STUDENT ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION;

PRINT 'ERROR ADDING STUDENT: ' + ERROR_MESSAGE();
END CATCH
END;
GO

GO
CREATE PROCEDURE AddGIUAcademic
@full_name VARCHAR(150),
@email VARCHAR(150),
@phone VARCHAR(30),
@academic_rank VARCHAR(50),
@dept_id INT
AS
BEGIN
BEGIN TRY
BEGIN TRANSACTION;

INSERT INTO Person (full_name, email, phone, account_status)
VALUES (@full_name, @email, @phone, 'Active');

DECLARE @new_person_id INT = SCOPE_IDENTITY();

INSERT INTO GIU_Academic (person_id, academic_rank, dept_id)
VALUES (@new_person_id, @academic_rank, @dept_id);

COMMIT TRANSACTION;

SELECT @new_person_id AS NewPersonID;
PRINT 'GIU ACADEMIC ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION;

PRINT 'ERROR ADDING GIU ACADEMIC: ' + ERROR_MESSAGE();
END CATCH
END;
GO

CREATE PROCEDURE AddPartnerProfessor
@full_name VARCHAR(150),
@email VARCHAR(150),
@phone VARCHAR(30),
@title VARCHAR(50),
@pdept_id INT
AS
BEGIN
BEGIN TRY
BEGIN TRANSACTION;

INSERT INTO Person (full_name, email, phone, account_status)
VALUES (@full_name, @email, @phone, 'Active');

DECLARE @new_person_id INT = SCOPE_IDENTITY();

INSERT INTO Partner_Professor (person_id, title, pdept_id)
VALUES (@new_person_id, @title, @pdept_id);

COMMIT TRANSACTION;

SELECT @new_person_id AS NewPersonID;
PRINT 'PARTNER PROFESSOR ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION;

PRINT 'ERROR ADDING PARTNER PROFESSOR: ' + ERROR_MESSAGE();
END CATCH
END;
GO

CREATE PROCEDURE AddCompanyRep
@full_name VARCHAR(150),
@email VARCHAR(150),
@phone VARCHAR(30),
@company_name VARCHAR(150),
@sector VARCHAR(100),
@position VARCHAR(100),
@location VARCHAR(100)
AS
BEGIN
BEGIN TRY
BEGIN TRANSACTION;

INSERT INTO Person (full_name, email, phone, account_status)
VALUES (@full_name, @email, @phone, 'Active');

DECLARE @new_person_id INT = SCOPE_IDENTITY();

INSERT INTO Company_Rep
(person_id, company_name, sector, position, location)
VALUES
(@new_person_id, @company_name, @sector, @position, @location);

COMMIT TRANSACTION;

SELECT @new_person_id AS NewPersonID;
PRINT 'COMPANY REPRESENTATIVE ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION;

PRINT 'ERROR ADDING COMPANY REPRESENTATIVE: ' + ERROR_MESSAGE();
END CATCH
END;
Go

CREATE PROCEDURE UpdatePersonContact
@person_id int, 
@email varchar(150),
@phone varchar(30)
AS 
BEGIN
BEGIN TRY
IF NOT EXISTS(SELECT * FROM Person WHERE person_id = @person_id)
PRINT 'id not found'
ELSE 
BEGIN
UPDATE Person
SET email = ISNULL(@email, email),
phone = ISNULL(@phone, phone)
WHERE person_id = @person_id;
PRINT 'UPDATED SUCCESSFULLY '
END
END TRY
BEGIN CATCH
PRINT 'ERROR UPDATING CONTACT FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO
GO
CREATE PROCEDURE UpdateAccountStatus
@person_id INT,
@account_status VARCHAR(20)
AS
BEGIN
BEGIN TRY
IF NOT EXISTS (SELECT 1 FROM Person WHERE person_id = @person_id)
PRINT 'Person not found'
ELSE IF @account_status IS NULL OR @account_status NOT IN ('Active', 'Inactive', 'Suspended')
PRINT 'Invalid account status. Allowed values: Active, Inactive, Suspended'
ELSE
BEGIN
UPDATE Person
SET account_status = @account_status
WHERE person_id = @person_id

PRINT 'Account status updated successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error updating account status: ' + ERROR_MESSAGE()
END CATCH
END
GO
GO

CREATE PROCEDURE RegisterTopicProvider
@person_id int
AS 
BEGIN 
BEGIN TRY
IF NOT EXISTS (SELECT 1 FROM GIU_Academic WHERE person_id = @person_id) AND NOT EXISTS (SELECT 1 FROM Partner_Professor WHERE person_id = @person_id) AND NOT EXISTS (SELECT 1 FROM Company_Rep WHERE person_id = @person_id)
PRINT 'id not found'
ELSE IF EXISTS (SELECT 1 FROM Topic_Provider WHERE person_id = @person_id)
PRINT 'This person is already a registered topic provider'
ELSE
BEGIN
INSERT INTO Topic_Provider (person_id)
VALUES (@person_id);
PRINT 'TOPIC PROVIDER REGISTERED SUCCESSFULLY';
END
END TRY
BEGIN CATCH
PRINT 'ERROR REGISTERING TOPIC PROVIDER FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

GO
CREATE PROCEDURE RegisterInterviewer
@person_id INT,
@role VARCHAR(100)
AS
BEGIN
BEGIN TRY
IF NOT EXISTS (SELECT 1 FROM Person WHERE person_id = @person_id)
PRINT 'Person not found'
ELSE IF NOT EXISTS (SELECT 1 FROM GIU_Academic     WHERE person_id = @person_id)
AND NOT EXISTS (SELECT 1 FROM Partner_Professor WHERE person_id = @person_id)
AND NOT EXISTS (SELECT 1 FROM Company_Rep       WHERE person_id = @person_id)
PRINT 'Only a GIU academic, partner professor or company representative can be an interviewer'
ELSE IF @role IS NULL OR LTRIM(RTRIM(@role)) = ''
PRINT 'Role is required'
ELSE IF EXISTS (SELECT 1 FROM Interviewer WHERE person_id = @person_id)
PRINT 'This person is already registered as an interviewer'
ELSE
BEGIN
INSERT INTO Interviewer (person_id, role)
VALUES (@person_id, @role)

DECLARE @new_interviewer_id INT = SCOPE_IDENTITY()

SELECT @new_interviewer_id AS NewInterviewerID
PRINT 'Interviewer registered successfully. Interviewer ID: ' + CAST(@new_interviewer_id AS VARCHAR(10))
END
END TRY
BEGIN CATCH
PRINT 'Error registering interviewer: ' + ERROR_MESSAGE()
END CATCH
END
GO

CREATE PROCEDURE AddFaculty
@name varchar(150),
@description varchar(500)
AS 
BEGIN 
BEGIN TRY
INSERT INTO Faculty (name, description)
VALUES (@name, @description);
DECLARE @new_faculty_id INT = SCOPE_IDENTITY();
SELECT @new_faculty_id AS NewFacultyID;
PRINT 'FACULTY ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING FACULTY FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE AddDepartment
@name varchar(150),
@description varchar(500), 
@faculty_id int
AS 
BEGIN 
BEGIN TRY
INSERT INTO Department (name, description, faculty_id)
VALUES (@name, @description, @faculty_id);
DECLARE @new_dept_id INT = SCOPE_IDENTITY();
SELECT @new_dept_id AS NewDeptID;
PRINT 'DEPARTMENT ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING DEPARTMENT FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE AddProgram
@name varchar(150),
@degree_level varchar(30), 
@total_credit_hours int, 
@description varchar(500), 
@dept_id int
AS 
BEGIN 
BEGIN TRY
INSERT INTO Program (name, degree_level, total_credit_hours, description, dept_id)
VALUES (@name, @degree_level, @total_credit_hours, @description, @dept_id);
DECLARE @new_program_id INT = SCOPE_IDENTITY();
SELECT @new_program_id AS NewProgramID;
PRINT 'PROGRAM ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING PROGRAM FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE ClassifyProgram
@program_id int, 
@field_id int
AS 
BEGIN
BEGIN TRY
INSERT INTO Program_Field (program_id, field_id)
VALUES (@program_id, @field_id);
PRINT 'PROGRAM CLASSIFIED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR CLASSIFYING PROGRAM FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE  AddCourse
@code varchar(20), 
@title varchar(150), 
@credit_hours int,
@level int, 
@program_id int
AS 
BEGIN
BEGIN TRY
INSERT INTO COURSE(code, title, credit_hours, level, program_id)
VALUES(@code, @title, @credit_hours, @level, @program_id);
DECLARE @new_course_id INT = SCOPE_IDENTITY();
SELECT @new_course_id AS NewCourseID;
PRINT 'COURSE ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING COURSE FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE  AddPrerequisite
@course_id int,
@prereq_course_id int
AS 
BEGIN 
BEGIN TRY
INSERT INTO Prerequisite (course_id, prereq_course_id)
VALUES (@course_id, @prereq_course_id);
PRINT 'PREREQUISITE ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING PREREQUISITE FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE AddField 
@name varchar(100), @description varchar(500)
AS
BEGIN
BEGIN TRY
INSERT INTO Field (name, description)
VALUES (@name, @description);
DECLARE @new_field_id INT = SCOPE_IDENTITY();
SELECT @new_field_id AS NewFieldID;
PRINT 'FIELD ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING FIELD FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE AddResearchArea
@name varchar(150), 
@description varchar(500),
@field_id int
AS
BEGIN
BEGIN TRY
INSERT INTO Research_Area (name, description, field_id)
VALUES (@name, @description, @field_id);
DECLARE @new_area_id INT = SCOPE_IDENTITY();
SELECT @new_area_id AS NewAreaID;
PRINT 'RESEARCH AREA ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING RESEARCH AREA FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE AddSkill
@name VARCHAR(100),
@category VARCHAR(50),
@description VARCHAR(500)
AS
BEGIN
BEGIN TRY
INSERT INTO Skill (name, category, description)
VALUES (@name, @category, @description);
DECLARE @new_skill_id INT = SCOPE_IDENTITY();
SELECT @new_skill_id AS NewSkillID;
PRINT 'SKILL ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING SKILL FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE AddPartnerUniversity
@name VARCHAR(150),
@country VARCHAR(60),
@city VARCHAR(60),
@description VARCHAR(500),
@partnership_status VARCHAR(30),
@contact_info VARCHAR(300)
AS
BEGIN
BEGIN TRY
BEGIN TRANSACTION;

INSERT INTO University (name, country, city, description)
VALUES (@name, @country, @city, @description);

DECLARE @new_uni_id INT = SCOPE_IDENTITY();

INSERT INTO Partner_University (uni_id, partnership_status, contact_info)
VALUES (@new_uni_id, @partnership_status, @contact_info);

COMMIT TRANSACTION;

SELECT @new_uni_id AS NewUniID;
PRINT 'PARTNER UNIVERSITY ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION;

PRINT 'ERROR ADDING PARTNER UNIVERSITY: ' + ERROR_MESSAGE();
END CATCH
END;
GO

CREATE PROCEDURE AddPartnerDepartment
@name varchar(150), 
@description varchar(500), 
@partner_uni_id int
AS
BEGIN
BEGIN TRY
INSERT INTO
Partner_Department (name, description, partner_uni_id)
VALUES (@name, @description, @partner_uni_id);
DECLARE @new_pdept_id INT = SCOPE_IDENTITY();
SELECT @new_pdept_id AS NewPartnerDeptID;
PRINT 'PARTNER DEPARTMENT ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING PARTNER DEPARTMENT FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

CREATE PROCEDURE AddPartnerProgram
@name VARCHAR(150),
@degree_level VARCHAR(30),
@description VARCHAR(500),
@pdept_id INT,
@field_id INT
AS
BEGIN
BEGIN TRY
BEGIN TRANSACTION;

INSERT INTO Partner_Program (name, degree_level, description, pdept_id)
VALUES (@name, @degree_level, @description, @pdept_id);

DECLARE @new_pprog_id INT = SCOPE_IDENTITY();

INSERT INTO Partner_Program_Field (pprog_id, field_id)
VALUES (@new_pprog_id, @field_id);

COMMIT TRANSACTION;

SELECT @new_pprog_id AS NewPartnerProgramID;
PRINT 'PARTNER PROGRAM ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION;

PRINT 'ERROR ADDING PARTNER PROGRAM: ' + ERROR_MESSAGE();
END CATCH
END;
GO

CREATE FUNCTION GetUserStatsByRole()
RETURNS TABLE
AS
RETURN
(
SELECT
'Student' AS Role,
COUNT(p.person_id) AS TotalPersons,
COALESCE(SUM(CASE WHEN p.account_status = 'Active' THEN 1 ELSE 0 END), 0) AS ActiveAccounts
FROM Person AS p
INNER JOIN Student AS s ON p.person_id = s.person_id

UNION ALL

SELECT
'GIU Academic',
COUNT(p.person_id),
COALESCE(SUM(CASE WHEN p.account_status = 'Active' THEN 1 ELSE 0 END), 0)
FROM Person AS p
INNER JOIN GIU_Academic AS ga ON p.person_id = ga.person_id

UNION ALL

SELECT
'Partner Professor',
COUNT(p.person_id),
COALESCE(SUM(CASE WHEN p.account_status = 'Active' THEN 1 ELSE 0 END), 0)
FROM Person AS p
INNER JOIN Partner_Professor AS pp ON p.person_id = pp.person_id

UNION ALL

SELECT
'Company Representative',
COUNT(p.person_id),
COALESCE(SUM(CASE WHEN p.account_status = 'Active' THEN 1 ELSE 0 END), 0)
FROM Person AS p
INNER JOIN Company_Rep AS cr ON p.person_id = cr.person_id
);
GO

CREATE PROCEDURE SendNotification
@recipient_id int,
@message varchar(500),
@category varchar(30),
@urgency varchar(20)
AS
BEGIN
BEGIN TRY
INSERT INTO Notification (message, timestamp, category, urgency, read_status, recipient_id)
VALUES (@message, GETDATE(), @category, @urgency, 0, @recipient_id);
PRINT 'NOTIFICATION SENT SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR SENDING NOTIFICATION FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

GO
CREATE PROC CreateMobilityAgreement
@title VARCHAR(200),
@scope VARCHAR(500),
@start_date DATE,
@end_date DATE,
@partner_uni_id INT,
@coordinator_id INT,
@exchange_terms VARCHAR(500),
@double_degree_terms VARCHAR(500),
@seat_quota INT,
@tuition_arrangement VARCHAR(300)
AS
BEGIN TRY
DECLARE @new_agreement_id INT

IF NOT EXISTS (SELECT 1 FROM Partner_University WHERE uni_id = @partner_uni_id)
PRINT 'Partner university not found'
ELSE IF NOT EXISTS (SELECT 1 FROM GIU_Academic WHERE person_id = @coordinator_id)
PRINT 'Coordinator not found'
ELSE IF @title IS NULL OR @start_date IS NULL OR @end_date IS NULL
PRINT 'Title, start date and end date are required'
ELSE IF @end_date < @start_date
PRINT 'End date cannot be before start date'
ELSE IF @seat_quota IS NULL OR @seat_quota <= 0
PRINT 'Seat quota must be greater than zero'
ELSE
BEGIN
BEGIN TRANSACTION

INSERT INTO Cooperation_Agreement (title, scope, start_date, end_date, status, partner_uni_id, coordinator_id)
VALUES (@title, @scope, @start_date, @end_date, 'Active', @partner_uni_id, @coordinator_id)

SET @new_agreement_id = SCOPE_IDENTITY()

INSERT INTO Mobility_Agreement (agreement_id, exchange_terms, double_degree_terms, seat_quota, tuition_arrangement)
VALUES (@new_agreement_id, @exchange_terms, @double_degree_terms, @seat_quota, @tuition_arrangement)

COMMIT TRANSACTION

PRINT 'Mobility agreement created successfully. ID: ' + CAST(@new_agreement_id AS VARCHAR(20))
SELECT @new_agreement_id AS agreement_id
END
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
PRINT 'Error creating mobility agreement: ' + ERROR_MESSAGE()
END CATCH
GO

CREATE PROC CreateResearchAgreement
@title VARCHAR(200),
@scope VARCHAR(500),
@start_date DATE,
@end_date DATE,
@partner_uni_id INT,
@coordinator_id INT,
@ip_terms VARCHAR(500),
@funding_framework VARCHAR(300)
AS
BEGIN TRY
DECLARE @new_agreement_id INT

IF NOT EXISTS (SELECT 1 FROM Partner_University WHERE uni_id = @partner_uni_id)
PRINT 'Partner university not found'
ELSE IF NOT EXISTS (SELECT 1 FROM GIU_Academic WHERE person_id = @coordinator_id)
PRINT 'Coordinator not found'
ELSE IF @title IS NULL OR @start_date IS NULL OR @end_date IS NULL
PRINT 'Title, start date and end date are required'
ELSE IF @end_date < @start_date
PRINT 'End date cannot be before start date'
ELSE
BEGIN
BEGIN TRANSACTION

INSERT INTO Cooperation_Agreement (title, scope, start_date, end_date, status, partner_uni_id, coordinator_id)
VALUES (@title, @scope, @start_date, @end_date, 'Active', @partner_uni_id, @coordinator_id)

SET @new_agreement_id = SCOPE_IDENTITY()

INSERT INTO Research_Agreement (agreement_id, ip_terms, funding_framework)
VALUES (@new_agreement_id, @ip_terms, @funding_framework)

COMMIT TRANSACTION

PRINT 'Research agreement created successfully. ID: ' + CAST(@new_agreement_id AS VARCHAR(20))
SELECT @new_agreement_id AS agreement_id
END
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
PRINT 'Error creating research agreement: ' + ERROR_MESSAGE()
END CATCH
GO


CREATE PROCEDURE CreateGeneralMoU
@title VARCHAR(200),
@scope VARCHAR(500),
@start_date DATE,
@end_date DATE,
@partner_uni_id INT,
@coordinator_id INT,
@intent VARCHAR(500),
@collab_scope VARCHAR(500),
@renewal_terms VARCHAR(300)
AS
BEGIN
BEGIN TRY
BEGIN TRANSACTION;

INSERT INTO Cooperation_Agreement
(title, scope, start_date, end_date, status, partner_uni_id, coordinator_id)
VALUES
(@title, @scope, @start_date, @end_date, 'Active',
@partner_uni_id, @coordinator_id);

DECLARE @new_agreement_id INT = SCOPE_IDENTITY();

INSERT INTO General_MoU (agreement_id, intent, collab_scope, renewal_terms)
VALUES (@new_agreement_id, @intent, @collab_scope, @renewal_terms);

COMMIT TRANSACTION;

SELECT @new_agreement_id AS NewAgreementID;
PRINT 'GENERAL MOU CREATED SUCCESSFULLY';
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0
ROLLBACK TRANSACTION;

PRINT 'ERROR CREATING GENERAL MOU: ' + ERROR_MESSAGE();
END CATCH
END;
GO

CREATE PROCEDURE AddAgreementProgram
@agreement_id int,
@program_id int
AS
BEGIN
BEGIN TRY 
INSERT INTO Mob_Agr_Program (agreement_id, program_id)
VALUES (@agreement_id, @program_id);
PRINT 'AGREEMENT PROGRAM ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING AGREEMENT PROGRAM FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;
GO

--adding an eligible semester to a mobility agreement- multivalued 
GO
CREATE PROCEDURE AddAgreementSemester
@agreement_id int, @semester varchar(30)
AS
BEGIN
BEGIN TRY
INSERT INTO Mob_Agr_Semester (agreement_id,semester) VALUES (@agreement_id, @semester);
PRINT 'AGREEMENT SEMESTER ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING AGREEMENT SEMESTER FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;

--adding a covered research area to a research agreement
GO
CREATE PROCEDURE AddAgreementResearchArea
@agreement_id int, @area_id int
AS
BEGIN
BEGIN TRY 
INSERT INTO Res_Agr_Area (agreement_id, area_id)
VALUES (@agreement_id, @area_id);
PRINT 'AGREEMENT RESEARCH AREA ADDED SUCCESSFULLY';
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING AGREEMENT RESEARCH AREA FAILED: ' + ERROR_MESSAGE();
END CATCH 
END;

--update the status of a cooperation agreement, @rowcount = 0 no changes from the previous call, if needed because updates with duplicate ids arent caught by sql like insert
GO
CREATE PROCEDURE UpdateAgreementStatus
@agreement_id int, @status varchar(30)
AS
BEGIN
BEGIN TRY
IF @status IS NULL OR @status NOT IN ('Active', 'Expired', 'Terminated')
PRINT 'Invalid status. Allowed values: Active, Expired, Terminated';
ELSE
BEGIN
UPDATE Cooperation_Agreement
SET status = @status
WHERE agreement_id = @agreement_id;

IF @@ROWCOUNT = 0
PRINT 'NO MATCHING AGREEMENT FOUND';
ELSE
PRINT 'AGREEMENT STATUS UPDATED SUCCESSFULLY';
END
END TRY
BEGIN CATCH
PRINT 'ERROR UPDATING AGREEMENT STATUS FAILED: ' + ERROR_MESSAGE();
END CATCH
END;

--view agreements that expire within a couple of days
GO
CREATE FUNCTION GetExpiringAgreements(@days_ahead INT)
RETURNS TABLE
AS
RETURN
(
SELECT
CA.agreement_id,
CA.title AS agreement,
U.name AS partner_university,
CASE
WHEN MA.agreement_id IS NOT NULL THEN 'Mobility'
WHEN RA.agreement_id IS NOT NULL THEN 'Research'
WHEN GM.agreement_id IS NOT NULL THEN 'General MoU'
END AS agreement_type,
CA.end_date,
DATEDIFF(DAY, CAST(GETDATE() AS DATE), CA.end_date) AS days_remaining
FROM Cooperation_Agreement AS CA
INNER JOIN University AS U
ON U.uni_id = CA.partner_uni_id
LEFT JOIN Mobility_Agreement AS MA
ON MA.agreement_id = CA.agreement_id
LEFT JOIN Research_Agreement AS RA
ON RA.agreement_id = CA.agreement_id
LEFT JOIN General_MoU AS GM
ON GM.agreement_id = CA.agreement_id
WHERE CA.end_date >= CAST(GETDATE() AS DATE)
AND CA.end_date <= DATEADD(DAY, @days_ahead, CAST(GETDATE() AS DATE))
);

--view the complete cooperation history with a partner university
Go
CREATE FUNCTION ViewPartnerHistory (@partner_uni_id INT)
RETURNS TABLE AS RETURN
(
SELECT CA.agreement_id, 'Agreement' AS record_type, CA.agreement_id AS record_id, CA.title,
CA.start_date, CA.end_date, CA.status
FROM Cooperation_Agreement CA
WHERE CA.partner_uni_id = @partner_uni_id

UNION ALL

SELECT CA.agreement_id, 'Opportunity', O.opp_id, O.title,
O.app_open_date, O.app_close_date, O.status
FROM Cooperation_Agreement CA
INNER JOIN Opportunity O ON O.agreement_id = CA.agreement_id
WHERE CA.partner_uni_id = @partner_uni_id

UNION ALL

SELECT CA.agreement_id, 'Professor Visit', PV.visit_id, PV.purpose,
PV.start_date, PV.end_date, PV.status
FROM Cooperation_Agreement CA
INNER JOIN Professor_Visit PV ON PV.agreement_id = CA.agreement_id
WHERE CA.partner_uni_id = @partner_uni_id

UNION ALL

SELECT CA.agreement_id, 'Research Project', RP.project_id, RP.title,
RP.start_date, RP.end_date, RP.status
FROM Cooperation_Agreement CA
INNER JOIN Research_Project RP ON RP.res_agreement_id = CA.agreement_id
WHERE CA.partner_uni_id = @partner_uni_id
)

--check how many seats of a mobility agreement are already used by accepted students - application to opportunity to agreement
GO
CREATE FUNCTION GetAgreementSeatUsage (@agreement_id INT)
RETURNS DECIMAL(5,2)
AS
BEGIN
DECLARE @quota INT
DECLARE @used INT
DECLARE @percentage DECIMAL(5,2)

SELECT @quota = seat_quota
FROM Mobility_Agreement
WHERE agreement_id = @agreement_id

SELECT @used = COUNT(*)
FROM Application A
INNER JOIN Opportunity O ON O.opp_id = A.opp_id
INNER JOIN Mobility_Program MP ON MP.opp_id = O.opp_id
WHERE O.agreement_id = @agreement_id
AND A.status = 'Accepted'

IF @quota IS NULL OR @quota = 0
SET @percentage = 0
ELSE
SET @percentage = (@used * 100.0) / @quota

RETURN @percentage
END
GO

--schedule a visit by a partner professor to a GIU faculty
Go
CREATE PROC ScheduleProfessorVisit
@partner_prof_id int, @host_faculty_id int, @coordinator_id int, @agreement_id int, @start_date date, @end_date date, @purpose varchar(300), @travel_arr varchar(300), @accommodation_arr varchar(300)
AS
BEGIN TRY
IF @end_date < @start_date
PRINT 'End date cannot be before start date'
ELSE IF NOT EXISTS (SELECT * FROM Cooperation_Agreement WHERE agreement_id = @agreement_id)
PRINT 'Agreement not found'
ELSE IF NOT EXISTS (SELECT * FROM Partner_Professor WHERE person_id = @partner_prof_id)
PRINT 'Partner professor not found'
ELSE IF NOT EXISTS (SELECT * FROM Cooperation_Agreement CA
INNER JOIN Partner_Department PD ON PD.partner_uni_id = CA.partner_uni_id
INNER JOIN Partner_Professor PP ON PP.pdept_id = PD.pdept_id
WHERE CA.agreement_id = @agreement_id AND PP.person_id = @partner_prof_id)
PRINT 'The professor does not belong to the partner university of this agreement'
ELSE IF NOT EXISTS (SELECT * FROM Cooperation_Agreement WHERE agreement_id = @agreement_id AND coordinator_id = @coordinator_id)
PRINT 'The coordinator is not the coordinator of this agreement'
ELSE
BEGIN
INSERT INTO Professor_Visit(start_date, end_date, purpose, travel_arr, accommodation_arr, status, partner_prof_id, host_faculty_id, coordinator_id, agreement_id)
VALUES(@start_date, @end_date, @purpose, @travel_arr, @accommodation_arr, 'Scheduled', @partner_prof_id, @host_faculty_id, @coordinator_id, @agreement_id)

PRINT 'PROFESSOR VISIT SCHEDULED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR SCHEDULING PROFESSOR VISIT FAILED: ' + ERROR_MESSAGE()
END CATCH

--add an activity to a visit’s agenda (the sequence number is assigned automatically)
Go
CREATE PROC AddAgendaItem
@visit_id int, @activity_type varchar(30), @title varchar(200), @date_time datetime, @location varchar(100), @audience varchar(100)
AS
BEGIN TRY
DECLARE @seq_no INT

SELECT @seq_no = ISNULL(MAX(seq_no), 0) + 1
FROM Agenda_Item
WHERE visit_id = @visit_id

INSERT INTO Agenda_Item(visit_id, seq_no, activity_type, title, date_time, location, audience)
VALUES(@visit_id, @seq_no, @activity_type, @title, @date_time, @location, @audience)

PRINT 'AGENDA ITEM ADDED SUCCESSFULLY. SEQ NO: ' + CAST(@seq_no AS VARCHAR(10))
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING AGENDA ITEM FAILED: ' + ERROR_MESSAGE()
END CATCH

--LOOK OVER-UNSURE WHAT TO ADD IN THE MESSAGE
Go
CREATE PROC NotifyVisitAgenda
@visit_id INT
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Professor_Visit WHERE visit_id = @visit_id)
PRINT 'Visit not found'
ELSE
BEGIN
DECLARE @prof_id INT
DECLARE @coord_id INT
DECLARE @count INT
DECLARE @message VARCHAR(500)

SELECT @prof_id = partner_prof_id, @coord_id = coordinator_id
FROM Professor_Visit
WHERE visit_id = @visit_id

SELECT @count = COUNT(*)
FROM Agenda_Item
WHERE visit_id = @visit_id

SET @message = 'The agenda for visit ' + CAST(@visit_id AS VARCHAR(10)) + ' is ready. It has ' + CAST(@count AS VARCHAR(10)) + ' activities.'

INSERT INTO Notification(message, timestamp, category, urgency, read_status, recipient_id)
VALUES(@message, GETDATE(), 'Visit Agenda', 'Normal', 0, @prof_id)

INSERT INTO Notification(message, timestamp, category, urgency, read_status, recipient_id)
VALUES(@message, GETDATE(), 'Visit Agenda', 'Normal', 0, @coord_id)

PRINT 'VISIT AGENDA SENT TO THE PROFESSOR AND THE COORDINATOR'
END
END TRY
BEGIN CATCH
PRINT 'ERROR SENDING VISIT AGENDA FAILED: ' + ERROR_MESSAGE()
END CATCH

--update the status of a professor visit
Go
CREATE PROC UpdateVisitStatus
@visit_id INT, @status VARCHAR(30)
AS
BEGIN TRY
IF @status IS NULL
PRINT 'STATUS CANNOT BE NULL'
ELSE
BEGIN
UPDATE Professor_Visit
SET status = @status
WHERE visit_id = @visit_id

IF @@ROWCOUNT = 0
PRINT 'NO MATCHING VISIT FOUND'
ELSE
PRINT 'VISIT STATUS UPDATED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR UPDATING VISIT STATUS FAILED: ' + ERROR_MESSAGE()
END CATCH

--close a completed visit with its follow-up report
Go
CREATE PROC CompleteProfessorVisit
@visit_id INT, @follow_up_report VARCHAR(1000)
AS
BEGIN TRY
UPDATE Professor_Visit
SET status = 'Completed', follow_up_report = @follow_up_report
WHERE visit_id = @visit_id

IF @@ROWCOUNT = 0
PRINT 'NO MATCHING VISIT FOUND'
ELSE
PRINT 'PROFESSOR VISIT COMPLETED SUCCESSFULLY'
END TRY
BEGIN CATCH
PRINT 'ERROR COMPLETING PROFESSOR VISIT FAILED: ' + ERROR_MESSAGE()
END CATCH

--record an outcome of a professor visit
Go
CREATE PROC AddVisitOutcome
@visit_id INT, @outcome VARCHAR(200)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Professor_Visit WHERE visit_id = @visit_id)
PRINT 'Visit not found'
ELSE IF EXISTS (SELECT * FROM Visit_Outcome WHERE visit_id = @visit_id AND outcome = @outcome)
PRINT 'This outcome is already recorded for this visit'
ELSE
BEGIN
INSERT INTO Visit_Outcome(visit_id, outcome) VALUES(@visit_id, @outcome)

PRINT 'VISIT OUTCOME ADDED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING VISIT OUTCOME FAILED: ' + ERROR_MESSAGE()
END CATCH

--view all visits planned within a date range--kept completed visits 'Planned'
Go
CREATE FUNCTION ViewVisitsInPeriod
(@start_date DATE, @end_date DATE)
RETURNS TABLE
AS
RETURN
(
SELECT PV.visit_id, P.full_name AS professor, U.name AS university,
F.name AS host_faculty, PV.start_date, PV.end_date, PV.status,
COUNT(AI.seq_no) AS number_of_agenda_items
FROM Professor_Visit PV
INNER JOIN Partner_Professor PP ON PP.person_id = PV.partner_prof_id
INNER JOIN Person P ON P.person_id = PP.person_id
INNER JOIN Partner_Department PD ON PD.pdept_id = PP.pdept_id
INNER JOIN University U ON U.uni_id = PD.partner_uni_id
INNER JOIN Faculty F ON F.faculty_id = PV.host_faculty_id
LEFT JOIN Agenda_Item AI ON AI.visit_id = PV.visit_id
WHERE PV.start_date >= @start_date AND PV.end_date <= @end_date
GROUP BY PV.visit_id, P.full_name, U.name, F.name, PV.start_date, PV.end_date, PV.status
)

--view a dashboard summary of a faculty
Go
CREATE FUNCTION GetFacultyDashboard (@faculty_id INT)
RETURNS TABLE AS RETURN
(
SELECT
(SELECT COUNT(*)
FROM Student S
INNER JOIN Program P ON P.program_id = S.program_id
INNER JOIN Department D ON D.dept_id = P.dept_id
WHERE D.faculty_id = @faculty_id) AS number_of_students,

(SELECT COUNT(*)
FROM Application A
INNER JOIN Student S ON S.person_id = A.student_id
INNER JOIN Program P ON P.program_id = S.program_id
INNER JOIN Department D ON D.dept_id = P.dept_id
WHERE D.faculty_id = @faculty_id) AS number_of_applications,

(SELECT COUNT(*)
FROM Application A
INNER JOIN Student S ON S.person_id = A.student_id
INNER JOIN Program P ON P.program_id = S.program_id
INNER JOIN Department D ON D.dept_id = P.dept_id
WHERE D.faculty_id = @faculty_id
AND A.status = 'Accepted') AS accepted_applications,

(SELECT COUNT(*)
FROM Participation PT
INNER JOIN Application A ON A.app_id = PT.app_id
INNER JOIN Student S ON S.person_id = A.student_id
INNER JOIN Program P ON P.program_id = S.program_id
INNER JOIN Department D ON D.dept_id = P.dept_id
WHERE D.faculty_id = @faculty_id
AND PT.status IN ('Active', 'Ongoing', 'Planned')) AS active_participations,

(SELECT COUNT(*)
FROM Professor_Visit PV
WHERE PV.host_faculty_id = @faculty_id) AS professor_visits,

(SELECT COUNT(DISTINCT GP.project_id)
FROM GIU_Participates GP
INNER JOIN GIU_Academic GA ON GA.person_id = GP.academic_id
INNER JOIN Department D ON D.dept_id = GA.dept_id
WHERE D.faculty_id = @faculty_id) AS research_projects --couldnt go from research so went through the participants
)

--view a university-level dashboard of all partner universities, only said active in agreements
Go
CREATE FUNCTION GetPartnerDashboard ()
RETURNS TABLE AS RETURN
(
SELECT U.uni_id, U.name AS partner_university,

(SELECT COUNT(*)
FROM Cooperation_Agreement CA
WHERE CA.partner_uni_id = PU.uni_id
AND CA.status = 'Active') AS active_agreements,

(SELECT COUNT(*)
FROM Opportunity O
INNER JOIN Cooperation_Agreement CA ON CA.agreement_id = O.agreement_id
WHERE CA.partner_uni_id = PU.uni_id) AS opportunities,

(SELECT COUNT(DISTINCT A.student_id)
FROM Application A
INNER JOIN Opportunity O ON O.opp_id = A.opp_id
INNER JOIN Cooperation_Agreement CA ON CA.agreement_id = O.agreement_id
WHERE CA.partner_uni_id = PU.uni_id
AND A.status = 'Accepted') AS accepted_students,

(SELECT COUNT(*)
FROM Professor_Visit PV
INNER JOIN Cooperation_Agreement CA ON CA.agreement_id = PV.agreement_id
WHERE CA.partner_uni_id = PU.uni_id) AS visits,

(SELECT COUNT(*)
FROM Research_Project RP
INNER JOIN Cooperation_Agreement CA ON CA.agreement_id = RP.res_agreement_id
WHERE CA.partner_uni_id = PU.uni_id) AS research_projects

FROM Partner_University PU
INNER JOIN University U ON U.uni_id = PU.uni_id
)

--view the top partner universities by number of accepted students
Go
CREATE FUNCTION GetTopPartners (@top_n INT)
RETURNS TABLE AS RETURN
(
SELECT TOP (@top_n) U.uni_id, U.name AS partner_university,
COUNT(DISTINCT A.student_id) AS accepted_students
FROM Partner_University PU
INNER JOIN University U ON U.uni_id = PU.uni_id
LEFT JOIN Cooperation_Agreement CA ON CA.partner_uni_id = PU.uni_id
LEFT JOIN Opportunity O ON O.agreement_id = CA.agreement_id
LEFT JOIN Application A ON A.opp_id = O.opp_id AND A.status = 'Accepted' --preventing null
GROUP BY U.uni_id, U.name
ORDER BY accepted_students DESC
)

--rank partner universities by cooperation activity
Go
CREATE FUNCTION RankPartnersByActivity ()
RETURNS TABLE AS RETURN
(
SELECT uni_id, partner_university, total_activities,
RANK() OVER (ORDER BY total_activities DESC) AS activity_rank --total activities = agreements + opportunities + professor visits + research projects
FROM
(
SELECT U.uni_id, U.name AS partner_university,

(SELECT COUNT(*)
FROM Cooperation_Agreement CA
WHERE CA.partner_uni_id = PU.uni_id)

+ (SELECT COUNT(*)
FROM Opportunity O
INNER JOIN Cooperation_Agreement CA ON CA.agreement_id = O.agreement_id
WHERE CA.partner_uni_id = PU.uni_id)

+ (SELECT COUNT(*)
FROM Professor_Visit PV
INNER JOIN Cooperation_Agreement CA ON CA.agreement_id = PV.agreement_id
WHERE CA.partner_uni_id = PU.uni_id)

+ (SELECT COUNT(*)
FROM Research_Project RP
INNER JOIN Cooperation_Agreement CA ON CA.agreement_id = RP.res_agreement_id
WHERE CA.partner_uni_id = PU.uni_id) AS total_activities

FROM Partner_University PU
INNER JOIN University U ON U.uni_id = PU.uni_id
) AS activity
)

--view how the number of outgoing students changes from year to year
GO
CREATE FUNCTION GetMobilityTrend()
RETURNS TABLE
AS
RETURN
(
SELECT
yearly.mobility_year,
yearly.number_of_mobilities,
yearly.number_of_mobilities
- LAG(yearly.number_of_mobilities) OVER (ORDER BY yearly.mobility_year) AS change_from_previous_year
FROM
(
SELECT YEAR(P.start_date) AS mobility_year,
COUNT(M.part_id) AS number_of_mobilities
FROM Mobility AS M
INNER JOIN Participation AS P ON P.part_id = M.part_id
INNER JOIN Application AS A ON A.app_id = P.app_id
INNER JOIN Mobility_Program AS MP ON MP.opp_id = A.opp_id
INNER JOIN GIU AS G ON G.uni_id = MP.sending_uni_id
WHERE P.start_date IS NOT NULL
GROUP BY YEAR(P.start_date)
) AS yearly
)
GO

--create a short program (workshop, summer or winter school) hosted by GIU or a partner university
Go
CREATE PROC CreateShortProgram @title VARCHAR(200), @description VARCHAR(1000), @app_open_date DATE, @app_close_date DATE, @capacity INT, @location_mode VARCHAR(30),
@agreement_id INT, @duration VARCHAR(50), @location VARCHAR(100), @hosting_arrangements VARCHAR(300),@host_uni_id INT
AS
BEGIN TRY
BEGIN TRANSACTION --so either both fail or both succeed
DECLARE @opp_id INT

INSERT INTO Opportunity(title, description, type, status, app_open_date, app_close_date, capacity, location_mode, agreement_id)
VALUES(@title, @description, 'Short Program', 'Open', @app_open_date, @app_close_date, @capacity, @location_mode, @agreement_id)

SET @opp_id = SCOPE_IDENTITY()

INSERT INTO Short_Program(opp_id, duration, location, hosting_arrangements, host_uni_id)
VALUES(@opp_id, @duration, @location, @hosting_arrangements, @host_uni_id)

COMMIT TRANSACTION
PRINT 'SHORT PROGRAM CREATED SUCCESSFULLY. OPP ID: ' + CAST(@opp_id AS VARCHAR(10))
END TRY
BEGIN CATCh
ROLLBACK TRANSACTION
PRINT 'ERROR CREATING SHORT PROGRAM FAILED: ' + ERROR_MESSAGE()
END CATCH


--create a mobility program (exchange or double degree) with a sending and a host university
Go
CREATE PROC CreateMobilityProgram @title VARCHAR(200), @description VARCHAR(1000), @app_open_date DATE, @app_close_date DATE, @capacity INT, @location_mode VARCHAR(30),
@agreement_id INT, @mobility_type VARCHAR(50), @duration VARCHAR(50), @sending_uni_id INT, @host_uni_id INT
AS
BEGIN TRY
BEGIN TRANSACTION
DECLARE @opp_id INT

INSERT INTO Opportunity(title, description, type, status, app_open_date, app_close_date, capacity, location_mode, agreement_id)
VALUES(@title, @description, 'Mobility Program', 'Open', @app_open_date, @app_close_date, @capacity, @location_mode, @agreement_id)

SET @opp_id = SCOPE_IDENTITY()

INSERT INTO Mobility_Program(opp_id, mobility_type, duration, sending_uni_id, host_uni_id)
VALUES(@opp_id, @mobility_type, @duration, @sending_uni_id, @host_uni_id)

COMMIT TRANSACTION
PRINT 'MOBILITY PROGRAM CREATED SUCCESSFULLY. OPP ID: ' + CAST(@opp_id AS VARCHAR(10))
END TRY
BEGIN CATCH
ROLLBACK TRANSACTION
PRINT 'ERROR CREATING MOBILITY PROGRAM FAILED: ' + ERROR_MESSAGE()
END CATCH

--classify an opportunity under an academic field
Go
CREATE PROC AddOpportunityField @opp_id INT, @field_id INT
AS
BEGIN TRY
INSERT INTO Opp_Field(opp_id, field_id) VALUES(@opp_id, @field_id)

PRINT 'FIELD ADDED TO OPPORTUNITY SUCCESSFULLY'
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING FIELD TO OPPORTUNITY FAILED: ' + ERROR_MESSAGE()
END CATCH

--add an eligible program to an opportunity
Go
CREATE PROC AddEligibleProgram @opp_id INT, @program_id INT
AS
BEGIN TRY
INSERT INTO Opp_Eligible_Program(opp_id, program_id) VALUES(@opp_id, @program_id)

PRINT 'ELIGIBLE PROGRAM ADDED TO OPPORTUNITY SUCCESSFULLY'
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING ELIGIBLE PROGRAM FAILED: ' + ERROR_MESSAGE()
END CATCH

--add a prerequisite course to an opportunity
Go
CREATE PROC AddOpportunityPrerequisite @opp_id INT, @course_id INT
AS
BEGIN TRY
INSERT INTO Opp_Prereq_Course(opp_id, course_id) VALUES(@opp_id, @course_id)

PRINT 'PREREQUISITE COURSE ADDED TO OPPORTUNITY SUCCESSFULLY'
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING PREREQUISITE COURSE FAILED: ' + ERROR_MESSAGE()
END CATCH

--add a required skill to an opportunity
Go
CREATE PROC AddRequiredSkill @opp_id INT, @skill_id INT
AS
BEGIN TRY
INSERT INTO Opp_Skill(opp_id, skill_id) VALUES(@opp_id, @skill_id)

PRINT 'REQUIRED SKILL ADDED TO OPPORTUNITY SUCCESSFULLY'
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING REQUIRED SKILL FAILED: ' + ERROR_MESSAGE()
END CATCH

--add a language requirement to an opportunity
Go
CREATE PROC AddLanguageRequirement @opp_id INT, @language_req VARCHAR(50)
AS
BEGIN TRY
INSERT INTO Opp_Language_Req(opp_id, language_req) VALUES(@opp_id, @language_req)

PRINT 'LANGUAGE REQUIREMENT ADDED TO OPPORTUNITY SUCCESSFULLY'
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING LANGUAGE REQUIREMENT FAILED: ' + ERROR_MESSAGE()
END CATCH

--add a relevant date (e.g., arrival or start date) to an opportunity
Go
CREATE PROC AddRelevantDate @opp_id INT, @relevant_date DATE
AS
BEGIN TRY
INSERT INTO Opp_Relevant_Date(opp_id, relevant_date) VALUES(@opp_id, @relevant_date)

PRINT 'RELEVANT DATE ADDED TO OPPORTUNITY SUCCESSFULLY'
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING RELEVANT DATE FAILED: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE PROC UpdateOpportunityStatus
@opp_id INT,
@status VARCHAR(30)
AS
BEGIN TRY
IF NOT EXISTS (SELECT 1 FROM Opportunity WHERE opp_id = @opp_id)
PRINT 'Opportunity not found'
ELSE IF @status IS NULL OR @status NOT IN ('Open', 'Closed', 'Cancelled')
PRINT 'Invalid status. Allowed values: Open, Closed, Cancelled'
ELSE
BEGIN
UPDATE Opportunity
SET status = @status
WHERE opp_id = @opp_id

PRINT 'Opportunity status updated successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error updating opportunity status: ' + ERROR_MESSAGE()
END CATCH
GO

GO
CREATE FUNCTION ViewOpportunityApplications (@opp_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT A.app_id AS ApplicationID, P.full_name AS Name, PR.name AS Program, S.gpa AS GPA, A.app_date AS ApplicationDate, A.status AS Status, COUNT(AD.doc_type) AS NumberOfDocuments
FROM Application A
INNER JOIN Student S ON S.person_id = A.student_id
INNER JOIN Person P ON P.person_id = S.person_id
INNER JOIN Program PR ON PR.program_id = S.program_id
LEFT JOIN Application_Document AD ON AD.app_id = A.app_id
WHERE A.opp_id = @opp_id
GROUP BY A.app_id, P.full_name, PR.program_id, PR.name, S.gpa, A.app_date, A.status
)

GO
CREATE PROC ScheduleInterview
@app_id INT,
@date date,
@time time,
@location_mode varchar(30)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Application WHERE app_id = @app_id)
PRINT 'Application not found'
ELSE 
BEGIN 
DECLARE @new_interviewid INT
INSERT INTO Interview(app_id, date, time, location_mode)
VALUES(@app_id, @date, @time, @location_mode)
SET @new_interviewid = SCOPE_IDENTITY()
PRINT 'Interview scheduled, ID: ' + CAST(@new_interviewid AS VARCHAR(10))
END
END TRY
BEGIN CATCH
PRINT 'ERROR SCHEDULING INTERVIEW FAILED: ' + ERROR_MESSAGE()
END CATCH

Go
CREATE PROC AssignInterviewer
@interview_id INT, 
@interviewer_id INT
AS
BEGIN TRY
IF NOT EXISTS(SELECT * FROM Interview WHERE interview_id = @interview_id)
PRINT 'Interview not found'
ELSE IF NOT EXISTS(SELECT * FROM Interviewer WHERE interviewer_id = @interviewer_id)
PRINT 'Interviewer not found'
ELSE
BEGIN 
INSERT INTO Conducts_Interview(interviewer_id, interview_id)
VALUES(@interviewer_id, @interview_id)
PRINT 'Interview assigned: ' + CAST(@interview_id AS VARCHAR(10)) + ' Interviewer assigned: ' + CAST(@interviewer_id AS VARCHAR(10))
END
END TRY
BEGIN CATCH
PRINT 'ERROR ASSIGNING INTERVIEWER FAILED: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE PROC NotifyApplicationStatus
@app_id INT
AS
BEGIN TRY
DECLARE @student_id INT, @status VARCHAR(50), @title VARCHAR(200), @msg VARCHAR(500)

SELECT @student_id = A.student_id, @status = A.status, @title = O.title
FROM Application A
INNER JOIN Opportunity O ON O.opp_id = A.opp_id
WHERE A.app_id = @app_id

IF @student_id IS NULL
PRINT 'Application not found'
ELSE
BEGIN
SET @msg = 'Your application #' + CAST(@app_id AS VARCHAR(10)) + ' for "' + @title
+ '" is now ' + ISNULL(@status, 'Pending') + '.'

INSERT INTO Notification (message, [timestamp], category, urgency, read_status, recipient_id)
VALUES (@msg, GETDATE(), 'Status Change',
CASE WHEN @status = 'Accepted' THEN 'High' ELSE 'Normal' END,
0, @student_id)

SELECT @msg AS notification_message
PRINT 'Student notified successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error notifying student: ' + ERROR_MESSAGE()
END CATCH
GO

CREATE PROC DecideApplication
@app_id INT,
@status VARCHAR(20)
AS
BEGIN TRY
DECLARE @opp_id INT, @student_id INT, @current_status VARCHAR(50)
DECLARE @capacity INT, @accepted_count INT

SELECT @opp_id = opp_id, @student_id = student_id, @current_status = status
FROM Application
WHERE app_id = @app_id

IF NOT EXISTS (SELECT 1 FROM Application WHERE app_id = @app_id)
    PRINT 'Application not found'
ELSE IF @status IS NULL OR @status NOT IN ('Accepted', 'Rejected')
    PRINT 'Invalid status. Allowed values: Accepted, Rejected'
ELSE IF @current_status = 'Withdrawn'
    PRINT 'Cannot decide a withdrawn application'
ELSE IF @status = 'Rejected'
BEGIN
    UPDATE Application
    SET status = @status,
        decision_date = CAST(GETDATE() AS DATE)
    WHERE app_id = @app_id

    PRINT 'Application rejected'
    EXEC NotifyApplicationStatus @app_id
END
ELSE
BEGIN
    -- status = 'Accepted'
    SELECT @capacity = capacity FROM Opportunity WHERE opp_id = @opp_id

    SELECT @accepted_count = COUNT(*)
    FROM Application
    WHERE opp_id = @opp_id AND status = 'Accepted' AND app_id <> @app_id

    IF @accepted_count >= @capacity
        PRINT 'Capacity reached, cannot accept application'
    ELSE IF EXISTS (SELECT 1 FROM Thesis_Topic WHERE opp_id = @opp_id)
        AND EXISTS (SELECT 1
                    FROM Application A
                    INNER JOIN Thesis_Topic TT ON TT.opp_id = A.opp_id
                    WHERE A.student_id = @student_id
                        AND A.status = 'Accepted'
                        AND A.app_id <> @app_id)
        PRINT 'Cannot accept application, student already holds an accepted thesis'
    ELSE
    BEGIN
        UPDATE Application
        SET status = @status,
            decision_date = CAST(GETDATE() AS DATE)
        WHERE app_id = @app_id

        PRINT 'Application accepted'
        EXEC NotifyApplicationStatus @app_id
    END
END
END TRY
BEGIN CATCH
PRINT 'Error deciding application: ' + ERROR_MESSAGE()
END CATCH
GO

Go
CREATE FUNCTION GetRemainingCapacity(@opp_id INT)
RETURNS INT
AS
BEGIN
DECLARE @capacity INT
DECLARE @accepted_count INT
DECLARE @remaining INT
SELECT @capacity = capacity
FROM Opportunity
WHERE opp_id = @opp_id
SELECT @accepted_count = COUNT(*)
FROM Application
WHERE opp_id = @opp_id AND status = 'Accepted'
IF @capacity IS NULL
RETURN NULL
SET @remaining = @capacity - @accepted_count
IF @remaining < 0
SET @remaining = 0
RETURN @remaining
END

GO
CREATE PROC CreateParticipation
@app_id INT,
@start_date DATE,
@end_date DATE
AS
BEGIN
BEGIN TRY
DECLARE @status VARCHAR(50)
DECLARE @part_id INT
DECLARE @opp_id INT

SELECT @status = status, @opp_id = opp_id
FROM Application
WHERE app_id = @app_id

IF NOT EXISTS (SELECT 1 FROM Application WHERE app_id = @app_id)
PRINT 'Application not found'
ELSE IF @start_date IS NULL OR @end_date IS NULL OR @end_date < @start_date
PRINT 'Dates are required and end date cannot be before start date'
ELSE IF @status IS NULL OR @status <> 'Accepted'
PRINT 'Application is not accepted'
ELSE IF EXISTS (SELECT 1 FROM Participation WHERE app_id = @app_id)
PRINT 'Participation exists for this application'
ELSE
BEGIN
BEGIN TRANSACTION

INSERT INTO Participation (status, start_date, end_date, app_id)
VALUES ('Active', @start_date, @end_date, @app_id)

SET @part_id = SCOPE_IDENTITY()

IF EXISTS (SELECT 1 FROM Mobility_Program WHERE opp_id = @opp_id)
BEGIN
DECLARE @host_uni_id INT
SELECT @host_uni_id = host_uni_id
FROM Mobility_Program
WHERE opp_id = @opp_id

INSERT INTO Mobility (part_id, host_uni_id)
VALUES (@part_id, @host_uni_id)

PRINT 'Mobility participation created successfully. Participation ID: ' + CAST(@part_id AS VARCHAR(10))
END
ELSE IF EXISTS (SELECT 1 FROM Short_Program WHERE opp_id = @opp_id)
BEGIN
INSERT INTO Program_Participation (part_id)
VALUES (@part_id)

PRINT 'Program participation created successfully. Participation ID: ' + CAST(@part_id AS VARCHAR(10))
END
ELSE
BEGIN
PRINT 'General participation created successfully. Participation ID: ' + CAST(@part_id AS VARCHAR(10))
END

COMMIT TRANSACTION

SELECT @part_id AS part_id
END
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
PRINT 'Error creating participation: ' + ERROR_MESSAGE()
END CATCH
END
GO


GO
CREATE PROC UpdateMobilityStatus
@part_id INT,
@pre_travel_status VARCHAR(50),
@during_status VARCHAR(50),
@post_status VARCHAR(50),
@final_outcome VARCHAR(300)
AS
BEGIN TRY
IF NOT EXISTS (SELECT 1 FROM Mobility WHERE part_id = @part_id)
PRINT 'Mobility participation not found'
ELSE
BEGIN
UPDATE Mobility
SET pre_travel_status = ISNULL(@pre_travel_status, pre_travel_status),
    during_status = ISNULL(@during_status, during_status),
    post_status = ISNULL(@post_status, post_status),
    final_outcome = ISNULL(@final_outcome, final_outcome)
WHERE part_id = @part_id

PRINT 'Mobility status updated successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error updating mobility status: ' + ERROR_MESSAGE()
END CATCH
GO

GO
CREATE PROC UpdateProgramParticipation
@part_id int, @payment_status varchar(30), @visa_status varchar(30),
@travel_status varchar(30)
AS
BEGIN TRY
IF NOT EXISTS(SELECT * FROM Program_Participation WHERE part_id = @part_id)
PRINT 'ID does not exist'
ELSE
BEGIN
UPDATE Program_Participation
SET payment_status = ISNULL(@payment_status, payment_status), visa_status = ISNULL(@visa_status, visa_status), travel_status = ISNULL(@travel_status, travel_status)
WHERE part_id = @part_id
PRINT 'Updated successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error updating program participation: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE PROC RecordCourseEquivalency
@part_id int, @host_course_title varchar(150), @host_credits decimal(4,1),
@transferred_credits decimal(4,1), @giu_course_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Course WHERE course_id = @giu_course_id)
PRINT 'course not found'
ELSE IF NOT EXISTS(SELECT * FROM Mobility WHERE part_id = @part_id)
PRINT 'Participation is not a mobility program'
ELSE IF EXISTS (SELECT * FROM Course_Equivalency WHERE part_id = @part_id AND host_course_title = @host_course_title)
PRINT 'Course already recorded'
ELSE
BEGIN
INSERT INTO Course_Equivalency(part_id, host_course_title, host_credits, transferred_credits, approval_status, giu_course_id)
VALUES(@part_id, @host_course_title, @host_credits, @transferred_credits, 'Pending', @giu_course_id)
PRINT 'Course recorded successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error recording course equivalency: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE PROC DecideCourseEquivalency
@part_id INT,
@host_course_title VARCHAR(150),
@approval_status VARCHAR(30)
AS
BEGIN TRY
IF NOT EXISTS (SELECT 1 FROM Course_Equivalency
WHERE part_id = @part_id AND host_course_title = @host_course_title)
PRINT 'Course equivalency not found'
ELSE IF @approval_status IS NULL OR @approval_status NOT IN ('Approved', 'Rejected')
PRINT 'Invalid approval status'
ELSE
BEGIN
UPDATE Course_Equivalency
SET approval_status = @approval_status
WHERE part_id = @part_id AND host_course_title = @host_course_title

PRINT 'Course equivalency status updated successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error deciding course equivalency: ' + ERROR_MESSAGE()
END CATCH
GO

CREATE FUNCTION GetTransferredCredits (@part_id INT)
RETURNS DECIMAL(5,1)
AS
BEGIN
DECLARE @total_credits DECIMAL(5,1)

SELECT @total_credits = ISNULL(SUM(transferred_credits), 0)
FROM Course_Equivalency
WHERE part_id = @part_id AND approval_status = 'Approved'

RETURN @total_credits
END
GO

GO
CREATE PROC LinkFundingToMobility
@fund_id int, @part_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Funding_Opportunity WHERE fund_id = @fund_id)
PRINT 'Funding opportunity not found'
ELSE IF NOT EXISTS (SELECT * FROM Mobility WHERE part_id = @part_id)
PRINT 'ID not found'
ELSE IF EXISTS (SELECT * FROM Fund_Supports_Mobility WHERE fund_id = @fund_id AND part_id = @part_id)
PRINT 'This funding is already linked to this mobility'
ELSE
BEGIN
INSERT INTO Fund_Supports_Mobility(fund_id, part_id)
VALUES(@fund_id, @part_id)
PRINT 'Funding linked successfully'
END 
END TRY
BEGIN CATCH
PRINT 'Error linking funding to mobility: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE FUNCTION GetOpportunityFillRates()
RETURNS TABLE
AS
RETURN
(
SELECT
O.title AS Opportunity,
O.type AS Type,
O.capacity AS Capacity,
COUNT(CASE WHEN A.status = 'Accepted' THEN 1 END) AS AcceptedApplicationCount,
CAST(ISNULL(COUNT(CASE WHEN A.status = 'Accepted' THEN 1 END) * 100.0 / NULLIF(O.capacity, 0), 0)
AS DECIMAL(5,2)) AS FillPercentage
FROM Opportunity O
LEFT JOIN Application A ON A.opp_id = O.opp_id
WHERE O.status = 'Open'
GROUP BY O.opp_id, O.title, O.type, O.capacity
)
GO

Go
CREATE FUNCTION GetApplicationStatsByType()
RETURNS TABLE
AS
RETURN(
SELECT o.type, COUNT(CASE WHEN a.status = 'Accepted' THEN 1 END) AS AcceptedCount, COUNT(CASE WHEN a.status = 'Rejected' THEN 1 END) AS RejectedCount, COUNT(CASE WHEN a.status = 'Pending' THEN 1 END) AS PendingCount
FROM Opportunity AS o
LEFT JOIN Application AS a ON o.opp_id = a.opp_id
GROUP BY o.type
)

GO
CREATE FUNCTION CheckEligibility
(
@student_id INT,
@opp_id INT
)
RETURNS BIT
AS
BEGIN
DECLARE @eligible BIT = 0;

IF EXISTS (
SELECT *
FROM Student
WHERE person_id = @student_id
)
AND EXISTS (
SELECT *
FROM Opportunity
WHERE opp_id = @opp_id
)
AND (NOT EXISTS (SELECT * FROM Opp_Eligible_Program WHERE opp_id = @opp_id)
     OR EXISTS (SELECT * FROM Student AS s
                INNER JOIN Opp_Eligible_Program AS oep ON oep.program_id = s.program_id
                WHERE s.person_id = @student_id AND oep.opp_id = @opp_id))
AND NOT EXISTS ( SELECT * FROM Opp_Prereq_Course AS opc WHERE opc.opp_id = @opp_id AND NOT EXISTS ( SELECT * FROM Completed_Course AS cc WHERE cc.student_id = @student_id AND cc.course_id = opc.course_id))
AND NOT EXISTS ( SELECT * FROM Opp_Skill AS os WHERE os.opp_id = @opp_id AND NOT EXISTS (SELECT * FROM Student_Skill AS ss WHERE ss.student_id = @student_id AND ss.skill_id = os.skill_id))
SET @eligible = 1

RETURN @eligible
END
GO

CREATE PROC NotifyUpcomingDeadlines
@days_ahead INT
AS
BEGIN TRY
IF @days_ahead IS NULL OR @days_ahead < 0
PRINT 'Days ahead is required and cannot be negative'
ELSE
BEGIN
DECLARE @today DATE = CAST(GETDATE() AS DATE)
DECLARE @cutoff DATE = DATEADD(DAY, @days_ahead, @today)
DECLARE @num_not INT

INSERT INTO Notification (message, [timestamp], category, urgency, read_status, recipient_id)
SELECT M.msg, GETDATE(), 'Deadline Reminder', 'High', 0, S.person_id
FROM Opportunity AS O
INNER JOIN Student AS S
ON dbo.CheckEligibility(S.person_id, O.opp_id) = 1
CROSS APPLY (
SELECT LEFT('Reminder: Opportunity "' + O.title + '" closes on '
            + CONVERT(VARCHAR(10), O.app_close_date, 120), 500) AS msg
) AS M
WHERE O.status = 'Open'
AND O.app_close_date >= @today
AND O.app_close_date <= @cutoff
AND NOT EXISTS (SELECT 1
                FROM Notification N
                WHERE N.recipient_id = S.person_id
                AND N.category = 'Deadline Reminder'
                AND N.message = M.msg)

SET @num_not = @@ROWCOUNT
PRINT 'Number of notifications sent: ' + CAST(@num_not AS VARCHAR(10))
END
END TRY
BEGIN CATCH
PRINT 'Error notifying upcoming deadlines: ' + ERROR_MESSAGE()
END CATCH
GO

GO
CREATE PROC DeclareResearchInterest
@academic_id int, @area_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM GIU_Academic WHERE person_id = @academic_id)
PRINT 'Academic not found'
ELSE IF NOT EXISTS (SELECT * FROM Research_Area WHERE area_id = @area_id)
PRINT 'Research area not found'
ELSE IF EXISTS (SELECT * FROM GIU_Interest WHERE academic_id = @academic_id AND area_id = @area_id)
PRINT 'Interest already declared'
ELSE
BEGIN
INSERT INTO GIU_Interest(academic_id, area_id)
VALUES(@academic_id, @area_id)
PRINT 'Research interest declared successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error declaring research interest: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE PROC RemoveResearchInterest
@academic_id int, @area_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM GIU_Academic WHERE person_id = @academic_id)
PRINT 'Academic not found'
ELSE IF NOT EXISTS (SELECT * FROM Research_Area WHERE area_id = @area_id)
PRINT 'Research area not found'
ELSE IF NOT EXISTS (SELECT * FROM GIU_Interest WHERE academic_id = @academic_id AND area_id = @area_id)
PRINT 'Interest not found'
ELSE
BEGIN
DELETE FROM GIU_Interest
WHERE academic_id = @academic_id AND area_id = @area_id
PRINT 'Research interest removed successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error removing research interest: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE FUNCTION ViewSupervisedTopics(@supervisor_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT
o.title AS Topic,
tt.co_supervisor_id AS CoSupervisor,
o.capacity,
COUNT(a.app_id) AS No_application,
COUNT(CASE WHEN a.status = 'Accepted' THEN 1 END) AS AcceptedCount
FROM Opportunity AS o
INNER JOIN Thesis_Topic AS tt
ON tt.opp_id = o.opp_id
LEFT JOIN Application AS a
ON a.opp_id = o.opp_id
WHERE tt.supervisor_id = @supervisor_id
GROUP BY o.title, tt.co_supervisor_id, o.capacity
)

GO
CREATE FUNCTION FindPartnerCollaborators(@academic_id INT)
RETURNS TABLE
AS
RETURN(
SELECT p.full_name AS PartnerProfID, u.name AS PartnerUni, COUNT(*) AS SharedResearchAreas
FROM GIU_Interest AS gi
INNER JOIN PP_interest AS pp ON gi.area_id =pp.area_id
INNER JOIN Partner_Professor AS pprof ON pp.partner_prof_id = pprof.person_id
INNER JOIN Person AS p ON pprof.person_id = p.person_id
INNER JOIN Partner_Department AS pd ON pprof.pdept_id = pd.pdept_id
INNER JOIN University AS u ON pd.partner_uni_id = u.uni_id
WHERE gi.academic_id = @academic_id
GROUP BY pprof.person_id, u.name, p.full_name, u.name
)

GO
CREATE FUNCTION FindCoSupervisors(@opp_id int)
RETURNS TABLE
AS
RETURN (
SELECT p.full_name AS CoSupervisorName, COUNT(*) AS SharedResearchAreas, RANK() OVER (ORDER BY COUNT(*) DESC) AS Rank
FROM Thesis_Area AS ta
INNER JOIN PP_interest AS pp ON ta.area_id = pp.area_id
INNER JOIN Partner_Professor AS pprof ON pp.partner_prof_id = pprof.person_id
INNER JOIN Person AS p ON pprof.person_id = p.person_id
WHERE ta.opp_id = @opp_id
GROUP BY pprof.person_id, p.full_name
)

GO
CREATE FUNCTION ViewTopicApplicants(@opp_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT
p.full_name AS Applicant,
pr.name AS Program,
st.gpa AS GPA,
st.language_level AS LanguageLevel,
a.status AS ApplicationStatus,
COUNT(DISTINCT ss.skill_id) AS MatchedRequiredSkillsCount
FROM Thesis_Topic AS tt
INNER JOIN Application AS a
ON tt.opp_id = a.opp_id
INNER JOIN Student AS st
ON a.student_id = st.person_id
INNER JOIN Person AS p
ON st.person_id = p.person_id
LEFT JOIN Program AS pr
ON st.program_id = pr.program_id
LEFT JOIN Opp_Skill AS os
ON a.opp_id = os.opp_id
LEFT JOIN Student_Skill AS ss
ON st.person_id = ss.student_id
AND os.skill_id = ss.skill_id
WHERE tt.opp_id = @opp_id
GROUP BY
a.app_id, st.person_id, p.full_name, pr.program_id,
pr.name, st.gpa, st.language_level, a.status
)

GO



GO
CREATE PROC EvaluateInterview
@interview_id int, @outcome varchar(50), @notes varchar(500)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Interview WHERE interview_id = @interview_id)
PRINT 'Interview not found'
ELSE
BEGIN
UPDATE Interview
SET outcome = @outcome, notes = @notes
WHERE interview_id = @interview_id
PRINT 'Interview outcome recorded'
END
END TRY
BEGIN CATCH
PRINT 'Error evaluating interview: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE PROC CreateResearchProject
@title VARCHAR(200),
@description VARCHAR(1000),
@start_date DATE,
@end_date DATE,
@res_agreement_id INT,
@academic_id INT
AS
BEGIN TRY
DECLARE @new_project_id INT

IF NOT EXISTS (SELECT 1 FROM GIU_Academic WHERE person_id = @academic_id)
PRINT 'Academic not found'
ELSE IF @res_agreement_id IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM Research_Agreement WHERE agreement_id = @res_agreement_id)
PRINT 'Research agreement not found'
ELSE IF @title IS NULL
PRINT 'Title is required'
ELSE IF @start_date IS NOT NULL AND @end_date IS NOT NULL AND @end_date < @start_date
PRINT 'End date cannot be before start date'
ELSE
BEGIN
BEGIN TRANSACTION

INSERT INTO Research_Project (title, description, status, start_date, end_date, res_agreement_id)
VALUES (@title, @description, 'Active', @start_date, @end_date, @res_agreement_id)

SET @new_project_id = SCOPE_IDENTITY()

INSERT INTO GIU_Participates (academic_id, project_id, role)
VALUES (@academic_id, @new_project_id, 'Principal Investigator')

COMMIT TRANSACTION

SELECT @new_project_id AS project_id
PRINT 'Research project created successfully. ID: ' + CAST(@new_project_id AS VARCHAR(20))
END
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
PRINT 'Error creating research project: ' + ERROR_MESSAGE()
END CATCH
GO

GO
CREATE PROC AddProjectArea
@project_id int, @area_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Research_Project WHERE project_id = @project_id)
PRINT 'Research project not found'
ELSE IF NOT EXISTS (SELECT * FROM Research_Area WHERE area_id = @area_id)
PRINT 'Research area not found'
ELSE IF EXISTS (SELECT * FROM Project_Area WHERE project_id = @project_id AND area_id = @area_id)
PRINT 'Research area already added to project'
ELSE
BEGIN
INSERT INTO Project_Area (project_id, area_id)
VALUES (@project_id, @area_id)
PRINT 'Research area added to project successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error adding project area: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE PROC AddGIUParticipant
@academic_id int, @project_id int, @role varchar(50)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM GIU_Academic WHERE person_id = @academic_id)
PRINT 'Academic not found'
ELSE IF NOT EXISTS (SELECT * FROM Research_Project WHERE project_id = @project_id)
PRINT 'Research project not found'
ELSE IF EXISTS (SELECT * FROM GIU_Participates WHERE academic_id = @academic_id AND project_id = @project_id)
PRINT 'Academic is already participating in this project'
ELSE
BEGIN
INSERT INTO GIU_Participates (academic_id, project_id, role)
VALUES (@academic_id, @project_id, @role);
PRINT 'GIU participant added to project successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error adding GIU participant: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE PROC AddProjectDeadline
@project_id int, @deadline date
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Research_Project WHERE project_id = @project_id)
PRINT 'Research project not found'
ELSE IF EXISTS (SELECT * FROM Project_Deadline WHERE project_id = @project_id AND deadline = @deadline)
PRINT 'Deadline already exists for this project'
ELSE
BEGIN
INSERT INTO Project_Deadline (project_id, deadline)
VALUES (@project_id, @deadline)
PRINT 'Project deadline added successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error adding project deadline: ' + ERROR_MESSAGE()
END CATCH
GO
CREATE PROC RecordResearchOutput
@project_id int, @type varchar(30), @title varchar(200), @date date,
@reference varchar(200), @status varchar(30)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Research_Project WHERE project_id = @project_id)
PRINT 'Project not found'
ELSE
BEGIN
INSERT INTO Research_Output(type, title, [date], reference, status, project_id)
VALUES(@type, @title, @date, @reference, @status, @project_id)

PRINT 'RESEARCH OUTPUT RECORDED SUCCESSFULLY. OUTPUT ID: ' + CAST(SCOPE_IDENTITY() AS VARCHAR(10))
END
END TRY
BEGIN CATCH
PRINT 'ERROR RECORDING RESEARCH OUTPUT FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE PROC LinkProjectToFunding
@project_id int, @fund_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Research_Project WHERE project_id = @project_id)
PRINT 'Project not found'
ELSE IF NOT EXISTS (SELECT * FROM Funding_Opportunity WHERE fund_id = @fund_id)
PRINT 'Funding opportunity not found'
ELSE IF EXISTS (SELECT * FROM Project_Targets_Fund WHERE project_id = @project_id AND fund_id = @fund_id)
PRINT 'This project is already linked to this funding opportunity'
ELSE
BEGIN
INSERT INTO Project_Targets_Fund(project_id, fund_id)
VALUES(@project_id, @fund_id)

PRINT 'PROJECT LINKED TO FUNDING OPPORTUNITY SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR LINKING PROJECT TO FUNDING FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE FUNCTION ViewProjectOutputs (@project_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT TOP 100 PERCENT RO.output_id, RO.type, RO.title, RO.[date],
RO.reference, RO.status
FROM Research_Output RO
WHERE RO.project_id = @project_id
ORDER BY RO.[date]
)


GO
CREATE FUNCTION GetMyProjectDeadlines (@academic_id INT, @days_ahead INT)
RETURNS TABLE
AS
RETURN
(
SELECT RP.project_id, RP.title AS project, PD.deadline,
DATEDIFF(DAY, CAST(GETDATE() AS DATE), PD.deadline) AS days_remaining
FROM GIU_Participates GP
INNER JOIN Research_Project RP ON RP.project_id = GP.project_id
INNER JOIN Project_Deadline PD ON PD.project_id = RP.project_id
WHERE GP.academic_id = @academic_id
AND PD.deadline >= CAST(GETDATE() AS DATE)
AND PD.deadline <= DATEADD(DAY, @days_ahead, CAST(GETDATE() AS DATE))
)


GO
CREATE FUNCTION ViewMyCoordinatedVisits (@coordinator_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT PV.visit_id, P.full_name AS visiting_professor, PV.start_date,
PV.end_date, PV.status, COUNT(AI.seq_no) AS number_of_agenda_items
FROM Professor_Visit PV
INNER JOIN Partner_Professor PP ON PP.person_id = PV.partner_prof_id
INNER JOIN Person P ON P.person_id = PP.person_id
LEFT JOIN Agenda_Item AI ON AI.visit_id = PV.visit_id
WHERE PV.coordinator_id = @coordinator_id
GROUP BY PV.visit_id, P.full_name, PV.start_date, PV.end_date, PV.status
)


GO
CREATE PROC DeclarePartnerInterest
@partner_prof_id int, @area_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Partner_Professor WHERE person_id = @partner_prof_id)
PRINT 'Partner professor not found'
ELSE IF NOT EXISTS (SELECT * FROM Research_Area WHERE area_id = @area_id)
PRINT 'Research area not found'
ELSE IF EXISTS (SELECT * FROM PP_Interest WHERE partner_prof_id = @partner_prof_id AND area_id = @area_id)
PRINT 'This research area is already declared as an interest'
ELSE
BEGIN
INSERT INTO PP_Interest(partner_prof_id, area_id)
VALUES(@partner_prof_id, @area_id)

PRINT 'RESEARCH INTEREST DECLARED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR DECLARING RESEARCH INTEREST FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE FUNCTION FindGIUCollaborators (@partner_prof_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT GA.person_id AS academic_id, P.full_name AS giu_academic,
D.name AS department, COUNT(*) AS shared_research_areas
FROM PP_Interest PI
INNER JOIN GIU_Interest GI ON GI.area_id = PI.area_id
INNER JOIN GIU_Academic GA ON GA.person_id = GI.academic_id
INNER JOIN Person P ON P.person_id = GA.person_id
LEFT JOIN Department D ON D.dept_id = GA.dept_id
WHERE PI.partner_prof_id = @partner_prof_id
GROUP BY GA.person_id, P.full_name, D.name
)


GO
CREATE PROC AcceptCoSupervision
@opp_id int, @co_supervisor_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Thesis_Topic WHERE opp_id = @opp_id)
PRINT 'Thesis topic not found'
ELSE IF NOT EXISTS (SELECT * FROM Partner_Professor WHERE person_id = @co_supervisor_id)
PRINT 'Partner professor not found'
ELSE IF EXISTS (SELECT * FROM Thesis_Topic WHERE opp_id = @opp_id AND co_supervisor_id IS NOT NULL)
PRINT 'This thesis topic already has a co-supervisor'
ELSE
BEGIN
UPDATE Thesis_Topic
SET co_supervisor_id = @co_supervisor_id
WHERE opp_id = @opp_id

PRINT 'CO-SUPERVISION ACCEPTED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR ACCEPTING CO-SUPERVISION FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE FUNCTION ViewCoSupervisedTopics (@co_supervisor_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT TT.opp_id, O.title AS topic, SP.full_name AS giu_supervisor,
ST.full_name AS accepted_student
FROM Thesis_Topic TT
INNER JOIN Opportunity O ON O.opp_id = TT.opp_id
LEFT JOIN Person SP ON SP.person_id = TT.supervisor_id
LEFT JOIN Application A ON A.opp_id = TT.opp_id AND A.status = 'Accepted'
LEFT JOIN Person ST ON ST.person_id = A.student_id
WHERE TT.co_supervisor_id = @co_supervisor_id
)


GO
CREATE PROC RequestVisit
@partner_prof_id INT,
@agreement_id INT,
@host_faculty_id INT,
@start_date DATE,
@end_date DATE,
@purpose VARCHAR(300)
AS
BEGIN TRY
DECLARE @coordinator_id INT
DECLARE @partner_uni_id INT
DECLARE @visit_id INT

IF @start_date IS NULL OR @end_date IS NULL
PRINT 'Start and end dates are required'
ELSE IF @end_date < @start_date
PRINT 'End date cannot be before start date'
ELSE IF NOT EXISTS (SELECT 1 FROM Partner_Professor WHERE person_id = @partner_prof_id)
PRINT 'Partner professor not found'
ELSE IF NOT EXISTS (SELECT 1 FROM Faculty WHERE faculty_id = @host_faculty_id)
PRINT 'Host faculty not found'
ELSE IF NOT EXISTS (SELECT 1 FROM Cooperation_Agreement WHERE agreement_id = @agreement_id)
PRINT 'Agreement not found'
ELSE
BEGIN
SELECT @coordinator_id = coordinator_id, @partner_uni_id = partner_uni_id
FROM Cooperation_Agreement
WHERE agreement_id = @agreement_id

IF @coordinator_id IS NULL
PRINT 'This agreement has no coordinator'
ELSE IF NOT EXISTS (
SELECT 1
FROM Partner_Professor PP
INNER JOIN Partner_Department PD ON PD.pdept_id = PP.pdept_id
WHERE PP.person_id = @partner_prof_id AND PD.partner_uni_id = @partner_uni_id)
PRINT 'The professor does not belong to the partner university of this agreement'
ELSE
BEGIN
INSERT INTO Professor_Visit (start_date, end_date, purpose, status,
        partner_prof_id, host_faculty_id, coordinator_id, agreement_id)
VALUES (@start_date, @end_date, @purpose, 'Requested',
@partner_prof_id, @host_faculty_id, @coordinator_id, @agreement_id)

SET @visit_id = SCOPE_IDENTITY()

SELECT @visit_id AS visit_id
PRINT 'Visit requested successfully. Visit ID: ' + CAST(@visit_id AS VARCHAR(10))
END
END
END TRY
BEGIN CATCH
PRINT 'Error requesting visit: ' + ERROR_MESSAGE()
END CATCH
GO


GO
CREATE FUNCTION ViewVisitAgenda (@visit_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT TOP 100 PERCENT AI.seq_no, AI.activity_type, AI.title,
AI.date_time, AI.location, AI.audience
FROM Agenda_Item AI
WHERE AI.visit_id = @visit_id
ORDER BY AI.seq_no
)


GO
CREATE PROC JoinResearchProject
@partner_prof_id int, @project_id int, @role varchar(50)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Partner_Professor WHERE person_id = @partner_prof_id)
PRINT 'Partner professor not found'
ELSE IF NOT EXISTS (SELECT * FROM Research_Project WHERE project_id = @project_id)
PRINT 'Project not found'
ELSE IF EXISTS (SELECT * FROM PP_Participates WHERE partner_prof_id = @partner_prof_id AND project_id = @project_id)
PRINT 'You already take part in this project'
ELSE
BEGIN
INSERT INTO PP_Participates(partner_prof_id, project_id, role)
VALUES(@partner_prof_id, @project_id, @role)

PRINT 'JOINED RESEARCH PROJECT SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR JOINING RESEARCH PROJECT FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE FUNCTION ViewMyResearchProjects (@partner_prof_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT RP.project_id, RP.title AS project, PPA.role AS my_role, RP.status,
(SELECT STRING_AGG(RA.name, ', ')
FROM Project_Area PA
INNER JOIN Research_Area RA ON RA.area_id = PA.area_id
WHERE PA.project_id = RP.project_id) AS research_areas,
(SELECT COUNT(*)
FROM Research_Output RO
WHERE RO.project_id = RP.project_id) AS number_of_outputs
FROM PP_Participates PPA
INNER JOIN Research_Project RP ON RP.project_id = PPA.project_id
WHERE PPA.partner_prof_id = @partner_prof_id
)


GO
CREATE FUNCTION ViewMyUniversityPrograms (@partner_prof_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT PD.name AS department, PR.name AS program, PR.degree_level,
(SELECT STRING_AGG(F.name, ', ')
FROM Partner_Program_Field PPF
INNER JOIN Field F ON F.field_id = PPF.field_id
WHERE PPF.pprog_id = PR.pprog_id) AS fields
FROM Partner_Professor PP
INNER JOIN Partner_Department MyDept ON MyDept.pdept_id = PP.pdept_id
INNER JOIN Partner_Department PD ON PD.partner_uni_id = MyDept.partner_uni_id
INNER JOIN Partner_Program PR ON PR.pdept_id = PD.pdept_id
WHERE PP.person_id = @partner_prof_id
)


GO
CREATE PROC UpdateCompanyProfile
@person_id int, @company_name varchar(150), @sector varchar(100),
@position varchar(100), @location varchar(100)
AS
BEGIN TRY
UPDATE Company_Rep
SET company_name = ISNULL(@company_name, company_name), sector = ISNULL(@sector, sector),
position = ISNULL(@position, position), location = ISNULL(@location, location)
WHERE person_id = @person_id

IF @@ROWCOUNT = 0
PRINT 'COMPANY REPRESENTATIVE NOT FOUND'
ELSE
PRINT 'COMPANY PROFILE UPDATED SUCCESSFULLY'
END TRY
BEGIN CATCH
PRINT 'ERROR UPDATING COMPANY PROFILE FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE PROC OfferPlacement
@opp_id INT,
@offered_by_rep_id INT
AS
BEGIN TRY
IF NOT EXISTS (SELECT 1 FROM Opportunity WHERE opp_id = @opp_id)
PRINT 'Opportunity not found'
ELSE IF NOT EXISTS (SELECT 1 FROM Company_Rep WHERE person_id = @offered_by_rep_id)
PRINT 'Company representative not found'
ELSE IF EXISTS (SELECT 1 FROM Opportunity
WHERE opp_id = @opp_id AND offered_by_rep_id IS NOT NULL)
PRINT 'This opportunity is already offered as a placement'
ELSE
BEGIN
UPDATE Opportunity
SET offered_by_rep_id = @offered_by_rep_id
WHERE opp_id = @opp_id

PRINT 'Placement offered successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error offering placement: ' + ERROR_MESSAGE()
END CATCH
GO


GO
CREATE FUNCTION ViewMyPlacements (@offered_by_rep_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT O.opp_id, O.title AS opportunity, O.status, O.capacity,
COUNT(A.app_id) AS applications,
SUM(CASE WHEN A.status = 'Accepted' THEN 1 ELSE 0 END) AS accepted_students
FROM Opportunity O
LEFT JOIN Application A ON A.opp_id = O.opp_id
WHERE O.offered_by_rep_id = @offered_by_rep_id
GROUP BY O.opp_id, O.title, O.status, O.capacity
)


GO
CREATE FUNCTION ViewPlacementApplicants (@opp_id INT, @offered_by_rep_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT A.app_id, P.full_name AS applicant, PR.name AS program, S.gpa,
(SELECT STRING_AGG(SK.name, ', ')
FROM Student_Skill SS
INNER JOIN Skill SK ON SK.skill_id = SS.skill_id
WHERE SS.student_id = S.person_id) AS skills,
A.status AS application_status
FROM Opportunity O
INNER JOIN Application A ON A.opp_id = O.opp_id
INNER JOIN Student S ON S.person_id = A.student_id
INNER JOIN Person P ON P.person_id = S.person_id
LEFT JOIN Program PR ON PR.program_id = S.program_id
WHERE O.opp_id = @opp_id
AND O.offered_by_rep_id = @offered_by_rep_id
)


GO
CREATE FUNCTION GetSkillMatch (@student_id INT, @opp_id INT)
RETURNS DECIMAL(5,2)
AS
BEGIN
DECLARE @required INT
DECLARE @matched INT
DECLARE @percentage DECIMAL(5,2)

SELECT @required = COUNT(*)
FROM Opp_Skill
WHERE opp_id = @opp_id

SELECT @matched = COUNT(*)
FROM Opp_Skill OS
INNER JOIN Student_Skill SS ON SS.skill_id = OS.skill_id
WHERE OS.opp_id = @opp_id
AND SS.student_id = @student_id

IF @required = 0
SET @percentage = 0
ELSE
SET @percentage = (@matched * 100.0) / @required

RETURN @percentage
END


GO
CREATE PROC ClosePlacement
@opp_id int, @offered_by_rep_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Opportunity WHERE opp_id = @opp_id)
PRINT 'Opportunity not found'
ELSE IF NOT EXISTS (SELECT * FROM Opportunity WHERE opp_id = @opp_id AND offered_by_rep_id = @offered_by_rep_id)
PRINT 'This placement is not offered by you'
ELSE
BEGIN
UPDATE Opportunity
SET status = 'Closed'
WHERE opp_id = @opp_id
AND offered_by_rep_id = @offered_by_rep_id

PRINT 'PLACEMENT CLOSED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR CLOSING PLACEMENT FAILED: ' + ERROR_MESSAGE()
END CATCH

GO
CREATE PROC SubmitThesisTopic
@provider_id INT,
@title VARCHAR(200),
@description VARCHAR(1000),
@app_open_date DATE,
@app_close_date DATE,
@capacity INT,
@location_mode VARCHAR(30),
@agreement_id INT,
@expected_outcomes VARCHAR(500),
@funding_info VARCHAR(300),
@travel_info VARCHAR(300),
@accommodation_info VARCHAR(300),
@supervisor_id INT,
@co_supervisor_id INT
AS
BEGIN TRY
DECLARE @opp_id INT

IF NOT EXISTS (SELECT 1 FROM Topic_Provider WHERE person_id = @provider_id)
PRINT 'Topic provider not found'
ELSE IF NOT (EXISTS (SELECT 1 FROM GIU_Academic WHERE person_id = @provider_id)
OR EXISTS (SELECT 1 FROM Partner_Professor WHERE person_id = @provider_id)
OR EXISTS (SELECT 1 FROM Company_Rep WHERE person_id = @provider_id))
PRINT 'Provider must be a GIU academic, partner professor, or company representative'
ELSE IF @title IS NULL
PRINT 'Title is required'
ELSE IF @app_open_date IS NULL OR @app_close_date IS NULL
PRINT 'Application open and close dates are required'
ELSE IF @app_close_date < @app_open_date
PRINT 'Closing date cannot be before opening date'
ELSE IF @capacity IS NULL OR @capacity <= 0
PRINT 'Capacity must be greater than zero'
ELSE IF @agreement_id IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM Cooperation_Agreement WHERE agreement_id = @agreement_id)
PRINT 'Agreement not found'
ELSE IF @supervisor_id IS NULL
PRINT 'A GIU supervisor is required'
ELSE IF NOT EXISTS (SELECT 1 FROM GIU_Academic WHERE person_id = @supervisor_id)
PRINT 'Supervisor must be a GIU academic'
ELSE IF @co_supervisor_id IS NOT NULL
AND NOT EXISTS (SELECT 1 FROM Partner_Professor WHERE person_id = @co_supervisor_id)
PRINT 'Co-supervisor must be a partner professor'
ELSE
BEGIN
BEGIN TRANSACTION

INSERT INTO Opportunity (title, description, type, status, app_open_date, app_close_date,
                    capacity, location_mode, agreement_id)
VALUES (@title, @description, 'Thesis Topic', 'Open', @app_open_date, @app_close_date,
@capacity, @location_mode, @agreement_id)

SET @opp_id = SCOPE_IDENTITY()

INSERT INTO Thesis_Topic (opp_id, expected_outcomes, funding_info, travel_info,
                    accommodation_info, provider_id, supervisor_id, co_supervisor_id)
VALUES (@opp_id, @expected_outcomes, @funding_info, @travel_info,
@accommodation_info, @provider_id, @supervisor_id, @co_supervisor_id)

COMMIT TRANSACTION

SELECT @opp_id AS opp_id
PRINT 'Thesis topic submitted successfully. Opp ID: ' + CAST(@opp_id AS VARCHAR(10))
END
END TRY
BEGIN CATCH
IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION
PRINT 'Error submitting thesis topic: ' + ERROR_MESSAGE()
END CATCH
GO


GO
CREATE PROC AddThesisArea
@opp_id int, @area_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Thesis_Topic WHERE opp_id = @opp_id)
PRINT 'Thesis topic not found'
ELSE IF NOT EXISTS (SELECT * FROM Research_Area WHERE area_id = @area_id)
PRINT 'Research area not found'
ELSE IF EXISTS (SELECT * FROM Thesis_Area WHERE opp_id = @opp_id AND area_id = @area_id)
PRINT 'This thesis topic is already classified under this research area'
ELSE
BEGIN
INSERT INTO Thesis_Area(opp_id, area_id)
VALUES(@opp_id, @area_id)

PRINT 'THESIS AREA ADDED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING THESIS AREA FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE PROC UpdateThesisTopic
@opp_id INT,
@description VARCHAR(1000),
@capacity INT,
@app_close_date DATE
AS
BEGIN TRY
IF NOT EXISTS (SELECT 1 FROM Thesis_Topic WHERE opp_id = @opp_id)
PRINT 'Thesis topic not found'
ELSE IF @capacity IS NOT NULL AND @capacity <= 0
PRINT 'Capacity must be greater than zero'
ELSE IF @app_close_date IS NOT NULL
AND EXISTS (SELECT 1 FROM Opportunity
WHERE opp_id = @opp_id AND app_open_date > @app_close_date)
PRINT 'Closing date cannot be before opening date'
ELSE
BEGIN
UPDATE Opportunity
SET description = ISNULL(@description, description),
capacity = ISNULL(@capacity, capacity),
app_close_date = ISNULL(@app_close_date, app_close_date)
WHERE opp_id = @opp_id

PRINT 'Thesis topic updated successfully'
END
END TRY
BEGIN CATCH
PRINT 'Error updating thesis topic: ' + ERROR_MESSAGE()
END CATCH
GO


GO
CREATE FUNCTION ViewMySubmittedTopics (@provider_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT TT.opp_id, O.title AS topic, O.status,
SP.full_name AS supervisor, CP.full_name AS co_supervisor,
(SELECT COUNT(*)
FROM Application A
WHERE A.opp_id = TT.opp_id) AS applications,
(SELECT COUNT(*)
FROM Application A
WHERE A.opp_id = TT.opp_id AND A.status = 'Accepted') AS accepted_students
FROM Thesis_Topic TT
INNER JOIN Opportunity O ON O.opp_id = TT.opp_id
LEFT JOIN Person SP ON SP.person_id = TT.supervisor_id
LEFT JOIN Person CP ON CP.person_id = TT.co_supervisor_id
WHERE TT.provider_id = @provider_id
)


GO
CREATE FUNCTION ViewTopicsWithoutCoSupervisor ()
RETURNS TABLE
AS
RETURN
(
SELECT TT.opp_id, O.title AS topic, PV.full_name AS provider,
SP.full_name AS supervisor,
(SELECT STRING_AGG(RA.name, ', ')
FROM Thesis_Area TA
INNER JOIN Research_Area RA ON RA.area_id = TA.area_id
WHERE TA.opp_id = TT.opp_id) AS research_areas
FROM Thesis_Topic TT
INNER JOIN Opportunity O ON O.opp_id = TT.opp_id
LEFT JOIN Person PV ON PV.person_id = TT.provider_id
LEFT JOIN Person SP ON SP.person_id = TT.supervisor_id
WHERE TT.co_supervisor_id IS NULL
)


GO
CREATE FUNCTION ViewMyProfile (@person_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT P.person_id, P.full_name, P.email, P.phone, P.account_status,
S.student_no, S.current_semester, S.gpa, S.language_level, S.cv,
PR.name AS program, D.name AS department, F.name AS faculty
FROM Student S
INNER JOIN Person P ON P.person_id = S.person_id
LEFT JOIN Program PR ON PR.program_id = S.program_id
LEFT JOIN Department D ON D.dept_id = PR.dept_id
LEFT JOIN Faculty F ON F.faculty_id = D.faculty_id
WHERE S.person_id = @person_id
)


GO
CREATE FUNCTION ViewMyFields (@person_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT F.field_id, F.name AS field_name, F.description
FROM Student S
INNER JOIN Program_Field PF ON PF.program_id = S.program_id
INNER JOIN Field F ON F.field_id = PF.field_id
WHERE S.person_id = @person_id
)
GO
CREATE PROC UpdateStudentProfile
@person_id int, @current_semester int, @language_level varchar(30), @cv varchar(300)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Student WHERE person_id = @person_id)
PRINT 'Student not found'
ELSE IF @current_semester IS NOT NULL AND (@current_semester < 1 OR @current_semester > 14)
PRINT 'Current semester must be between 1 and 14'
ELSE
BEGIN
UPDATE Student
SET current_semester = ISNULL(@current_semester, current_semester),
language_level = ISNULL(@language_level, language_level),
cv = ISNULL(@cv, cv)
WHERE person_id = @person_id

PRINT 'STUDENT PROFILE UPDATED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR UPDATING STUDENT PROFILE FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE PROC AddInterest
@person_id int, @interest varchar(100)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Student WHERE person_id = @person_id)
PRINT 'Student not found'
ELSE IF @interest IS NULL OR LEN(@interest) = 0
PRINT 'Interest cannot be empty'
ELSE IF EXISTS (SELECT * FROM Student_Interest WHERE person_id = @person_id AND interest = @interest)
PRINT 'This interest is already in your profile'
ELSE
BEGIN
INSERT INTO Student_Interest(person_id, interest)
VALUES(@person_id, @interest)

PRINT 'INTEREST ADDED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING INTEREST FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE PROC AddCompletedCourse
@student_id int, @course_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Student WHERE person_id = @student_id)
PRINT 'Student not found'
ELSE IF NOT EXISTS (SELECT * FROM Course WHERE course_id = @course_id)
PRINT 'Course not found'
ELSE IF EXISTS (SELECT * FROM Completed_Course WHERE student_id = @student_id AND course_id = @course_id)
PRINT 'This course is already recorded as completed'
ELSE
BEGIN
INSERT INTO Completed_Course(student_id, course_id)
VALUES(@student_id, @course_id)

PRINT 'COMPLETED COURSE ADDED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING COMPLETED COURSE FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE PROC AddMySkill
@student_id int, @skill_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Student WHERE person_id = @student_id)
PRINT 'Student not found'
ELSE IF NOT EXISTS (SELECT * FROM Skill WHERE skill_id = @skill_id)
PRINT 'Skill not found'
ELSE IF EXISTS (SELECT * FROM Student_Skill WHERE student_id = @student_id AND skill_id = @skill_id)
PRINT 'You already have this skill recorded'
ELSE
BEGIN
INSERT INTO Student_Skill(student_id, skill_id)
VALUES(@student_id, @skill_id)

PRINT 'SKILL ADDED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR ADDING SKILL FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE FUNCTION BrowseOpenOpportunities (@type VARCHAR(30))
RETURNS TABLE
AS
RETURN
(
SELECT O.opp_id, O.title AS opportunity, O.location_mode,
O.app_close_date AS closing_date,
dbo.GetRemainingCapacity(O.opp_id) AS remaining_seats
FROM Opportunity O
WHERE O.type = @type
AND O.status = 'Open'
AND CAST(GETDATE() AS DATE) BETWEEN O.app_open_date AND O.app_close_date
)


GO
CREATE FUNCTION ViewOpportunityDetails (@opp_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT O.opp_id, O.title, O.description, O.type, O.status,
O.app_open_date, O.app_close_date, O.capacity, O.location_mode,
-- thesis topic
TT.expected_outcomes, TT.funding_info, TT.travel_info, TT.accommodation_info,
SV.full_name AS supervisor, CS.full_name AS co_supervisor,
-- short program
SP.duration AS short_program_duration, SP.location AS short_program_location,
SP.hosting_arrangements, SH.name AS short_program_host,
-- mobility program
MP.mobility_type, MP.duration AS mobility_duration,
MS.name AS sending_university, MH.name AS host_university,
-- requirements
(SELECT STRING_AGG(F.name, ', ')
FROM Opp_Field OF1 INNER JOIN Field F ON F.field_id = OF1.field_id
WHERE OF1.opp_id = O.opp_id) AS fields,
(SELECT STRING_AGG(PR.name, ', ')
FROM Opp_Eligible_Program OEP INNER JOIN Program PR ON PR.program_id = OEP.program_id
WHERE OEP.opp_id = O.opp_id) AS eligible_programs,
(SELECT STRING_AGG(C.code + ' ' + C.title, ', ')
FROM Opp_Prereq_Course OPC INNER JOIN Course C ON C.course_id = OPC.course_id
WHERE OPC.opp_id = O.opp_id) AS prerequisite_courses,
(SELECT STRING_AGG(SK.name, ', ')
FROM Opp_Skill OS INNER JOIN Skill SK ON SK.skill_id = OS.skill_id
WHERE OS.opp_id = O.opp_id) AS required_skills,
(SELECT STRING_AGG(OLR.language_req, ', ')
FROM Opp_Language_Req OLR
WHERE OLR.opp_id = O.opp_id) AS language_requirements,
(SELECT STRING_AGG(RA.name, ', ')
FROM Thesis_Area AS TA
INNER JOIN Research_Area AS RA
ON RA.area_id = TA.area_id
WHERE TA.opp_id = O.opp_id) AS thesis_research_areas,
(SELECT STRING_AGG(CONVERT(VARCHAR(10), ORD.relevant_date, 23), ', ')
FROM Opp_Relevant_Date AS ORD
WHERE ORD.opp_id = O.opp_id) AS relevant_dates
FROM Opportunity O
LEFT JOIN Thesis_Topic TT ON TT.opp_id = O.opp_id
LEFT JOIN Person SV ON SV.person_id = TT.supervisor_id
LEFT JOIN Person CS ON CS.person_id = TT.co_supervisor_id
LEFT JOIN Short_Program SP ON SP.opp_id = O.opp_id
LEFT JOIN University SH ON SH.uni_id = SP.host_uni_id
LEFT JOIN Mobility_Program MP ON MP.opp_id = O.opp_id
LEFT JOIN University MS ON MS.uni_id = MP.sending_uni_id
LEFT JOIN University MH ON MH.uni_id = MP.host_uni_id
WHERE O.opp_id = @opp_id
)


GO
CREATE FUNCTION ViewEligibleOpportunities (@student_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT O.opp_id, O.title AS opportunity, O.type, O.location_mode,
O.app_close_date AS closing_date,
dbo.GetRemainingCapacity(O.opp_id) AS remaining_seats
FROM Opportunity O
WHERE O.status = 'Open'
AND CAST(GETDATE() AS DATE) BETWEEN O.app_open_date AND O.app_close_date
AND dbo.CheckEligibility(@student_id, O.opp_id) = 1
)


GO
CREATE FUNCTION ViewMissingRequirements (@student_id INT, @opp_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT 'Course' AS requirement_type, C.code + ' ' + C.title AS missing_requirement
FROM Opp_Prereq_Course OPC
INNER JOIN Course C ON C.course_id = OPC.course_id
WHERE OPC.opp_id = @opp_id
AND NOT EXISTS (SELECT * FROM Completed_Course CC
WHERE CC.student_id = @student_id AND CC.course_id = OPC.course_id)
UNION ALL
SELECT 'Skill', SK.name
FROM Opp_Skill OS
INNER JOIN Skill SK ON SK.skill_id = OS.skill_id
WHERE OS.opp_id = @opp_id
AND NOT EXISTS (SELECT * FROM Student_Skill SS
WHERE SS.student_id = @student_id AND SS.skill_id = OS.skill_id)
)


GO
CREATE FUNCTION RecommendThesisTopics (@student_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT O.opp_id, O.title AS topic, MF.matching_fields, MS.matching_skills,
MF.matching_fields + MS.matching_skills AS match_score,
RANK() OVER (ORDER BY MF.matching_fields + MS.matching_skills DESC) AS recommendation_rank
FROM Opportunity O
INNER JOIN Thesis_Topic TT ON TT.opp_id = O.opp_id
CROSS APPLY (SELECT COUNT(*) AS matching_fields
FROM Opp_Field OF1
INNER JOIN Program_Field PF ON PF.field_id = OF1.field_id
INNER JOIN Student S ON S.program_id = PF.program_id
WHERE OF1.opp_id = O.opp_id AND S.person_id = @student_id) MF
CROSS APPLY (SELECT COUNT(*) AS matching_skills
FROM Opp_Skill OS
INNER JOIN Student_Skill SS ON SS.skill_id = OS.skill_id
WHERE OS.opp_id = O.opp_id AND SS.student_id = @student_id) MS
WHERE O.status = 'Open'
AND CAST(GETDATE() AS DATE) BETWEEN O.app_open_date AND O.app_close_date
AND MF.matching_fields + MS.matching_skills > 0
)


GO
CREATE PROC SubmitApplication
@student_id int, @opp_id int, @info varchar(500)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Student WHERE person_id = @student_id)
PRINT 'Student not found'
ELSE IF NOT EXISTS (SELECT * FROM Opportunity WHERE opp_id = @opp_id)
PRINT 'Opportunity not found'
ELSE IF NOT EXISTS (SELECT * FROM Opportunity WHERE opp_id = @opp_id AND status = 'Open'
AND CAST(GETDATE() AS DATE) BETWEEN app_open_date AND app_close_date)
PRINT 'This opportunity is not open for applications right now'
ELSE IF EXISTS (SELECT * FROM Application WHERE student_id = @student_id AND opp_id = @opp_id)
PRINT 'You have already applied to this opportunity'
ELSE IF dbo.CheckEligibility(@student_id, @opp_id) = 0
PRINT 'You do not meet the eligibility requirements of this opportunity'
ELSE
BEGIN
INSERT INTO Application(app_date, status, decision_date, info, student_id, opp_id)
VALUES(CAST(GETDATE() AS DATE), 'Pending', NULL, @info, @student_id, @opp_id)

PRINT 'APPLICATION SUBMITTED SUCCESSFULLY. APP ID: ' + CAST(SCOPE_IDENTITY() AS VARCHAR(10))
END
END TRY
BEGIN CATCH
PRINT 'ERROR SUBMITTING APPLICATION FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE PROC UploadApplicationDocument
@app_id int, @doc_type varchar(50), @file_ref varchar(300)
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Application WHERE app_id = @app_id)
PRINT 'Application not found'
ELSE IF EXISTS (SELECT * FROM Application WHERE app_id = @app_id AND status = 'Withdrawn')
PRINT 'Documents cannot be added to a withdrawn application'
ELSE IF @doc_type IS NULL OR @file_ref IS NULL
PRINT 'Document type and file reference are required'
ELSE IF EXISTS (SELECT * FROM Application_Document WHERE app_id = @app_id AND doc_type = @doc_type)
BEGIN
UPDATE Application_Document
SET file_ref = @file_ref, upload_date = CAST(GETDATE() AS DATE)
WHERE app_id = @app_id AND doc_type = @doc_type

PRINT 'DOCUMENT REPLACED SUCCESSFULLY'
END
ELSE
BEGIN
INSERT INTO Application_Document(app_id, doc_type, file_ref, upload_date)
VALUES(@app_id, @doc_type, @file_ref, CAST(GETDATE() AS DATE))

PRINT 'DOCUMENT UPLOADED SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR UPLOADING DOCUMENT FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE PROC WithdrawApplication
@app_id int, @student_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Application WHERE app_id = @app_id)
PRINT 'Application not found'
ELSE IF NOT EXISTS (SELECT * FROM Application WHERE app_id = @app_id AND student_id = @student_id)
PRINT 'You can only withdraw your own applications'
ELSE IF NOT EXISTS (SELECT * FROM Application WHERE app_id = @app_id AND status = 'Pending')
PRINT 'Only pending applications can be withdrawn'
ELSE
BEGIN
UPDATE Application
SET status = 'Withdrawn', decision_date = CAST(GETDATE() AS DATE)
WHERE app_id = @app_id

PRINT 'APPLICATION WITHDRAWN SUCCESSFULLY'
END
END TRY
BEGIN CATCH
PRINT 'ERROR WITHDRAWING APPLICATION FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE FUNCTION ViewMyApplications (@student_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT A.app_id, O.title AS opportunity, O.type, A.app_date, A.status,
A.decision_date,
(SELECT MIN(I.[date]) FROM Interview I
WHERE I.app_id = A.app_id AND I.[date] >= CAST(GETDATE() AS DATE)) AS next_interview
FROM Application A
INNER JOIN Opportunity O ON O.opp_id = A.opp_id
WHERE A.student_id = @student_id
)


GO
CREATE FUNCTION ViewMyInterviews (@student_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT I.interview_id, O.title AS opportunity, I.[date], I.[time], I.location_mode,
I.outcome,
CASE WHEN I.[date] >= CAST(GETDATE() AS DATE) THEN 'Upcoming' ELSE 'Past' END AS upcoming_or_past
FROM Interview I
INNER JOIN Application A ON A.app_id = I.app_id
INNER JOIN Opportunity O ON O.opp_id = A.opp_id
WHERE A.student_id = @student_id
)


GO
CREATE FUNCTION HasAcceptedThesis (@student_id INT)
RETURNS BIT
AS
BEGIN
DECLARE @result BIT = 0

IF EXISTS (SELECT * FROM Application A
INNER JOIN Thesis_Topic TT ON TT.opp_id = A.opp_id
WHERE A.student_id = @student_id AND A.status = 'Accepted')
SET @result = 1

RETURN @result
END


GO
CREATE FUNCTION ViewMyParticipations (@student_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT PA.part_id, O.title AS opportunity,
CASE WHEN M.part_id IS NOT NULL THEN 'Mobility'
WHEN PP.part_id IS NOT NULL THEN 'Program Participation'
ELSE 'Participation' END AS participation_type,
PA.start_date, PA.end_date, PA.status AS current_status
FROM Participation PA
INNER JOIN Application A ON A.app_id = PA.app_id
INNER JOIN Opportunity O ON O.opp_id = A.opp_id
LEFT JOIN Mobility M ON M.part_id = PA.part_id
LEFT JOIN Program_Participation PP ON PP.part_id = PA.part_id
WHERE A.student_id = @student_id
)


GO
CREATE FUNCTION ViewMyCourseEquivalencies (@student_id INT)
RETURNS TABLE
AS
RETURN
(
SELECT CE.part_id, CE.host_course_title AS host_course, CE.host_credits,
C.code + ' ' + C.title AS giu_course, CE.transferred_credits, CE.approval_status
FROM Course_Equivalency CE
INNER JOIN Participation PA ON PA.part_id = CE.part_id
INNER JOIN Application A ON A.app_id = PA.app_id
LEFT JOIN Course C ON C.course_id = CE.giu_course_id
WHERE A.student_id = @student_id
)


GO
CREATE FUNCTION BrowseFunding (@type VARCHAR(30))
RETURNS TABLE
AS
RETURN
(
SELECT TOP 100 PERCENT
FO.fund_id, FO.name, FO.agency, FO.amount, FO.deadline, FO.eligibility_conditions
FROM Funding_Opportunity FO
WHERE FO.type = @type
AND FO.status = 'Open'
AND (FO.deadline IS NULL OR FO.deadline >= CAST(GETDATE() AS DATE))
ORDER BY CASE WHEN FO.deadline IS NULL THEN 1 ELSE 0 END, FO.deadline
)
GO


GO

GO


GO
CREATE FUNCTION ViewMyNotifications (@recipient_id INT, @unread_only BIT)
RETURNS TABLE
AS
RETURN
(
SELECT TOP 100 PERCENT
N.notif_id, N.message, N.[timestamp], N.category, N.urgency, N.read_status
FROM Notification N
WHERE N.recipient_id = @recipient_id
AND (ISNULL(@unread_only, 0) = 0 OR ISNULL(N.read_status, 0) = 0)
ORDER BY N.[timestamp] DESC
)
GO

GO
CREATE FUNCTION GetUnreadCount (@recipient_id INT)
RETURNS INT
AS
BEGIN
DECLARE @count INT

SELECT @count = COUNT(*)
FROM Notification
WHERE recipient_id = @recipient_id AND ISNULL(read_status, 0) = 0

RETURN @count
END


GO
CREATE PROC MarkNotificationRead
@notif_id int, @recipient_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Notification WHERE notif_id = @notif_id)
PRINT 'Notification not found'
ELSE IF NOT EXISTS (SELECT * FROM Notification WHERE notif_id = @notif_id AND recipient_id = @recipient_id)
PRINT 'This notification does not belong to you'
ELSE IF EXISTS (SELECT * FROM Notification WHERE notif_id = @notif_id AND read_status = 1)
PRINT 'This notification is already marked as read'
ELSE
BEGIN
UPDATE Notification
SET read_status = 1
WHERE notif_id = @notif_id

PRINT 'NOTIFICATION MARKED AS READ'
END
END TRY
BEGIN CATCH
PRINT 'ERROR MARKING NOTIFICATION FAILED: ' + ERROR_MESSAGE()
END CATCH


GO
CREATE PROC MarkAllNotificationsRead
@recipient_id int
AS
BEGIN TRY
IF NOT EXISTS (SELECT * FROM Person WHERE person_id = @recipient_id)
PRINT 'Person not found'
ELSE
BEGIN
UPDATE Notification
SET read_status = 1
WHERE recipient_id = @recipient_id AND ISNULL(read_status, 0) = 0

PRINT CAST(@@ROWCOUNT AS VARCHAR(10)) + ' NOTIFICATION(S) MARKED AS READ'
END
END TRY
BEGIN CATCH
PRINT 'ERROR MARKING NOTIFICATIONS FAILED: ' + ERROR_MESSAGE()
END CATCH
GO



 





