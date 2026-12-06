-- Insertions
SET NOCOUNT ON;
GO

-- Faculty
SET IDENTITY_INSERT Faculty ON;
INSERT INTO Faculty (faculty_id, name, description) VALUES
    (1, 'Engineering and Informatics', 'Faculty offering undergraduate computing and engineering programs'),
    (2, 'Management', 'Faculty offering management and business degree programs');
SET IDENTITY_INSERT Faculty OFF;

-- Field
SET IDENTITY_INSERT Field ON;
INSERT INTO Field (field_id, name, description) VALUES
    (1, 'Computer Science', 'Software development, databases, computer networks and information security'),
    (2, 'Business Studies', 'Accounting, management, entrepreneurship and business analytics');
SET IDENTITY_INSERT Field OFF;

-- Funding_Opportunity
SET IDENTITY_INSERT Funding_Opportunity ON;
INSERT INTO Funding_Opportunity (fund_id, name, agency, type, amount, deadline, eligibility_conditions, status) VALUES
    (1, 'Student Exchange Travel Grant', 'GIU International Relations Office', 'Mobility', 15000, '2027-06-01', 'Good academic standing and approved international activity', 'Open'),
    (2, 'Joint Research Initiation Fund', 'GIU International Relations Office', 'Research', 30000, '2027-06-01', 'Good academic standing and approved international activity', 'Open');
SET IDENTITY_INSERT Funding_Opportunity OFF;

-- Person
SET IDENTITY_INSERT Person ON;
INSERT INTO Person (person_id, full_name, email, phone, account_status) VALUES
    (1, 'Mariam Hassan', 'mariam.hassan@students.giu.edu.eg', '+201001243501', 'Active'),
    (2, 'Omar Adel', 'omar.adel@students.giu.edu.eg', '+201006753502', 'Active'),
    (3, 'Laila Mahmoud', 'laila.mahmoud@students.giu.edu.eg', '+201012853503', 'Active'),
    (4, 'Nour Ahmed', 'nour.ahmed@giu.edu.eg', '+201005143504', 'Active'),
    (5, 'Karim Samir', 'karim.samir@giu.edu.eg', '+201119243505', 'Active'),
    (6, 'Sophie Weber', 'sophie.weber@tu-berlin.de', '+493055123506', 'Active'),
    (7, 'Lukas Fischer', 'lukas.fischer@lmu.de', '+498955123507', 'Active'),
    (8, 'Hana Ibrahim', 'hana.ibrahim@deltadigital.com.eg', '+201007843508', 'Active'),
    (9, 'Adam Farouk', 'adam.farouk@berlindatasystems.de', '+493055123509', 'Active'),
    (10, 'Salma Ali', 'salma.ali@students.giu.edu.eg', '+201221843510', 'Active');
SET IDENTITY_INSERT Person OFF;

-- Skill
SET IDENTITY_INSERT Skill ON;
INSERT INTO Skill (skill_id, name, category, description) VALUES
    (1, 'Python', 'Programming', 'Data processing, scripting and software development'),
    (2, 'SQL', 'Database', 'Relational queries, database design and reporting'),
    (3, 'Research Methods', 'Research', 'Literature review, experiment design and technical writing');
SET IDENTITY_INSERT Skill OFF;

-- University
SET IDENTITY_INSERT University ON;
INSERT INTO University (uni_id, name, country, city, description) VALUES
    (1, 'German International University', 'Egypt', 'Cairo', 'University of applied sciences offering engineering, computing and business degrees'),
    (2, 'Technical University of Berlin', 'Germany', 'Berlin', 'Technical university with engineering and computer science departments'),
    (3, 'Ludwig Maximilian University of Munich', 'Germany', 'Munich', 'Research university offering academic programs across several disciplines');
SET IDENTITY_INSERT University OFF;

-- Company_Rep
INSERT INTO Company_Rep (person_id, company_name, sector, position, location) VALUES
    (8, 'Delta Digital Solutions', 'Technology', 'University Relations Manager', 'Cairo'),
    (9, 'Berlin Data Systems', 'Data Analytics', 'University Relations Manager', 'Berlin');

-- Department
SET IDENTITY_INSERT Department ON;
INSERT INTO Department (dept_id, name, description, faculty_id) VALUES
    (1, 'Computer Science', 'Offers undergraduate teaching, laboratory courses and academic advising', 1),
    (2, 'Business Administration', 'Offers undergraduate teaching, laboratory courses and academic advising', 2);
