-- CourseLaneDB unified schema and demo seed data.
-- Run against a local MySQL 8+ server. Drops and recreates CourseLaneDB.

DROP DATABASE IF EXISTS CourseLaneDB;
CREATE DATABASE CourseLaneDB;
USE CourseLaneDB;

CREATE TABLE Term (
    year INT NOT NULL,
    semester VARCHAR(10) NOT NULL,
    start_date DATE,
    end_date DATE,
    PRIMARY KEY (year, semester)
);

CREATE TABLE Course (
    subject_code VARCHAR(10) NOT NULL,
    course_number VARCHAR(10) NOT NULL,
    title VARCHAR(100) NOT NULL,
    units INT NOT NULL,
    description TEXT,
    requirement_category VARCHAR(30),
    PRIMARY KEY (subject_code, course_number)
);

CREATE TABLE Professor (
    professor_id INT NOT NULL AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (professor_id)
);

CREATE TABLE DegreeProgram (
    program_id INT NOT NULL AUTO_INCREMENT,
    program_name VARCHAR(100) NOT NULL UNIQUE,
    degree_type VARCHAR(30) NOT NULL,
    total_units INT NOT NULL,
    PRIMARY KEY (program_id)
);

CREATE TABLE Student (
    student_id INT NOT NULL AUTO_INCREMENT,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'student',
    major VARCHAR(100) DEFAULT 'Computer Science',
    degree_program_id INT,
    preferred_credits_per_term INT,
    grad_year INT,
    grad_semester VARCHAR(10),
    PRIMARY KEY (student_id),
    FOREIGN KEY (degree_program_id) REFERENCES DegreeProgram(program_id),
    FOREIGN KEY (grad_year, grad_semester) REFERENCES Term(year, semester)
);

CREATE TABLE Roadmap (
    student_id INT NOT NULL,
    roadmap_name VARCHAR(50) NOT NULL,
    PRIMARY KEY (student_id, roadmap_name),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE
);

CREATE TABLE Section (
    subject_code VARCHAR(10) NOT NULL,
    course_number VARCHAR(10) NOT NULL,
    year INT NOT NULL,
    semester VARCHAR(10) NOT NULL,
    section_number VARCHAR(5) NOT NULL,
    professor_id INT NOT NULL,
    meeting_days VARCHAR(10),
    start_time TIME,
    end_time TIME,
    capacity INT,
    seats_available INT,
    PRIMARY KEY (subject_code, course_number, year, semester, section_number),
    UNIQUE KEY uq_section_review_target
(subject_code, course_number, year, semester, section_number, professor_id),
    FOREIGN KEY (subject_code, course_number) REFERENCES Course(subject_code, course_number),
    FOREIGN KEY (year, semester) REFERENCES Term(year, semester),
    FOREIGN KEY (professor_id) REFERENCES Professor(professor_id)
);

-- Reviews identify the exact taught section. The composite foreign key prevents a
-- review for a professor/course/term combination that was never actually taught.
CREATE TABLE Review (
    review_id INT NOT NULL AUTO_INCREMENT,
    professor_id INT NOT NULL,
    subject_code VARCHAR(10) NOT NULL,
    course_number VARCHAR(10) NOT NULL,
    year INT NOT NULL,
    semester VARCHAR(10) NOT NULL,
    section_number VARCHAR(5) NOT NULL,
    quality_rating DECIMAL(2,1),
    difficulty_rating DECIMAL(2,1),
    workload_hours DECIMAL(4,1),
    review_text TEXT,
    review_date DATE,
    is_visible TINYINT(1) NOT NULL DEFAULT 1,
    flagged TINYINT(1) NOT NULL DEFAULT 0,
    PRIMARY KEY (review_id),
    FOREIGN KEY (subject_code, course_number, year, semester, section_number, professor_id)
        REFERENCES Section(subject_code, course_number, year, semester, section_number, professor_id)
);

CREATE TABLE Takes (
    student_id INT NOT NULL,
    subject_code VARCHAR(10) NOT NULL,
    course_number VARCHAR(10) NOT NULL,
    year INT NOT NULL,
    semester VARCHAR(10) NOT NULL,
    section_number VARCHAR(5) NOT NULL,
    status VARCHAR(20),
    grade VARCHAR(5),
    PRIMARY KEY (student_id, subject_code, course_number, year, semester, section_number),
    FOREIGN KEY (student_id) REFERENCES Student(student_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_code, course_number, year, semester, section_number)
        REFERENCES Section(subject_code, course_number, year, semester, section_number)
);

