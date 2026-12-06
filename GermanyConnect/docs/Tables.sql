CREATE TABLE Person (
    person_id INT IDENTITY PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) UNIQUE NOT NULL,
    phone VARCHAR(30),
    account_status VARCHAR(20) DEFAULT 'Active' CHECK (account_status IN ('Active','Inactive','Suspended'))
);

CREATE TABLE Faculty (
    faculty_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description VARCHAR(500)
);

CREATE TABLE University (
    uni_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    country VARCHAR(60),
    city VARCHAR(60),
    description VARCHAR(500)
);

CREATE TABLE Field (
    field_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(500)
);

CREATE TABLE Skill (
    skill_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    description VARCHAR(500)
);

CREATE TABLE Funding_Opportunity (
    fund_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    agency VARCHAR(50),
    type VARCHAR(50),
    amount DECIMAL(12,2),
    deadline DATE,
    eligibility_conditions VARCHAR(500),
    status VARCHAR(20)
);

CREATE TABLE Department (
    dept_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description VARCHAR(500),
    faculty_id INT FOREIGN KEY REFERENCES Faculty(faculty_id) ON DELETE CASCADE
);

CREATE TABLE Partner_University (
    uni_id INT PRIMARY KEY FOREIGN KEY REFERENCES University(uni_id) ON DELETE CASCADE,
    partnership_status VARCHAR(30),
    contact_info VARCHAR(500)
);

CREATE TABLE Partner_Department (
    pdept_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description VARCHAR(500),
    partner_uni_id INT FOREIGN KEY REFERENCES Partner_University(uni_id) ON DELETE CASCADE
);

CREATE TABLE Program (
    program_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    degree_level VARCHAR(50),
    total_credit_hours INT,
    description VARCHAR(500),
    dept_id INT FOREIGN KEY REFERENCES Department(dept_id) ON DELETE CASCADE
);

CREATE TABLE Partner_Program (
    pprog_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    degree_level VARCHAR(50),
    description VARCHAR(500),
    pdept_id INT FOREIGN KEY REFERENCES Partner_Department(pdept_id) ON DELETE CASCADE
);

CREATE TABLE Research_Area (
    area_id INT IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description VARCHAR(500),
    field_id INT FOREIGN KEY REFERENCES Field(field_id) ON DELETE CASCADE
);

CREATE TABLE GIU (
    uni_id INT PRIMARY KEY FOREIGN KEY REFERENCES University(uni_id) ON DELETE CASCADE
);


CREATE TABLE Student (
    person_id INT PRIMARY KEY FOREIGN KEY REFERENCES Person(person_id) ON DELETE CASCADE,
    student_no VARCHAR(20) UNIQUE NOT NULL,
    current_semester INT,
    gpa DECIMAL(5,2),
    language_level VARCHAR(30),
    cv VARCHAR(500),
    program_id INT FOREIGN KEY REFERENCES Program(program_id)
);

CREATE TABLE GIU_Academic (
    person_id INT PRIMARY KEY FOREIGN KEY REFERENCES Person(person_id) ON DELETE CASCADE,
    academic_rank VARCHAR(50),
    dept_id INT FOREIGN KEY REFERENCES Department(dept_id)
);

CREATE TABLE Partner_Professor (
    person_id INT PRIMARY KEY FOREIGN KEY REFERENCES Person(person_id) ON DELETE CASCADE,
    title VARCHAR(50),
    pdept_id INT FOREIGN KEY REFERENCES Partner_Department(pdept_id)
);

CREATE TABLE Company_Rep (
    person_id INT PRIMARY KEY FOREIGN KEY REFERENCES Person(person_id) ON DELETE CASCADE,
    company_name VARCHAR(150),
    sector VARCHAR(100),
    position VARCHAR(100),
    location VARCHAR(100)
);

CREATE TABLE Interviewer (
    interviewer_id INT IDENTITY PRIMARY KEY,
    role VARCHAR(100),
    person_id INT FOREIGN KEY REFERENCES Person(person_id) ON DELETE CASCADE
);