SET IDENTITY_INSERT Department OFF;

-- GIU
INSERT INTO GIU (uni_id) VALUES (1);

-- Interviewer
SET IDENTITY_INSERT Interviewer ON;
INSERT INTO Interviewer (interviewer_id, role, person_id) VALUES
    (1, 'Faculty Selection Committee', 4),
    (2, 'Faculty Selection Committee', 6);
SET IDENTITY_INSERT Interviewer OFF;

-- Notification
SET IDENTITY_INSERT Notification ON;
INSERT INTO Notification (notif_id, message, timestamp, category, urgency, read_status, recipient_id) VALUES (1, 'Welcome to GIU Germany Connect. Please complete your academic profile before applying.', '2026-11-01T09:00:00', 'General', 'Low', 0, 1);
SET IDENTITY_INSERT Notification OFF;

-- Partner_University
INSERT INTO Partner_University (uni_id, partnership_status, contact_info) VALUES
    (2, 'Active', 'international.office@tu-berlin.de'),
    (3, 'Active', 'global.partnerships@lmu.de');

-- Research_Area
SET IDENTITY_INSERT Research_Area ON;
INSERT INTO Research_Area (area_id, name, description, field_id) VALUES
    (1, 'Information Security', 'Network protection, secure systems and digital forensics', 1),
    (2, 'AI and Data Science', 'Machine learning, data mining and responsible AI applications', 1);
SET IDENTITY_INSERT Research_Area OFF;

-- Topic_Provider
INSERT INTO Topic_Provider (person_id) VALUES
    (4),
    (6),
    (8);

-- GIU_Academic
INSERT INTO GIU_Academic (person_id, academic_rank, dept_id) VALUES
    (4, 'Associate Professor', 1),
    (5, 'Assistant Professor', 1);

-- Partner_Department
SET IDENTITY_INSERT Partner_Department ON;
INSERT INTO Partner_Department (pdept_id, name, description, partner_uni_id) VALUES
    (1, 'Informatics', 'Offers lectures, research seminars and courses for exchange students', 2),
    (2, 'Engineering', 'Offers lectures, research seminars and courses for exchange students', 3);
SET IDENTITY_INSERT Partner_Department OFF;

-- Program
SET IDENTITY_INSERT Program ON;
INSERT INTO Program (program_id, name, degree_level, total_credit_hours, description, dept_id) VALUES
    (1, 'Cybersecurity', 'Bachelor', 180, 'Undergraduate degree with coursework, laboratory classes and a final-year project', 1),
    (2, 'Business Informatics', 'Bachelor', 180, 'Undergraduate degree with coursework, laboratory classes and a final-year project', 2);
SET IDENTITY_INSERT Program OFF;

-- Cooperation_Agreement
SET IDENTITY_INSERT Cooperation_Agreement ON;
INSERT INTO Cooperation_Agreement (agreement_id, title, scope, start_date, end_date, status, partner_uni_id, coordinator_id) VALUES
    (1, 'GIU - Berlin Student Mobility Agreement', 'Student exchange, joint seminars and credit recognition', '2026-01-01', '2028-12-31', 'Active', 2, 4),
    (2, 'GIU - Berlin Cybersecurity Research Partnership', 'Joint research on secure systems, academic publications and thesis supervision', '2026-01-01', '2028-12-31', 'Active', 2, 4),
    (3, 'GIU - Munich Academic Cooperation Memorandum', 'Visiting lectures, shared workshops and academic cooperation', '2026-01-01', '2028-12-31', 'Active', 3, 5);
SET IDENTITY_INSERT Cooperation_Agreement OFF;

-- Course
SET IDENTITY_INSERT Course ON;
INSERT INTO Course (course_id, code, title, credit_hours, level, program_id) VALUES
    (1, 'CS101', 'Programming Fundamentals', 3, 1, 1),
    (2, 'CS201', 'Database Systems', 3, 2, 1),
    (3, 'BS101', 'Principles of Management', 3, 1, 2);
SET IDENTITY_INSERT Course OFF;

-- GIU_Interest
INSERT INTO GIU_Interest (academic_id, area_id) VALUES
    (4, 1),
    (5, 2);

-- Partner_Professor
INSERT INTO Partner_Professor (person_id, title, pdept_id) VALUES
    (6, 'Professor', 1),
    (7, 'Dr.', 2);