CREATE TABLE Requires (
    subject_code VARCHAR(10) NOT NULL,
    course_number VARCHAR(10) NOT NULL,
    prereq_subject_code VARCHAR(10) NOT NULL,
    prereq_course_number VARCHAR(10) NOT NULL,
    minimum_grade VARCHAR(5),
    alternative_group INT,
    PRIMARY KEY (subject_code, course_number, prereq_subject_code, prereq_course_number),
    FOREIGN KEY (subject_code, course_number) REFERENCES Course(subject_code, course_number),
    FOREIGN KEY (prereq_subject_code, prereq_course_number) REFERENCES Course(subject_code, course_number)
);

CREATE TABLE Plans (
    student_id INT NOT NULL,
    roadmap_name VARCHAR(50) NOT NULL,
    subject_code VARCHAR(10) NOT NULL,
    course_number VARCHAR(10) NOT NULL,
    year INT NOT NULL,
    semester VARCHAR(10) NOT NULL,
    PRIMARY KEY (student_id, roadmap_name, subject_code, course_number),
    FOREIGN KEY (student_id, roadmap_name) REFERENCES Roadmap(student_id, roadmap_name) ON DELETE CASCADE,
    FOREIGN KEY (subject_code, course_number) REFERENCES Course(subject_code, course_number),
    FOREIGN KEY (year, semester) REFERENCES Term(year, semester)
);

CREATE TABLE ProgramRequirement (
    requirement_id INT NOT NULL AUTO_INCREMENT,
    program_id INT NOT NULL,
    category VARCHAR(50) NOT NULL,
    subject_code VARCHAR(10),
    course_number VARCHAR(10),
    required_units INT NOT NULL,
    min_grade VARCHAR(5) DEFAULT 'C',
    PRIMARY KEY (requirement_id),
    UNIQUE KEY uq_program_req (program_id, category, subject_code, course_number),
    FOREIGN KEY (program_id) REFERENCES DegreeProgram(program_id) ON DELETE CASCADE,
    FOREIGN KEY (subject_code, course_number) REFERENCES Course(subject_code, course_number)
);

-- ============ TERMS ============
INSERT INTO Term (year, semester, start_date, end_date) VALUES
(2024, 'Spring', '2024-01-22', '2024-05-17'), (2024, 'Fall',   '2024-08-19', '2024-12-13'), (2025, 'Spring', '2025-01-21', '2025-05-16'), (2025, 'Fall',   '2025-08-18', '2025-12-12'),
(2026, 'Spring', '2026-01-20', '2026-05-15'), (2026, 'Fall',   '2026-08-17', '2026-12-11'), (2027, 'Spring', '2027-01-19', '2027-05-14'), (2027, 'Fall',   '2027-08-16', '2027-12-10'),
(2028, 'Spring', '2028-01-18', '2028-05-12'), (2028, 'Fall',   '2028-08-21', '2028-12-15'), (2029, 'Spring', '2029-01-17', '2029-05-11'), (2029, 'Fall',   '2029-08-20', '2029-12-14');

-- ============ COURSES ============
INSERT INTO Course (subject_code, course_number, title, units, description, requirement_category) VALUES
('CS', '46A', 'Introduction to Programming', 3, 'First course in programming using an object-oriented language.', 'Required'), ('CS', '46B', 'Data Structures', 3, 'Arrays, lists, stacks, queues, trees, hashing, and algorithmic problem solving.', 'Required'), ('MATH', '30', 'Calculus I', 3, 'Limits, derivatives, and applications of differentiation.', 'Supporting'), ('MATH', '42', 'Discrete Mathematics', 3, 'Logic, proofs, sets, relations, graphs, and combinatorics for computer science.', 'Supporting'),
('PHYS', '50', 'General Physics I', 4, 'Mechanics, motion, energy, and introductory laboratory work.', 'Supporting'), ('CS', '146', 'Data Structures and Algorithms', 3, 'Covers core data structures and algorithm analysis.', 'Required'), ('CS', '149', 'Operating Systems', 3, 'Introduction to operating system concepts.', 'Required'), ('CS', '151', 'Object-Oriented Design', 3, 'Software design using OOP principles.', 'Required'),
('CS', '152', 'Programming Paradigms', 3, 'Survey of programming language paradigms.', 'Required'), ('CS', '153', 'Compiler Design', 3, 'Introduction to compiler construction.', 'Elective'), ('CS', '154', 'Formal Languages and Computability', 3, 'Automata theory and computability.', 'Required'), ('CS', '157A', 'Database Management Systems I', 3, 'Relational database design and SQL.', 'Required'),
('CS', '157B', 'Database Management Systems II', 3, 'Advanced database topics and application development.', 'Elective'), ('CS', '160', 'Software Engineering', 3, 'Software development lifecycle and project management.', 'Required'), ('CS', '166', 'Information Security', 3, 'Principles of computer and network security.', 'Elective'), ('CS', '170', 'Machine Learning', 3, 'Introduction to machine learning models and applications.', 'Elective');