CREATE TABLE Topic_Provider (
    person_id INT PRIMARY KEY FOREIGN KEY REFERENCES Person(person_id) ON DELETE CASCADE
);

CREATE TABLE Notification (
    notif_id INT IDENTITY PRIMARY KEY,
    message VARCHAR(500) NOT NULL,
    timestamp DATETIME ,
    category VARCHAR(50),
    urgency VARCHAR(50),
    read_status BIT DEFAULT 0,
    recipient_id INT FOREIGN KEY REFERENCES Person(person_id) ON DELETE CASCADE
);


CREATE TABLE Course (
    course_id INT  IDENTITY PRIMARY KEY,
    code VARCHAR(50) NOT NULL,
    title VARCHAR(150) NOT NULL,
    credit_hours INT,
    level INT,
    program_id INT FOREIGN KEY REFERENCES Program(program_id) ON DELETE CASCADE
);

CREATE TABLE Cooperation_Agreement (
    agreement_id INT IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    scope VARCHAR(500),
    start_date DATE,
    end_date DATE,
    status VARCHAR(50) CHECK (status IN ('Active','Expired','Terminated')),
    partner_uni_id INT FOREIGN KEY REFERENCES Partner_University(uni_id),
    coordinator_id INT FOREIGN KEY REFERENCES GIU_Academic(person_id),
    CONSTRAINT CK_Agreement_Dates CHECK (end_date >= start_date)
);

CREATE TABLE Mobility_Agreement (
    agreement_id INT PRIMARY KEY FOREIGN KEY REFERENCES Cooperation_Agreement(agreement_id) ON DELETE CASCADE,
    exchange_terms VARCHAR(500),
    double_degree_terms VARCHAR(500),
    seat_quota INT
    CHECK (seat_quota >= 0),
    tuition_arrangement VARCHAR(300)
);

CREATE TABLE Research_Agreement (
    agreement_id INT PRIMARY KEY FOREIGN KEY REFERENCES Cooperation_Agreement(agreement_id) ON DELETE CASCADE,
    ip_terms VARCHAR(500),
    funding_framework VARCHAR(300)
);

CREATE TABLE General_MoU (
    agreement_id INT PRIMARY KEY FOREIGN KEY REFERENCES Cooperation_Agreement(agreement_id) ON DELETE CASCADE,
    intent VARCHAR(500),
    collab_scope VARCHAR(500),
    renewal_terms VARCHAR(300)
);

CREATE TABLE Opportunity (
    opp_id INT IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description VARCHAR(1000),
    type VARCHAR(50),
    status VARCHAR(50) CHECK (status IN ('Open','Closed','Cancelled')) ,
    app_open_date DATE,
    app_close_date DATE,
    capacity INT
    CHECK (capacity >= 0),
    location_mode VARCHAR(50),
    agreement_id INT FOREIGN KEY REFERENCES Cooperation_Agreement(agreement_id),

    offered_by_rep_id INT FOREIGN KEY REFERENCES Company_Rep(person_id),
    CONSTRAINT CK_Opp_Dates CHECK (app_close_date >= app_open_date)
);

CREATE TABLE Thesis_Topic (
    opp_id INT PRIMARY KEY FOREIGN KEY REFERENCES Opportunity(opp_id) ON DELETE CASCADE,
    expected_outcomes VARCHAR(500),
    funding_info VARCHAR(500),
    travel_info VARCHAR(500),
    accommodation_info VARCHAR(500),
    provider_id INT FOREIGN KEY REFERENCES Topic_Provider(person_id),
    supervisor_id INT FOREIGN KEY REFERENCES GIU_Academic(person_id),
    co_supervisor_id INT FOREIGN KEY REFERENCES Partner_Professor(person_id)
);

CREATE TABLE Short_Program (
    opp_id INT PRIMARY KEY FOREIGN KEY REFERENCES Opportunity(opp_id) ON DELETE CASCADE,
    duration VARCHAR(50),
    location VARCHAR(100),
    hosting_arrangements VARCHAR(500),
    host_uni_id INT FOREIGN KEY REFERENCES University(uni_id)
);