-- Partner_Program
SET IDENTITY_INSERT Partner_Program ON;
INSERT INTO Partner_Program (pprog_id, name, degree_level, description, pdept_id) VALUES
    (1, 'Computer Science and Information Systems', 'Bachelor', 'Undergraduate modules open to eligible international exchange students', 1),
    (2, 'Data Science and Engineering', 'Bachelor', 'Undergraduate modules open to eligible international exchange students', 2);
SET IDENTITY_INSERT Partner_Program OFF;

-- Program_Field
INSERT INTO Program_Field (program_id, field_id) VALUES (1, 1);

-- Student
INSERT INTO Student (person_id, student_no, current_semester, gpa, language_level, cv, program_id) VALUES
    (1, 'S2026001', 5, 3.5, 'B2', '/students/S2026001/cv.pdf', 1),
    (2, 'S2026002', 6, 3.2, 'B1', '/students/S2026002/cv.pdf', 1),
    (3, 'S2026003', 4, 3.7, 'B2', '/students/S2026003/cv.pdf', 2),
    (10, 'S2026010', 7, 3.1, 'B1', '/students/S2026010/cv.pdf', 1);

-- Completed_Course
INSERT INTO Completed_Course (student_id, course_id) VALUES
    (1, 1),
    (2, 1);

-- General_MoU
INSERT INTO General_MoU (agreement_id, intent, collab_scope, renewal_terms) VALUES (3, 'Develop long-term academic cooperation and staff exchanges', 'Joint workshops, student mobility and curriculum development', 'Renewable by mutual written agreement every two years');

-- Mobility_Agreement
INSERT INTO Mobility_Agreement (agreement_id, exchange_terms, double_degree_terms, seat_quota, tuition_arrangement) VALUES (1, 'One semester of full-time study at the host university', 'Subject to separate degree equivalency agreement', 10, 'Students pay tuition to their home university');

-- Opportunity
SET IDENTITY_INSERT Opportunity ON;
INSERT INTO Opportunity (opp_id, title, description, type, status, app_open_date, app_close_date, capacity, location_mode, agreement_id, offered_by_rep_id) VALUES
    (1, 'Privacy-Preserving Threat Detection for Campus Networks', 'Develop and evaluate an intrusion detection method that limits exposure of personal network data', 'Thesis Topic', 'Open', '2026-01-01', '2027-12-31', 4, 'Hybrid', 1, NULL),
    (2, 'Spring Semester Exchange in Berlin', 'One-semester exchange with approved computer science modules and credit transfer', 'Mobility Program', 'Open', '2026-01-01', '2027-12-31', 3, 'Hybrid', 1, NULL),
    (3, 'Applied Cybersecurity Summer School', 'Two-week practical program covering web security, threat analysis and incident response', 'Short Program', 'Open', '2026-01-01', '2027-12-31', 6, 'Hybrid', 1, NULL),
    (4, 'Cybersecurity Analyst Internship in Berlin', 'Supervised industry placement focused on log analysis, alert triage and reporting', 'Placement', 'Open', '2026-01-01', '2027-12-31', 5, 'Hybrid', 1, NULL),
    (5, 'Explainable AI for Security Incident Prioritization', 'Investigate interpretable machine-learning techniques for ranking security alerts', 'Thesis Topic', 'Open', '2026-01-01', '2027-12-31', 2, 'Hybrid', 2, NULL);
SET IDENTITY_INSERT Opportunity OFF;

-- PP_Interest
INSERT INTO PP_Interest (partner_prof_id, area_id) VALUES
    (6, 1),
    (7, 2);

-- Partner_Program_Field
INSERT INTO Partner_Program_Field (pprog_id, field_id) VALUES (1, 1);

-- Prerequisite
INSERT INTO Prerequisite (course_id, prereq_course_id) VALUES (2, 1);

-- Professor_Visit
SET IDENTITY_INSERT Professor_Visit ON;
INSERT INTO Professor_Visit (visit_id, start_date, end_date, purpose, travel_arr, accommodation_arr, status, follow_up_report, partner_prof_id, host_faculty_id, coordinator_id, agreement_id) VALUES
    (1, '2027-02-10', '2027-02-12', 'Network security guest lectures and supervision planning', 'Return flight and airport transfer arranged by host office', 'University guest accommodation', 'Planned', NULL, 6, 1, 4, 1),
    (2, '2027-03-10', '2027-03-12', 'AI research workshop and curriculum discussion', 'Return flight and airport transfer arranged by host office', 'University guest accommodation', 'Planned', NULL, 7, 1, 5, 3);
SET IDENTITY_INSERT Professor_Visit OFF;

