CREATE DATABASE StudentManagement;
USE StudentManagement;

CREATE TABLE students (
    student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10 , 2 ) DEFAULT 0
);

CREATE TABLE subjects (
    subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0)
);

CREATE TABLE grades (
    PRIMARY KEY (student_id , subject_id),
    student_id VARCHAR(5),
    FOREIGN KEY (student_id)
        REFERENCES students (student_id),
    subject_id VARCHAR(5),
    FOREIGN KEY (subject_id)
        REFERENCES subjects (subject_id),
    score DECIMAL(4 , 2 ) CHECK (score BETWEEN 0 AND 10)
);

CREATE TABLE grade_log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    FOREIGN KEY (student_id)
        REFERENCES students (student_id),
    old_score DECIMAL(4 , 2 ),
    new_score DECIMAL(4 , 2 ),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO students(student_id, full_name, total_debt)
VALUES
('S001', 'Nguyen Van A', 1000000),
('S002', 'Tran Thi B', 500000),
('S003', 'Le Van C', 0);

INSERT INTO subjects(subject_id, subject_name, credits)
VALUES
('SUB01', 'Database', 3),
('SUB02', 'Java Core', 4),
('SUB03', 'Web Design', 2);

INSERT INTO grades(student_id, subject_id, score)
VALUES
('S001', 'SUB01', 8.5),
('S002', 'SUB02', 7.0),
('S003', 'SUB03', 9.0);

DELIMITER //

CREATE TRIGGER tg_check_score
BEFORE INSERT
ON grades
FOR EACH ROW

BEGIN 
	IF NEW.score < 0 THEN 
		SET NEW.score = 0;
    ELSEIF NEW.score > 10 THEN
		SET NEW.score = 10;
	END IF;
END //
DELIMITER ;

INSERT INTO grades(student_id, subject_id, score)
VALUES ('S001', 'SUB01', 8.5);

SELECT 
    *
FROM
    grades;

INSERT INTO grades(student_id, subject_id, score)
VALUES ('S002', 'SUB01', -3);

SELECT 
    *
FROM
    grades
WHERE
    student_id = 'S002';

INSERT INTO grades(student_id, subject_id, score)
VALUES ('S003', 'SUB02', 15);

SELECT 
    *
FROM
    grades
WHERE
    student_id = 'S003';

START TRANSACTION;
INSERT INTO students(student_id , full_name) VALUES
('SV02' , 'Ha Bich Ngoc');

UPDATE students 
SET 
    total_debt = 5000000
WHERE
    student_id = 'SV02';

COMMIT;

DELIMITER //

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE 
ON grades 
FOR EACH ROW 

BEGIN 
	INSERT INTO grade_log(student_id , old_score , new_score , change_date) VALUES
    (NEW.student_id , OLD.score , NEW.score , NOW());
END //
DELIMITER ;

UPDATE grades 
SET 
    score = 9.5
WHERE
    student_id = 'S001'
        AND subject_id = 'SUB01';

UPDATE grades 
SET 
    score = 5
WHERE
    student_id = 'S002'
        AND subject_id = 'SUB02';

UPDATE grades 
SET 
    score = 6
WHERE
    student_id = 'S003'
        AND subject_id = 'SUB03';

UPDATE grades 
SET 
    score = 8
WHERE
    student_id = 'S003'
        AND subject_id = 'SUB03';

SELECT 
    *
FROM
    grade_log;

DELIMITER //

CREATE PROCEDURE sp_pay_tuition()
BEGIN 
	DECLARE v_debt DECIMAL(10,2);

	START TRANSACTION;
    
    UPDATE students
    SET total_debt = total_debt - 2000000
    WHERE student_id = 'S001';
    
    SELECT total_debt
    INTO v_debt
    FROM students
    WHERE student_id = 'S001';
    
    IF(v_debt < 0) THEN
		ROLLBACK;
    ELSE
		COMMIT;
    END IF;
END //

DELIMITER ;

SELECT * FROM students
WHERE student_id = 'S001';

CALL sp_pay_tuition();

SELECT * FROM students
WHERE student_id = 'S001';

UPDATE students
SET total_debt = 5000000
WHERE student_id = 'S001';

SELECT * FROM students
WHERE student_id = 'S001';

CALL sp_pay_tuition();

SELECT * FROM students
WHERE student_id = 'S001';