-- ============ PROFESSORS ============
INSERT INTO Professor (professor_id, first_name, last_name) VALUES
(1, 'Ching-seh', 'Wu'), (2, 'William', 'Andreopoulos'), (3, 'Paul', 'Sanghera'), (4, 'Thomas', 'Austin'),
(5, 'Sami', 'Khuri'), (6, 'Suneuy', 'Kim'), (7, 'Fabio', 'Di Troia'), (8, 'Robert', 'Chun'),
(9, 'Katerina', 'Potika'), (10, 'Jon', 'Pearce'), (11, 'Nada', 'Nachiappan'), (12, 'Melody', 'Moh');

-- ============ DEGREE PROGRAMS ============
INSERT INTO DegreeProgram (program_id, program_name, degree_type, total_units) VALUES
(1, 'Computer Science Major Requirements', 'BS', 39), (2, 'Software Engineering Major Requirements', 'BS', 36);

INSERT INTO ProgramRequirement (program_id, category, subject_code, course_number, required_units, min_grade) VALUES
(1, 'CS Core', 'CS', '46A', 3, 'C'), (1, 'CS Core', 'CS', '46B', 3, 'C'), (1, 'Supporting', 'MATH', '30', 3, 'C'), (1, 'Supporting', 'MATH', '42', 3, 'C'),
(1, 'CS Core', 'CS', '146', 3, 'C'), (1, 'CS Core', 'CS', '149', 3, 'C'), (1, 'CS Core', 'CS', '151', 3, 'C'), (1, 'CS Core', 'CS', '152', 3, 'C'),
(1, 'CS Core', 'CS', '154', 3, 'C'), (1, 'CS Core', 'CS', '157A', 3, 'C'), (1, 'CS Core', 'CS', '160', 3, 'C'), (1, 'Elective', NULL, NULL, 6, 'C'),
(2, 'CS Core', 'CS', '46A', 3, 'C'), (2, 'CS Core', 'CS', '46B', 3, 'C'), (2, 'CS Core', 'CS', '146', 3, 'C'), (2, 'CS Core', 'CS', '151', 3, 'C'),
(2, 'CS Core', 'CS', '160', 3, 'C'), (2, 'Elective', NULL, NULL, 9, 'C');

-- ============ STUDENTS ============
-- Demo student password: password123. Demo admin password: admin123.
INSERT INTO Student (student_id, first_name, last_name, email, password_hash, role, major, degree_program_id, preferred_credits_per_term, grad_year, grad_semester) VALUES
(1, 'Maria', 'Lopez', 'maria.lopez@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Computer Science', 1, 15, 2028, 'Spring'), (2, 'James', 'Chen', 'james.chen@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Computer Science', 1, 12, 2028, 'Fall'), (3, 'Aisha', 'Khan', 'aisha.khan@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Computer Science', 1, 16, 2027, 'Fall'), (4, 'David', 'Kim', 'david.kim@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Computer Science', 1, 14, 2028, 'Spring'),
(5, 'Sofia', 'Garcia', 'sofia.garcia@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Computer Science', 1, 15, 2028, 'Fall'), (6, 'Ethan', 'Nguyen', 'ethan.nguyen@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Computer Science', 1, 13, 2029, 'Spring'), (7, 'Olivia', 'Patel', 'olivia.patel@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Computer Science', 1, 15, 2027, 'Fall'), (8, 'Noah', 'Brown', 'noah.brown@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Computer Science', 1, 12, 2028, 'Fall'),
(9, 'Grace', 'Martinez', 'grace.martinez@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Computer Science', 1, 16, 2028, 'Spring'), (10, 'Liam', 'Davis', 'liam.davis@sjsu.edu', '$2a$10$EW1f8tdXJkvvNmCqi3YP6.5Rw4S/iW3ahDKJMzE0gxD2WYYMgpT5.', 'student', 'Software Engineering', 2, 14, 2028, 'Fall'), (11, 'Admin', 'User', 'admin@courselane.edu', '$2a$10$Ge7HBT.6HcRvOQmtdMI4WufOxDKboH1sH9r/ra4G1xWlZ547cSmSu', 'admin', 'Computer Science', 1, NULL, NULL, NULL);

-- ============ ROADMAPS ============
INSERT INTO Roadmap (student_id, roadmap_name) VALUES
(1, 'Main Plan'), (1, 'Backup Plan'), (2, 'Main Plan'), (3, 'Fast Track'), (4, 'Main Plan'), (5, 'Main Plan'), (6, 'Grad School Prep'), (7, 'Main Plan'), (8, 'Main Plan'), (9, 'Main Plan');