-- Research_Agreement
INSERT INTO Research_Agreement (agreement_id, ip_terms, funding_framework) VALUES (2, 'Background IP stays with its owner; jointly developed results are shared', 'Institutional contribution and jointly submitted external grants');

-- Student_Interest
INSERT INTO Student_Interest (person_id, interest) VALUES
    (1, 'Security'),
    (2, 'Machine Learning');

-- Student_Skill
INSERT INTO Student_Skill (student_id, skill_id) VALUES
    (1, 1),
    (2, 2);

-- Agenda_Item
INSERT INTO Agenda_Item (visit_id, seq_no, activity_type, title, date_time, location, audience) VALUES
    (1, 1, 'Seminar', 'Guest Lecture on Network Intrusion Detection', '2027-02-10T10:00:00', 'GIU Auditorium B', 'Cybersecurity students'),
    (1, 2, 'Meeting', 'Joint Thesis Supervision Planning', '2027-02-11T11:30:00', 'GIU Faculty Meeting Room', 'Academic supervisors'),
    (2, 1, 'Workshop', 'Applied Machine Learning Research Workshop', '2027-03-11T14:00:00', 'GIU Computing Lab 3', 'Faculty and graduate researchers');

-- Application
SET IDENTITY_INSERT Application ON;
INSERT INTO Application (app_id, app_date, status, decision_date, info, student_id, opp_id) VALUES
    (1, '2026-11-01', 'Accepted', '2026-11-05', 'Transcript, CV and statement of purpose reviewed by the selection committee', 1, 1),
    (2, '2026-11-01', 'Accepted', '2026-11-05', 'Transcript, CV and statement of purpose reviewed by the selection committee', 2, 2),
    (3, '2026-11-01', 'Pending', NULL, 'Transcript, CV and statement of purpose reviewed by the selection committee', 3, 3),
    (4, '2026-11-01', 'Pending', NULL, 'Transcript, CV and statement of purpose reviewed by the selection committee', 1, 3),
    (5, '2026-11-01', 'Pending', NULL, 'Transcript, CV and statement of purpose reviewed by the selection committee', 2, 4),
    (6, '2026-11-01', 'Pending', NULL, 'Transcript, CV and statement of purpose reviewed by the selection committee', 10, 5),
    (7, '2026-11-01', 'Rejected', '2026-11-05', 'Transcript, CV and statement of purpose reviewed by the selection committee', 3, 2),
    (8, '2026-11-01', 'Pending', NULL, 'Transcript, CV and statement of purpose reviewed by the selection committee', 10, 2),
    (9, '2026-11-01', 'Accepted', '2026-11-05', 'Submitted portfolio and motivation statement', 2, 3);
SET IDENTITY_INSERT Application OFF;

-- Mob_Agr_Program
INSERT INTO Mob_Agr_Program (agreement_id, program_id) VALUES (1, 1);

-- Mob_Agr_Semester
INSERT INTO Mob_Agr_Semester (agreement_id, semester) VALUES (1, 'Winter 2027');

-- Mobility_Program
INSERT INTO Mobility_Program (opp_id, mobility_type, duration, sending_uni_id, host_uni_id) VALUES (2, 'Exchange', '1 semester', 1, 2);

-- Opp_Eligible_Program
INSERT INTO Opp_Eligible_Program (opp_id, program_id) VALUES
    (2, 1),
    (4, 2);

-- Opp_Field
INSERT INTO Opp_Field (opp_id, field_id) VALUES (1, 1);

-- Opp_Language_Req
INSERT INTO Opp_Language_Req (opp_id, language_req) VALUES (2, 'B2');

-- Opp_Prereq_Course
INSERT INTO Opp_Prereq_Course (opp_id, course_id) VALUES (2, 1);

-- Opp_Relevant_Date
INSERT INTO Opp_Relevant_Date (opp_id, relevant_date) VALUES (2, '2027-02-01');

-- Opp_Skill
INSERT INTO Opp_Skill (opp_id, skill_id) VALUES (4, 1);

-- Res_Agr_Area
INSERT INTO Res_Agr_Area (agreement_id, area_id) VALUES (2, 1);

-- Research_Project
SET IDENTITY_INSERT Research_Project ON;
INSERT INTO Research_Project (project_id, title, description, status, start_date, end_date, res_agreement_id) VALUES (1, 'Privacy-Aware Campus Network Monitoring', 'Researching privacy-preserving analytics for university network monitoring', 'Active', '2026-09-01', '2028-06-01', 2);
SET IDENTITY_INSERT Research_Project OFF;