CREATE TABLE Mobility_Program (
    opp_id INT PRIMARY KEY FOREIGN KEY REFERENCES Opportunity(opp_id) ON DELETE CASCADE,
    mobility_type VARCHAR(50),
    duration VARCHAR(50),
    sending_uni_id INT FOREIGN KEY REFERENCES University(uni_id),
    host_uni_id INT FOREIGN KEY REFERENCES University(uni_id)
);

CREATE TABLE Application (
    app_id INT IDENTITY PRIMARY KEY,
    app_date DATE ,
    status VARCHAR(50) DEFAULT 'Pending' CHECK (status IN ('Pending','Accepted','Rejected','Withdrawn')),
    decision_date DATE,
    info VARCHAR(500),
    student_id INT FOREIGN KEY REFERENCES Student(person_id),
    opp_id INT FOREIGN KEY REFERENCES Opportunity(opp_id),
    CONSTRAINT UQ_Student_Opp UNIQUE (student_id, opp_id)
);

CREATE TABLE Application_Document (
    app_id INT FOREIGN KEY REFERENCES Application(app_id) ON DELETE CASCADE,
    doc_type VARCHAR(50) NOT NULL,
    file_ref VARCHAR(300) NOT NULL ,
    upload_date DATE ,
    PRIMARY KEY (app_id, doc_type)
);

CREATE TABLE Interview (
    interview_id INT IDENTITY PRIMARY KEY,
    date DATE,
    time TIME,
    location_mode VARCHAR(50),
    outcome VARCHAR(50),
    notes VARCHAR(500),
    app_id INT FOREIGN KEY REFERENCES Application(app_id) ON DELETE CASCADE
);


CREATE TABLE Participation (
    part_id INT IDENTITY PRIMARY KEY,
    status VARCHAR(50),
    start_date DATE,
    end_date DATE,
    app_id INT FOREIGN KEY REFERENCES Application(app_id),
    CONSTRAINT CK_Part_Dates CHECK (end_date >= start_date)
);

CREATE TABLE Mobility (
    part_id INT PRIMARY KEY FOREIGN KEY REFERENCES Participation(part_id) ON DELETE CASCADE,
    pre_travel_status VARCHAR(50),
    during_status VARCHAR(50),
    post_status VARCHAR(50),
    final_outcome VARCHAR(500),
    host_uni_id INT FOREIGN KEY REFERENCES University(uni_id)
);

CREATE TABLE Program_Participation (
    part_id INT PRIMARY KEY FOREIGN KEY REFERENCES Participation(part_id) ON DELETE CASCADE,
    payment_status VARCHAR(50),
    visa_status VARCHAR(50),
    travel_status VARCHAR(50)
);

CREATE TABLE Course_Equivalency (
    part_id INT FOREIGN KEY REFERENCES Mobility(part_id) ON DELETE CASCADE,
    host_course_title VARCHAR(500) NOT NULL,
    host_credits DECIMAL(5,2),
    transferred_credits DECIMAL(5,2),
    approval_status VARCHAR(50),
    giu_course_id INT FOREIGN KEY REFERENCES Course(course_id),
    PRIMARY KEY (part_id, host_course_title)
);

CREATE TABLE Professor_Visit (
    visit_id INT IDENTITY PRIMARY KEY,
    start_date DATE,
    end_date DATE,
    purpose VARCHAR(500),
    travel_arr VARCHAR(500),
    accommodation_arr VARCHAR(500),
    status VARCHAR(50),
    follow_up_report VARCHAR(1000),
    partner_prof_id INT FOREIGN KEY REFERENCES Partner_Professor(person_id),
    host_faculty_id INT FOREIGN KEY REFERENCES Faculty(faculty_id),
    coordinator_id INT FOREIGN KEY REFERENCES GIU_Academic(person_id),
    agreement_id INT FOREIGN KEY REFERENCES Cooperation_Agreement(agreement_id),
    CONSTRAINT CK_Visit_Dates CHECK (end_date >= start_date)
);