-- ============ SECTIONS ============
INSERT INTO Section (subject_code, course_number, year, semester, section_number, professor_id, meeting_days, start_time, end_time, capacity, seats_available) VALUES
('CS', '46A', 2024, 'Fall', '01', 10, 'MW', '09:00:00', '10:15:00', 45, 0), ('CS', '46A', 2025, 'Spring', '01', 10, 'TR', '10:30:00', '11:45:00', 45, 0), ('CS', '46A', 2025, 'Fall', '01', 11, 'MW', '12:00:00', '13:15:00', 45, 2), ('CS', '46A', 2026, 'Spring', '01', 10, 'TR', '09:00:00', '10:15:00', 45, 5),
('CS', '46B', 2025, 'Spring', '01', 11, 'MW', '10:30:00', '11:45:00', 40, 0), ('CS', '46B', 2025, 'Fall', '01', 10, 'TR', '13:30:00', '14:45:00', 40, 0), ('CS', '46B', 2026, 'Spring', '01', 11, 'MW', '09:00:00', '10:15:00', 40, 4), ('MATH', '30', 2024, 'Fall', '01', 12, 'MWF', '08:00:00', '09:10:00', 50, 0),
('MATH', '30', 2025, 'Spring', '01', 12, 'MWF', '10:30:00', '11:40:00', 50, 0), ('MATH', '30', 2026, 'Spring', '01', 12, 'MWF', '12:00:00', '13:10:00', 50, 8), ('MATH', '42', 2024, 'Fall', '01', 5, 'TR', '12:00:00', '13:15:00', 45, 0), ('MATH', '42', 2025, 'Fall', '01', 5, 'MW', '15:00:00', '16:15:00', 45, 0),
('MATH', '42', 2026, 'Spring', '01', 5, 'TR', '15:00:00', '16:15:00', 45, 6), ('PHYS', '50', 2025, 'Fall', '01', 12, 'MW', '18:00:00', '19:15:00', 35, 0), ('PHYS', '50', 2026, 'Spring', '01', 12, 'TR', '18:00:00', '19:15:00', 35, 10), ('CS', '146', 2024, 'Fall', '01', 1, 'MW', '09:00:00', '10:15:00', 40, 0),
('CS', '146', 2025, 'Spring', '01', 1, 'TR', '10:30:00', '11:45:00', 40, 0), ('CS', '146', 2025, 'Fall', '01', 1, 'MW', '12:00:00', '13:15:00', 40, 0), ('CS', '146', 2026, 'Spring', '01', 1, 'TR', '09:00:00', '10:15:00', 40, 2), ('CS', '146', 2026, 'Fall', '01', 1, 'MW', '10:30:00', '11:45:00', 40, 3),
('CS', '149', 2025, 'Fall', '01', 4, 'TR', '13:30:00', '14:45:00', 40, 0), ('CS', '149', 2026, 'Spring', '01', 4, 'MW', '13:30:00', '14:45:00', 40, 5), ('CS', '149', 2026, 'Fall', '01', 4, 'TR', '15:00:00', '16:15:00', 40, 5), ('CS', '151', 2024, 'Spring', '01', 2, 'MW', '10:30:00', '11:45:00', 40, 0),
('CS', '151', 2024, 'Fall', '01', 2, 'TR', '12:00:00', '13:15:00', 40, 0), ('CS', '151', 2025, 'Spring', '01', 2, 'MW', '13:30:00', '14:45:00', 40, 0), ('CS', '151', 2025, 'Fall', '01', 2, 'TR', '15:00:00', '16:15:00', 40, 0), ('CS', '151', 2026, 'Spring', '01', 2, 'MW', '09:00:00', '10:15:00', 40, 1),
('CS', '151', 2026, 'Fall', '01', 2, 'TR', '10:30:00', '11:45:00', 40, 3), ('CS', '152', 2025, 'Spring', '01', 5, 'TR', '09:00:00', '10:15:00', 38, 0), ('CS', '152', 2026, 'Fall', '01', 5, 'MW', '12:00:00', '13:15:00', 38, 6), ('CS', '153', 2025, 'Fall', '01', 7, 'TR', '10:30:00', '11:45:00', 30, 0),
('CS', '153', 2026, 'Fall', '01', 7, 'MW', '15:00:00', '16:15:00', 30, 7), ('CS', '154', 2025, 'Spring', '01', 6, 'MW', '10:30:00', '11:45:00', 36, 0), ('CS', '154', 2026, 'Spring', '01', 6, 'TR', '13:30:00', '14:45:00', 36, 4), ('CS', '157A', 2024, 'Spring', '01', 1, 'MW', '12:00:00', '13:15:00', 42, 0),
('CS', '157A', 2024, 'Fall', '01', 1, 'TR', '13:30:00', '14:45:00', 42, 0), ('CS', '157A', 2025, 'Spring', '01', 1, 'MW', '09:00:00', '10:15:00', 42, 0), ('CS', '157A', 2025, 'Fall', '01', 1, 'TR', '10:30:00', '11:45:00', 42, 0), ('CS', '157A', 2025, 'Fall', '02', 2, 'MW', '13:30:00', '14:45:00', 42, 0),
('CS', '157A', 2025, 'Fall', '03', 3, 'TR', '15:00:00', '16:15:00', 42, 0), ('CS', '157A', 2026, 'Spring', '01', 1, 'MW', '12:00:00', '13:15:00', 42, 4), ('CS', '157A', 2026, 'Fall', '01', 1, 'TR', '10:30:00', '11:45:00', 42, 2), ('CS', '157A', 2026, 'Fall', '02', 2, 'MW', '13:30:00', '14:45:00', 42, 1),
('CS', '157A', 2026, 'Fall', '03', 3, 'TR', '15:00:00', '16:15:00', 42, 0), ('CS', '157B', 2025, 'Fall', '01', 8, 'MW', '10:30:00', '11:45:00', 32, 0), ('CS', '157B', 2026, 'Fall', '01', 8, 'TR', '12:00:00', '13:15:00', 32, 5), ('CS', '160', 2024, 'Spring', '01', 3, 'MW', '15:00:00', '16:15:00', 44, 0),
('CS', '160', 2024, 'Fall', '01', 3, 'TR', '09:00:00', '10:15:00', 44, 0), ('CS', '160', 2025, 'Spring', '01', 3, 'MW', '10:30:00', '11:45:00', 44, 0), ('CS', '160', 2025, 'Fall', '01', 3, 'TR', '12:00:00', '13:15:00', 44, 0), ('CS', '160', 2026, 'Spring', '01', 3, 'MW', '13:30:00', '14:45:00', 44, 3),
('CS', '160', 2026, 'Fall', '01', 3, 'TR', '15:00:00', '16:15:00', 44, 6), ('CS', '166', 2025, 'Fall', '01', 9, 'MW', '18:00:00', '19:15:00', 34, 0), ('CS', '166', 2026, 'Fall', '01', 9, 'TR', '18:00:00', '19:15:00', 34, 9), ('CS', '170', 2026, 'Fall', '01', 7, 'MW', '18:00:00', '19:15:00', 34, 8),
-- Future terms used by the roadmap generator
('CS', '46A', 2027, 'Spring', '01', 10, 'MW', '09:00:00', '10:15:00', 45, 12), ('CS', '46A', 2027, 'Fall', '01', 10, 'TR', '10:30:00', '11:45:00', 45, 12), ('CS', '46B', 2027, 'Spring', '01', 11, 'TR', '09:00:00', '10:15:00', 40, 10), ('CS', '46B', 2027, 'Fall', '01', 11, 'MW', '12:00:00', '13:15:00', 40, 10),
('MATH', '30', 2027, 'Spring', '01', 12, 'MWF', '08:00:00', '09:10:00', 50, 15), ('MATH', '30', 2027, 'Fall', '01', 12, 'MWF', '10:30:00', '11:40:00', 50, 15), ('MATH', '42', 2027, 'Spring', '01', 5, 'TR', '12:00:00', '13:15:00', 45, 11), ('MATH', '42', 2027, 'Fall', '01', 5, 'MW', '15:00:00', '16:15:00', 45, 11),
('PHYS', '50', 2027, 'Fall', '01', 12, 'MW', '18:00:00', '19:15:00', 35, 14), ('CS', '146', 2027, 'Spring', '01', 1, 'TR', '09:00:00', '10:15:00', 40, 9), ('CS', '146', 2027, 'Fall', '01', 1, 'MW', '10:30:00', '11:45:00', 40, 9), ('CS', '149', 2027, 'Spring', '01', 4, 'MW', '13:30:00', '14:45:00', 40, 8),
('CS', '149', 2027, 'Fall', '01', 4, 'TR', '15:00:00', '16:15:00', 40, 8), ('CS', '151', 2027, 'Spring', '01', 2, 'MW', '09:00:00', '10:15:00', 40, 8), ('CS', '151', 2027, 'Fall', '01', 2, 'TR', '10:30:00', '11:45:00', 40, 8), ('CS', '152', 2027, 'Spring', '01', 5, 'TR', '09:00:00', '10:15:00', 38, 8),
('CS', '152', 2027, 'Fall', '01', 5, 'MW', '12:00:00', '13:15:00', 38, 8), ('CS', '153', 2027, 'Fall', '01', 7, 'MW', '15:00:00', '16:15:00', 30, 9), ('CS', '154', 2027, 'Spring', '01', 6, 'TR', '13:30:00', '14:45:00', 36, 8), ('CS', '154', 2027, 'Fall', '01', 6, 'MW', '10:30:00', '11:45:00', 36, 8),
('CS', '157A', 2027, 'Spring', '01', 1, 'MW', '12:00:00', '13:15:00', 42, 10), ('CS', '157A', 2027, 'Fall', '01', 2, 'TR', '10:30:00', '11:45:00', 42, 10), ('CS', '157B', 2027, 'Fall', '01', 8, 'TR', '12:00:00', '13:15:00', 32, 9), ('CS', '160', 2027, 'Spring', '01', 3, 'MW', '13:30:00', '14:45:00', 44, 10),
('CS', '160', 2027, 'Fall', '01', 3, 'TR', '15:00:00', '16:15:00', 44, 10), ('CS', '166', 2027, 'Fall', '01', 9, 'TR', '18:00:00', '19:15:00', 34, 10), ('CS', '170', 2027, 'Fall', '01', 7, 'MW', '18:00:00', '19:15:00', 34, 10), ('CS', '146', 2028, 'Spring', '01', 1, 'TR', '09:00:00', '10:15:00', 40, 15),
('CS', '149', 2028, 'Spring', '01', 4, 'MW', '13:30:00', '14:45:00', 40, 15), ('CS', '151', 2028, 'Spring', '01', 2, 'MW', '09:00:00', '10:15:00', 40, 15), ('CS', '152', 2028, 'Spring', '01', 5, 'TR', '09:00:00', '10:15:00', 38, 15), ('CS', '154', 2028, 'Spring', '01', 6, 'TR', '13:30:00', '14:45:00', 36, 15),
('CS', '157A', 2028, 'Spring', '01', 1, 'MW', '12:00:00', '13:15:00', 42, 15), ('CS', '160', 2028, 'Spring', '01', 3, 'MW', '13:30:00', '14:45:00', 44, 15);