-- Short_Program
INSERT INTO Short_Program (opp_id, duration, location, hosting_arrangements, host_uni_id) VALUES (3, '2 weeks', 'Berlin', 'Partner housing', 2);

-- Thesis_Topic
INSERT INTO Thesis_Topic (opp_id, expected_outcomes, funding_info, travel_info, accommodation_info, provider_id, supervisor_id, co_supervisor_id) VALUES
    (1, 'Working software prototype, evaluation report and thesis dissertation', 'Eligible for departmental research assistantship', 'One research visit to Berlin may be arranged', 'Shared university housing can be requested', 4, 4, 6),
    (5, 'Working software prototype, evaluation report and thesis dissertation', 'Eligible for departmental research assistantship', 'One research visit to Berlin may be arranged', 'Shared university housing can be requested', 6, 5, NULL);

-- Visit_Outcome
INSERT INTO Visit_Outcome (visit_id, outcome) VALUES (1, 'Proposed joint thesis supervision plan submitted for faculty approval');

-- Application_Document
INSERT INTO Application_Document (app_id, doc_type, file_ref, upload_date) VALUES
    (1, 'CV', '/applications/1/cv.pdf', '2026-11-01'),
    (2, 'Transcript', '/applications/2/transcript.pdf', '2026-11-01'),
    (3, 'CV', '/applications/3/cv.pdf', '2026-11-01');

-- GIU_Participates
INSERT INTO GIU_Participates (academic_id, project_id, role) VALUES (4, 1, 'Principal Investigator');

-- Interview
SET IDENTITY_INSERT Interview ON;
INSERT INTO Interview (interview_id, date, time, location_mode, outcome, notes, app_id) VALUES
    (1, '2026-11-03', '11:00:00', 'Online', 'Passed', 'Student demonstrated strong research motivation', 1),
    (2, '2026-11-04', '14:00:00', 'Online', 'Passed', 'Student meets exchange language requirements', 2);
SET IDENTITY_INSERT Interview OFF;

-- PP_Participates
INSERT INTO PP_Participates (partner_prof_id, project_id, role) VALUES (6, 1, 'Co-Investigator');

-- Participation
SET IDENTITY_INSERT Participation ON;
INSERT INTO Participation (part_id, status, start_date, end_date, app_id) VALUES
    (1, 'Active', '2027-02-01', '2027-07-31', 1),
    (2, 'Active', '2027-03-01', '2027-07-31', 2),
    (3, 'Active', '2027-07-05', '2027-07-16', 9);
SET IDENTITY_INSERT Participation OFF;

-- Project_Area
INSERT INTO Project_Area (project_id, area_id) VALUES (1, 1);

-- Project_Deadline
INSERT INTO Project_Deadline (project_id, deadline) VALUES (1, '2027-04-01');

-- Project_Targets_Fund
INSERT INTO Project_Targets_Fund (project_id, fund_id) VALUES (1, 2);

-- Research_Output
SET IDENTITY_INSERT Research_Output ON;
INSERT INTO Research_Output (output_id, type, title, date, reference, status, project_id) VALUES (1, 'Technical Report', 'Privacy-Aware Monitoring for University Networks', '2026-11-10', 'GIU-RP-2026-014', 'Under Review', 1);
SET IDENTITY_INSERT Research_Output OFF;

-- Thesis_Area
INSERT INTO Thesis_Area (opp_id, area_id) VALUES (1, 1);

-- Conducts_Interview
INSERT INTO Conducts_Interview (interviewer_id, interview_id) VALUES (1, 1);

-- Mobility
INSERT INTO Mobility (part_id, pre_travel_status, during_status, post_status, final_outcome, host_uni_id) VALUES (2, 'In Progress', 'Not Started', 'Pending', 'Scheduled to depart in March 2027', 2);

-- Program_Participation
INSERT INTO Program_Participation (part_id, payment_status, visa_status, travel_status) VALUES (3, 'Scholarship Approved', 'Not Required', 'Not Booked');

-- Course_Equivalency
INSERT INTO Course_Equivalency (part_id, host_course_title, host_credits, transferred_credits, approval_status, giu_course_id) VALUES (2, 'Database Fundamentals', 5, 3, 'Approved', 2);

-- Fund_Supports_Mobility
INSERT INTO Fund_Supports_Mobility (fund_id, part_id) VALUES (1, 2);