CREATE TABLE Agenda_Item (
    visit_id INT FOREIGN KEY REFERENCES Professor_Visit(visit_id) ON DELETE CASCADE,
    seq_no INT NOT NULL,
    activity_type VARCHAR(50),
    title VARCHAR(500),
    date_time DATETIME,
    location VARCHAR(200),
    audience VARCHAR(200),
    PRIMARY KEY (visit_id, seq_no)
);

CREATE TABLE Research_Project (
    project_id INT IDENTITY PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    description VARCHAR(1000),
    status VARCHAR(50) ,
    start_date DATE,
    end_date DATE,
    res_agreement_id INT FOREIGN KEY REFERENCES Research_Agreement(agreement_id),
    CONSTRAINT CK_Project_Dates CHECK (end_date >= start_date)
);

CREATE TABLE Research_Output (
    output_id INT IDENTITY PRIMARY KEY,
    type VARCHAR(50),
    title VARCHAR(200),
    date DATE,
    reference VARCHAR(200),
    status VARCHAR(50),
    project_id INT FOREIGN KEY REFERENCES Research_Project(project_id) ON DELETE CASCADE
);
CREATE TABLE Student_Interest (
    person_id INT FOREIGN KEY REFERENCES Student(person_id) ON DELETE CASCADE,
    interest VARCHAR(100),
    PRIMARY KEY (person_id, interest)
);

CREATE TABLE Prerequisite (
    course_id INT FOREIGN KEY REFERENCES Course(course_id),
    prereq_course_id INT FOREIGN KEY REFERENCES Course(course_id),
    PRIMARY KEY (course_id, prereq_course_id)
);

CREATE TABLE Program_Field (
    program_id INT FOREIGN KEY REFERENCES Program(program_id),
    field_id INT FOREIGN KEY REFERENCES Field(field_id),
    PRIMARY KEY (program_id, field_id)
);

CREATE TABLE Completed_Course (
    student_id INT FOREIGN KEY REFERENCES Student(person_id),
    course_id INT FOREIGN KEY REFERENCES Course(course_id),
    PRIMARY KEY (student_id, course_id)
);

CREATE TABLE Student_Skill (
    student_id INT FOREIGN KEY REFERENCES Student(person_id),
    skill_id INT FOREIGN KEY REFERENCES Skill(skill_id),
    PRIMARY KEY (student_id, skill_id)
);

CREATE TABLE GIU_Interest (
    academic_id INT FOREIGN KEY REFERENCES GIU_Academic(person_id),
    area_id INT FOREIGN KEY REFERENCES Research_Area(area_id),
    PRIMARY KEY (academic_id, area_id)
);

CREATE TABLE PP_Interest (
    partner_prof_id INT FOREIGN KEY REFERENCES Partner_Professor(person_id),
    area_id INT FOREIGN KEY REFERENCES Research_Area(area_id),
    PRIMARY KEY (partner_prof_id, area_id)
);

CREATE TABLE Partner_Program_Field (
    pprog_id INT FOREIGN KEY REFERENCES Partner_Program(pprog_id),
    field_id INT FOREIGN KEY REFERENCES Field(field_id),
    PRIMARY KEY (pprog_id, field_id)
);

CREATE TABLE Mob_Agr_Semester (
    agreement_id INT FOREIGN KEY REFERENCES Mobility_Agreement(agreement_id),
    semester VARCHAR(50),
    PRIMARY KEY (agreement_id, semester)
);

CREATE TABLE Mob_Agr_Program (
    agreement_id INT FOREIGN KEY REFERENCES Mobility_Agreement(agreement_id),
    program_id INT FOREIGN KEY REFERENCES Program(program_id),
    PRIMARY KEY (agreement_id, program_id)
);

CREATE TABLE Res_Agr_Area (
    agreement_id INT FOREIGN KEY REFERENCES Research_Agreement(agreement_id),
    area_id INT FOREIGN KEY REFERENCES Research_Area(area_id),
    PRIMARY KEY (agreement_id, area_id)
);