-- ============ REVIEWS ============
INSERT INTO Review (professor_id, subject_code, course_number, year, semester, section_number, quality_rating, difficulty_rating, workload_hours, review_text, review_date, is_visible, flagged) VALUES
(1, 'CS', '146', 2024, 'Fall', '01', 4.0, 3.5, 8.0, 'Clear lectures and fair exams. The homework load was steady.', '2024-12-01', 1, 0), (1, 'CS', '146', 2025, 'Spring', '01', 4.0, 3.5, 8.5, 'Solid explanations and organized assignments.', '2025-05-12', 1, 0), (1, 'CS', '146', 2025, 'Fall', '01', 4.5, 3.5, 9.0, 'Great pacing for a hard course and helpful office hours.', '2025-12-09', 1, 0), (1, 'CS', '146', 2026, 'Spring', '01', 4.0, 3.8, 9.5, 'Fair exams, though the final project was time consuming.', '2026-05-10', 1, 0),
(1, 'CS', '146', 2026, 'Fall', '01', 4.0, 3.5, 8.0, 'Clear lectures, fair exams, and responsive office hours.', '2026-12-01', 1, 0), (1, 'CS', '157A', 2024, 'Spring', '01', 4.0, 3.5, 7.0, 'Solid introduction to relational design with clear grading.', '2024-05-14', 1, 0), (1, 'CS', '157A', 2024, 'Fall', '01', 4.5, 3.0, 6.5, 'Explains normalization clearly and gives useful SQL practice.', '2024-12-10', 1, 0), (1, 'CS', '157A', 2025, 'Spring', '01', 4.0, 3.5, 7.0, 'Fair exams and lots of SQL practice.', '2025-05-12', 1, 0),
(1, 'CS', '157A', 2025, 'Fall', '01', 3.5, 3.4, 7.5, 'Disorganized at first, but the assignments clarified the material.', '2025-12-02', 1, 0), (1, 'CS', '157A', 2025, 'Fall', '01', 3.7, 3.3, 7.0, 'Improving lectures, although slides were rough.', '2025-12-06', 1, 0), (1, 'CS', '157A', 2026, 'Spring', '01', 4.0, 3.0, 6.0, 'Helpful in office hours and available for project questions.', '2026-05-13', 1, 0), (1, 'CS', '157A', 2026, 'Fall', '01', 4.3, 3.0, 6.5, 'Much clearer than before; exams matched lecture examples.', '2026-12-04', 1, 0),
(2, 'CS', '151', 2024, 'Spring', '01', 4.5, 3.0, 7.0, 'Engaging OOP examples and very clear explanations.', '2024-05-15', 1, 0), (2, 'CS', '151', 2024, 'Fall', '01', 4.5, 3.0, 7.5, 'Approachable, organized, and responsive outside class.', '2024-12-11', 1, 0), (2, 'CS', '151', 2025, 'Spring', '01', 4.5, 3.0, 8.0, 'Great design-pattern walkthroughs and fair grading.', '2025-05-13', 1, 0), (2, 'CS', '151', 2025, 'Fall', '01', 4.0, 3.5, 10.0, 'Workload picked up this term, but the projects were useful.', '2025-12-10', 1, 0),
(2, 'CS', '151', 2026, 'Spring', '01', 4.5, 3.5, 9.0, 'Still one of the best CS instructors; very clear grading rubric.', '2026-05-14', 1, 0), (2, 'CS', '151', 2026, 'Fall', '01', 4.0, 3.0, 8.0, 'Good OOP examples and helpful feedback.', '2026-12-02', 1, 0), (2, 'CS', '157A', 2025, 'Fall', '02', 4.5, 3.0, 6.5, 'Engaging and fair with strong database examples.', '2025-12-03', 1, 0), (2, 'CS', '157A', 2025, 'Fall', '02', 4.4, 3.1, 6.0, 'Great examples and manageable workload.', '2025-12-07', 1, 0),
(2, 'CS', '157A', 2026, 'Fall', '02', 3.6, 3.8, 8.5, 'Quality dropped and exams were harder than homework.', '2026-12-02', 1, 0), (2, 'CS', '157A', 2026, 'Fall', '02', 3.8, 3.7, 8.0, 'Fast pace, though still organized.', '2026-12-06', 1, 0), (3, 'CS', '160', 2024, 'Spring', '01', 2.5, 4.0, 10.0, 'Lectures felt disorganized and grading criteria were unclear.', '2024-05-16', 1, 0), (3, 'CS', '160', 2024, 'Fall', '01', 3.0, 4.0, 10.5, 'Heavy workload, but team projects taught practical skills.', '2024-12-12', 1, 0),
(3, 'CS', '160', 2025, 'Spring', '01', 3.0, 3.5, 9.0, 'Better than expected and more structured.', '2025-05-14', 1, 0), (3, 'CS', '160', 2025, 'Fall', '01', 3.5, 3.0, 8.0, 'Noticeably improved structure and clearer grading.', '2025-12-11', 1, 0), (3, 'CS', '160', 2026, 'Spring', '01', 4.6, 2.8, 7.0, 'Well organized software engineering course with fair grading.', '2026-05-11', 1, 0), (3, 'CS', '157A', 2025, 'Fall', '03', 4.0, 3.2, 6.5, 'Consistent and clear with practical SQL labs.', '2025-12-04', 1, 0),
(3, 'CS', '157A', 2026, 'Fall', '03', 4.0, 3.2, 6.5, 'Same clear structure as last year.', '2026-12-03', 1, 0), (3, 'CS', '157A', 2026, 'Fall', '03', 3.9, 3.3, 7.0, 'Solid course and useful homework assignments.', '2026-12-07', 1, 0), (4, 'CS', '149', 2025, 'Fall', '01', 3.5, 4.0, 10.0, 'Challenging but rewarding; attendance matters for exams.', '2025-12-03', 1, 0), (4, 'CS', '149', 2026, 'Spring', '01', 3.8, 4.0, 10.5, 'Difficult projects but very knowledgeable instructor.', '2026-05-12', 1, 0),
(4, 'CS', '149', 2026, 'Fall', '01', 3.5, 4.0, 10.0, 'Challenging but rewarding, with difficult exams.', '2026-12-03', 1, 0), (5, 'CS', '152', 2025, 'Spring', '01', 3.8, 3.5, 7.0, 'Interesting paradigms covered with reasonable homework.', '2025-05-10', 1, 0), (6, 'CS', '154', 2025, 'Spring', '01', 4.0, 3.8, 7.5, 'Good theory foundation and clear proof examples.', '2025-05-09', 1, 0), (6, 'CS', '154', 2026, 'Spring', '01', 4.2, 3.8, 7.5, 'Good theory foundation. Exams require regular attendance.', '2026-05-09', 1, 0),
(7, 'CS', '153', 2025, 'Fall', '01', 3.0, 4.5, 12.0, 'Compiler project was tough and the workload was heavy.', '2025-12-08', 1, 0), (8, 'CS', '157B', 2025, 'Fall', '01', 3.9, 3.2, 7.0, 'Useful advanced database topics and fair exams.', '2025-12-10', 1, 0), (9, 'CS', '166', 2025, 'Fall', '01', 4.1, 3.6, 8.0, 'Security labs were great and the instructor was available.', '2025-12-09', 1, 0), (9, 'CS', '166', 2026, 'Fall', '01', 2.0, 4.0, 11.0, 'Flagged sample review with unverified claims.', '2026-12-10', 0, 1);

