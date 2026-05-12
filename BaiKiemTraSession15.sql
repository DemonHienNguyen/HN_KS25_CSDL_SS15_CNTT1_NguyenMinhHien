DROP DATABASE IF EXISTS `StudentManagement`;
CREATE DATABASE `StudentManagement`;
USE `StudentManagement`;

CREATE TABLE `students`(
	`student_id` 	VARCHAR(5)	 	PRIMARY KEY,
    `full_name` 	VARCHAR(50)		NOT NULL,
    `total_debt`	DECIMAL(10, 2)	DEFAULT 0
);

CREATE TABLE `subjects`(
	`subject_id`	VARCHAR(5) 		PRIMARY KEY,
    `subject_name`	VARCHAR(50)		NOT NULL,
    `credits`		INT				CHECK(`credits` > 0)
);

CREATE TABLE `grades` (
	`student_id`	VARCHAR(5)		NOT NULL,
    `subject_id`	VARCHAR(5)		NOT NULL,
    `score`			DECIMAL(4, 2)	CHECK(`score` BETWEEN 0.00 AND 10.00),
	PRIMARY KEY(`student_id`, `subject_id`),
    
    CONSTRAINT `fk_Student_Grade`
    FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`)
    ON DELETE CASCADE,
    
    CONSTRAINT `fk_Subject_Grade`
    FOREIGN KEY (`subject_id`) REFERENCES `subjects` (`subject_id`)
    ON DELETE CASCADE
);

CREATE TABLE `grade_log`(
	`log_id`  		INT 		PRIMARY KEY		AUTO_INCREMENT,
    `student_id`	VARCHAR(5)	NOT NULL,
    `old_score`		DECIMAL(4, 2),
    `new_score`		DECIMAL(4, 2),
    `change_date`	DATETIME	DEFAULT (CURRENT_TIMESTAMP),
    
    CONSTRAINT `Fk_Student_Grade_Log`
    FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`)
    ON DELETE CASCADE
);

INSERT INTO `students` 
VALUES 
	('SV001', 'Nguyễn Văn A', 20000000),
    ('SV003', 'Trần Anh Quốc', 10000000),
    ('SV004', 'Nguyễn Văn Thế', 1000000);
    
INSERT INTO `subjects`
VALUES
	('MH001', 'Lập trình Python', 4),
    ('MH002', 'Lập trình HTML và CSS', 2),
    ('MH003', 'Học lập trình với JavaScript', 3),
    ('MH004', 'Học lập Prompt Siêu cấp tốc', 1),
    ('MH005', 'Lập trình C++', 4);
    
INSERT INTO `grades`
VALUES 
	('SV001', 'MH001', 7.9),
    ('SV003', 'MH003', 8.5),
    ('SV003', 'MH001', 9.8),
    ('SV004', 'MH002', 7.6);
-- PHẦN A – CƠ BẢN (40 điểm)

-- CÂU 1: 
DELIMITER //
CREATE TRIGGER Ck_Score_Before_Insert
	BEFORE INSERT
	ON grades
	FOR EACH ROW
BEGIN
	IF NEW.score < 0 THEN 
		SET NEW.score = 0.0;
	ELSEIF NEW.score > 10 THEN
		SET NEW.score = 10.0;
	END IF;
END //
DELIMITER ;

DROP TRIGGER IF EXISTS Ck_Score_Before_Insert;
-- TEST  
INSERT INTO grades
VALUES
	('SV001', 'MH002', -20);


-- CÂU 2:
DELIMITER //
CREATE PROCEDURE insert_Student_Into_Stu(
	IN p_Student_Name VARCHAR(50),
    IN p_Student_Id	  VARCHAR(5)
)
BEGIN
	START TRANSACTION;
    INSERT INTO students (student_id, full_name)
    VALUE 
		(p_Student_Id, p_Student_Name);
	
    UPDATE students
    SET total_debt = 5000000
    WHERE student_id = p_Student_Id;
    
	COMMIT;
END //
DELIMITER ;

DROP PROCEDURE IF EXISTS insert_Student_Into_Stu;

CALL insert_Student_Into_Stu("Ha Bich Ngoc","SV002");

-- CAU 3
DELIMITER //
CREATE TRIGGER tg_log_grade_update
AFTER UPDATE
ON grades
FOR EACH ROW
BEGIN

	INSERT INTO grade_log (student_id, old_score, new_score, change_date)
    VALUE
		(OLD.student_id, OLD.score, NEW.score, NOW());
END //
DELIMITER ;

UPDATE `grades`
SET score = 9
WHERE subject_id = 'MH001' AND student_id = 'SV001';


-- CAAU 4:
DELIMITER //
CREATE PROCEDURE sp_pay_tuition(
	IN p_Student_Id 	VARCHAR(5)
)
BEGIN
	DECLARE p_Anmount_Stu DECIMAL(18, 2);
	START TRANSACTION;
    
    SELECT total_debt  INTO p_Anmount_Stu 
    FROM students
    WHERE student_id = p_Student_Id;
    
    IF (p_Anmount_Stu - 2000000) < 0 THEN
		ROLLBACK;
	ELSE
		UPDATE students
        SET total_debt = total_debt - 2000000
        WHERE student_id = p_Student_Id;
		COMMIT;
	END IF;
END //
DELIMITER ;


CALL sp_pay_tuition("SV002");

-- CAAU 5:
DELIMITER //
CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE 
ON grades
FOR EACH ROW
BEGIN 
	IF OLD.score >= 4.0 THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi: Không thể cập nhập điểm học sinh trên 4 !';
	END IF;
END //
DELIMITER ;

UPDATE grades
SET score = 9.0
WHERE student_id = 'SV003' AND subject_id = 'MH001';