CREATE TABLE Opp_Language_Req (
    opp_id INT FOREIGN KEY REFERENCES Opportunity(opp_id),
    language_req VARCHAR(50),
    PRIMARY KEY (opp_id, language_req)
);

CREATE TABLE Opp_Relevant_Date (
    opp_id INT FOREIGN KEY REFERENCES Opportunity(opp_id),
    relevant_date DATE,
    PRIMARY KEY (opp_id, relevant_date)
);

CREATE TABLE Opp_Field (
    opp_id INT FOREIGN KEY REFERENCES Opportunity(opp_id),
    field_id INT FOREIGN KEY REFERENCES Field(field_id),
    PRIMARY KEY (opp_id, field_id)
);

CREATE TABLE Opp_Eligible_Program (
    opp_id INT FOREIGN KEY REFERENCES Opportunity(opp_id),
    program_id INT FOREIGN KEY REFERENCES Program(program_id),
    PRIMARY KEY (opp_id, program_id)
);

CREATE TABLE Opp_Prereq_Course (
    opp_id INT FOREIGN KEY REFERENCES Opportunity(opp_id),
    course_id INT FOREIGN KEY REFERENCES Course(course_id),
    PRIMARY KEY (opp_id, course_id)
);

CREATE TABLE Opp_Skill (
    opp_id INT FOREIGN KEY REFERENCES Opportunity(opp_id),
    skill_id INT FOREIGN KEY REFERENCES Skill(skill_id),
    PRIMARY KEY (opp_id, skill_id)
);

CREATE TABLE Thesis_Area (
    opp_id INT FOREIGN KEY REFERENCES Thesis_Topic(opp_id),
    area_id INT FOREIGN KEY REFERENCES Research_Area(area_id),
    PRIMARY KEY (opp_id, area_id)
);


CREATE TABLE Project_Area (
    project_id INT FOREIGN KEY REFERENCES Research_Project(project_id),
    area_id INT FOREIGN KEY REFERENCES Research_Area(area_id),
    PRIMARY KEY (project_id, area_id)
);

CREATE TABLE GIU_Participates (
    academic_id INT FOREIGN KEY REFERENCES GIU_Academic(person_id),
    project_id INT FOREIGN KEY REFERENCES Research_Project(project_id),
    role VARCHAR(50),
    PRIMARY KEY (academic_id, project_id)
);

CREATE TABLE PP_Participates (
    partner_prof_id INT FOREIGN KEY REFERENCES Partner_Professor(person_id),
    project_id INT FOREIGN KEY REFERENCES Research_Project(project_id),
    role VARCHAR(50),
    PRIMARY KEY (partner_prof_id, project_id)
);

CREATE TABLE Project_Targets_Fund (
    project_id INT FOREIGN KEY REFERENCES Research_Project(project_id),
    fund_id INT FOREIGN KEY REFERENCES Funding_Opportunity(fund_id),
    PRIMARY KEY (project_id, fund_id)
);

CREATE TABLE Fund_Supports_Mobility (
    fund_id INT FOREIGN KEY REFERENCES Funding_Opportunity(fund_id),
    part_id INT FOREIGN KEY REFERENCES Mobility(part_id),
    PRIMARY KEY (fund_id, part_id)
);

CREATE TABLE Conducts_Interview(
interviewer_id INT FOREIGN KEY REFERENCES Interviewer(interviewer_id),
interview_id INT FOREIGN KEY REFERENCES Interview(interview_id),
PRIMARY KEY(interview_id,interviewer_id)
);

CREATE TABLE Visit_Outcome (
    visit_id INT FOREIGN KEY REFERENCES Professor_Visit(visit_id) ON DELETE CASCADE,
    outcome VARCHAR(200),
    PRIMARY KEY (visit_id, outcome)
);

CREATE TABLE Project_Deadline (
    project_id INT FOREIGN KEY REFERENCES Research_Project(project_id) ON DELETE CASCADE,
    deadline DATE NOT NULL,
    PRIMARY KEY (project_id, deadline)
);