-- ============ STUDENT ENROLLMENT HISTORY ============
INSERT INTO Takes (student_id, subject_code, course_number, year, semester, section_number, status, grade) VALUES
(1, 'CS', '46A', 2024, 'Fall', '01', 'Completed', 'A'), (1, 'CS', '46B', 2025, 'Spring', '01', 'Completed', 'A-'), (1, 'MATH', '30', 2024, 'Fall', '01', 'Completed', 'B+'), (1, 'MATH', '42', 2024, 'Fall', '01', 'Transfer', 'TR'),
(1, 'CS', '146', 2025, 'Fall', '01', 'Completed', 'A'), (1, 'CS', '151', 2026, 'Spring', '01', 'Completed', 'B+'), (1, 'CS', '157A', 2026, 'Fall', '01', 'In Progress', NULL), (2, 'CS', '46A', 2024, 'Fall', '01', 'Completed', 'B'),
(2, 'CS', '46B', 2025, 'Spring', '01', 'Completed', 'C+'), (2, 'CS', '146', 2025, 'Fall', '01', 'Completed', 'D'), (2, 'CS', '146', 2026, 'Spring', '01', 'Completed', 'B'), (2, 'CS', '149', 2026, 'Fall', '01', 'In Progress', NULL),
(3, 'CS', '46A', 2024, 'Fall', '01', 'Completed', 'A-'), (3, 'MATH', '30', 2025, 'Spring', '01', 'Completed', 'A'), (3, 'CS', '151', 2026, 'Fall', '01', 'Completed', 'B+'), (4, 'CS', '152', 2025, 'Spring', '01', 'Completed', 'A-'),
(5, 'CS', '153', 2025, 'Fall', '01', 'Completed', 'B'), (6, 'CS', '154', 2026, 'Spring', '01', 'In Progress', NULL), (7, 'CS', '157A', 2026, 'Fall', '01', 'In Progress', NULL), (8, 'CS', '157B', 2025, 'Fall', '01', 'Completed', 'A'),
(9, 'CS', '160', 2026, 'Spring', '01', 'Completed', 'B+'), (10, 'CS', '166', 2025, 'Fall', '01', 'Completed', 'A');

-- ============ PREREQUISITES ============
INSERT INTO Requires (subject_code, course_number, prereq_subject_code, prereq_course_number, minimum_grade, alternative_group) VALUES
('CS', '46B', 'CS', '46A', 'C', NULL), ('CS', '146', 'CS', '46B', 'C', NULL), ('CS', '146', 'MATH', '42', 'C', NULL), ('CS', '157A', 'CS', '146', 'C', NULL),
('CS', '157B', 'CS', '157A', 'C', NULL), ('CS', '160', 'CS', '146', 'C', NULL), ('CS', '160', 'CS', '151', 'C', NULL), ('CS', '153', 'CS', '146', 'C', NULL),
('CS', '153', 'CS', '154', 'C', NULL), ('CS', '149', 'CS', '146', 'C', NULL), ('CS', '166', 'CS', '149', 'C', NULL), ('CS', '152', 'CS', '146', 'C', NULL),
('CS', '154', 'CS', '146', 'C', NULL), ('CS', '151', 'CS', '146', 'C', NULL), ('CS', '170', 'CS', '146', 'C', NULL), ('CS', '170', 'MATH', '30', 'C', NULL);

-- ============ SAVED PLAN EXAMPLES ============
INSERT INTO Plans (student_id, roadmap_name, subject_code, course_number, year, semester) VALUES
(1, 'Main Plan', 'CS', '149', 2027, 'Spring'), (1, 'Main Plan', 'CS', '152', 2027, 'Spring'), (1, 'Main Plan', 'CS', '160', 2027, 'Fall'), (1, 'Backup Plan', 'CS', '166', 2027, 'Fall'),
(2, 'Main Plan', 'CS', '157A', 2027, 'Spring'), (3, 'Fast Track', 'CS', '157A', 2027, 'Spring'), (4, 'Main Plan', 'CS', '157B', 2027, 'Fall'), (5, 'Main Plan', 'CS', '160', 2027, 'Spring'),
(6, 'Grad School Prep', 'CS', '166', 2027, 'Fall'), (7, 'Main Plan', 'CS', '153', 2027, 'Fall'), (8, 'Main Plan', 'CS', '154', 2027, 'Spring'), (9, 'Main Plan', 'CS', '149', 2027, 'Fall');

-- Derived analytics stay in a view rather than being redundantly stored.
CREATE VIEW ProfessorRatingAggregate AS
SELECT professor_id, subject_code, course_number, year, semester,
       COUNT(*) AS review_count,
       AVG(quality_rating) AS avg_quality,
       AVG(difficulty_rating) AS avg_difficulty,
       AVG(workload_hours) AS avg_workload_hours
FROM Review
WHERE is_visible = 1
GROUP BY professor_id, subject_code, course_number, year, semester;
