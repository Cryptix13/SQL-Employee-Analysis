create database if not exists employee;
use employee;

create table Proj_Table (
	PROJECT_ID VARCHAR(4) NOT NULL PRIMARY KEY,
    PROJ_NAME VARCHAR(35) NOT NULL,
    DOMAIN VARCHAR(35) NOT NULL,
    START_DATE DATE NOT NULL,
    CLOSURE_DATE DATE NOT NULL,
    DEV_QTR VARCHAR(2),
    STATUS VARCHAR(7) NOT NULL
);

SELECT * FROM PROJ_TABLE;

CREATE TABLE Emp_Record_Table (
	EMP_ID VARCHAR(4) PRIMARY KEY,
    FIRST_NAME VARCHAR(20),
    LAST_NAME VARCHAR(20),
    GENDER VARCHAR(1),
    ROLE VARCHAR(30),
    DEPT VARCHAR(20),
    EXP INT,
    COUNTRY VARCHAR(15),
    CONTINENT VARCHAR(15),
    SALARY INT,
    EMP_RATING INT,
    MANAGER_ID VARCHAR(4),
    PROJ_ID VARCHAR(4)
);

CREATE TABLE Data_Science_Team (
	EMP_ID VARCHAR(4) NOT NULL PRIMARY KEY,
    FIRST_NAME VARCHAR(12),
    LAST_NAME VARCHAR(15),
    GENDER VARCHAR(1),
    ROLE VARCHAR(30),
    DEPT VARCHAR(20),
    EXP INT,
    COUNTRY VARCHAR(12),
    CONTINENT VARCHAR(25)
);

CREATE VIEW Emp_Details AS (
	SELECT EMP_ID, CONCAT(FIRST_NAME, ' ', LAST_NAME) AS EMPLOYEE, GENDER, DEPT AS DEPARTMENT
	FROM emp_record_table
	ORDER BY DEPT DESC
);

CREATE OR REPLACE VIEW Emp_Details AS
	SELECT EMP_ID, CONCAT(FIRST_NAME, ' ', LAST_NAME) AS EMPLOYEE, GENDER, DEPT AS DEPARTMENT, EMP_RATING
    FROM emp_record_table
    ORDER BY DEPT DESC;

SELECT CONCAT(FIRST_NAME, ' ', LAST_NAME) AS NAME, DEPT
FROM emp_record_table
WHERE DEPT = 'FINANCE'
ORDER BY NAME ASC;

-- Write a query to list only those employees who have someone reporting to them. Also, show the number of reporters (including the President). --

SELECT e.employee as Manager, COUNT(em.employee) AS Number_Of_Reporters, e.dept
FROM emp_record_table e
LEFT JOIN emp_record_table em ON e.dept = em.dept AND em.role <> 'MANAGER'
WHERE e.role = 'MANAGER'
GROUP BY e.employee;

-- Write a query to list all the employees from the healthcare and finance departments using union. Take data from the employee record table. --

SELECT CONCAT(FIRST_NAME, ' ', LAST_NAME) AS EMPLOYEE, DEPT AS DEPARTMENT
FROM emp_record_table
WHERE DEPT = 'FINANCE'
UNION
SELECT CONCAT(FIRST_NAME, ' ', LAST_NAME) AS EMPLOYEE, DEPT AS DEPARTMENT
FROM emp_record_table
WHERE DEPT = 'HEALTHCARE';

-- Write a query to list employee details such as EMP_ID, FIRST_NAME, LAST_NAME, ROLE, DEPARTMENT, and EMP_RATING grouped by dept. 
-- Also include the respective employee rating along with the max emp rating for the department.

CREATE VIEW MAX_RATING AS (
	SELECT MIN(EMP_ID) AS EMP_ID, MIN(CONCAT(FIRST_NAME, ' ', LAST_NAME)) AS EMPLOYEE, MIN(ROLE) AS ROLE, DEPT AS DEPARTMENT, MAX(EMP_RATING) AS MAX_EMP_RATING
	FROM emp_record_table
	GROUP BY DEPT
	ORDER BY MAX_EMP_RATING DESC
);
SELECT * FROM MAX_RATING;

-- Write a query to calculate the minimum and the maximum salary of the employees in each role. Take data from the employee record table. --
SELECT * FROM EMP_RECORD_TABLE;

SELECT DISTINCT MIN(SALARY) AS MINIMUM_SALARY, MAX(SALARY) AS MAXIMUM_SALARY, ROLE
FROM EMP_RECORD_TABLE
GROUP BY ROLE
ORDER BY ROLE ASC;

-- Write a query to assign ranks to each employee based on their experience. Take data from the employee record table.-- 
SELECT * FROM EMP_RECORD_TABLE;

SELECT CONCAT(FIRST_NAME, ' ', LAST_NAME) AS EMPLOYEE, DEPT AS DEPARTMENT, EXP AS EXPERIENCE,
	RANK() OVER 
		(PARTITION BY DEPT ORDER BY EXP ASC) EXPERIENCE_RANK
FROM EMP_RECORD_TABLE;

-- Updating name columns to simplify things --
SET SQL_SAFE_UPDATES = 0;

UPDATE emp_record_table
SET FIRST_NAME = CONCAT(FIRST_NAME, ' ', LAST_NAME)
WHERE 1;

ALTER TABLE emp_record_table
DROP COLUMN LAST_NAME;

SET SQL_SAFE_UPDATES = 1;

ALTER TABLE emp_record_table 
RENAME COLUMN FIRST_NAME TO EMPLOYEE;

SELECT * FROM emp_record_table;

-- Write a query to create a view that displays employees in various countries whose salary is more 
-- than six thousand. Take data from the employee record table.

CREATE VIEW SIX_THOUSAND AS (
	SELECT EMPLOYEE, COUNTRY, SALARY
	FROM emp_record_table
	WHERE SALARY >= 6000
	ORDER BY SALARY ASC
);
SELECT * FROM SIX_THOUSAND;

-- Write a nested query to find employees with experience of more than ten years. 
-- Take data from the employee record table.

SELECT EMPLOYEE, EXP
FROM emp_record_table
	WHERE EXP IN(
		SELECT EXP FROM emp_record_table
		WHERE EXP >= 10)
ORDER BY EXP DESC;


-- Write a query using stored functions in the project table to check whether the job profile assigned to each employee 
-- in the data science team matches the organization’s set standard.The standard being:
-- For an employee with experience less than or equal to 2 years assign 'JUNIOR DATA SCIENTIST',
-- For an employee with the experience of 2 to 5 years assign 'ASSOCIATE DATA SCIENTIST',
-- For an employee with the experience of 5 to 10 years assign 'SENIOR DATA SCIENTIST',
-- For an employee with the experience of 10 to 12 years assign 'LEAD DATA SCIENTIST',
-- For an employee with the experience of 12 to 16 years assign 'MANAGER'.
SELECT * FROM proj_table;
SELECT * FROM data_science_team;
SELECT * FROM emp_record_table;

SELECT * FROM emp_record_table e
JOIN data_science_team d ON d.emp_id = e.emp_id;

DELIMITER //
CREATE FUNCTION role_profile(exp INT)
RETURNS VARCHAR(50)
DETERMINISTIC
BEGIN
    DECLARE profile VARCHAR(50);
    
    IF exp <= 2 THEN
	SET profile = 'JUNIOR DATA SCIENTIST';
    ELSEIF exp > 2 AND exp <= 5 THEN
	SET profile = 'ASSOCIATE DATA SCIENTIST';
    ELSEIF exp > 5 AND exp <= 10 THEN
	SET profile = 'SENIOR DATA SCIENTIST';
    ELSEIF exp > 10 AND exp <= 12 THEN
	SET profile = 'LEAD DATA SCIENTIST';
    ELSEIF exp > 12 AND exp <= 16 THEN
	SET profile = 'MANAGER';
    ELSE
	SET profile = 'UNKNOWN';
    END IF;
    RETURN profile;
END //
DELIMITER ;
SELECT * FROM EMP_RECORD_TABLE;
SELECT * FROM DATA_SCIENCE_TEAM;

SELECT e.emp_id, e.employee, e.exp, d.role, role_profile(e.exp) AS expected_role,
    CASE 
        WHEN d.role = role_profile(e.exp) THEN 'MATCH'
        ELSE 'MISMATCH'
    END AS profile_check
FROM emp_record_table e
JOIN data_science_team d ON d.emp_id = e.emp_id;

-- Create an index to improve the cost and performance of the query to find the employee whose FIRST_NAME is ‘Eric’ 
-- in the employee table after checking the execution plan.

-- CREATE INDEX index_name
-- ON table_name (column1, column2, ...);

EXPLAIN
SELECT employee, role
FROM emp_record_table
WHERE employee = 'Eric Hoffman';

CREATE INDEX idx_employee
ON emp_record_table (employee);

EXPLAIN
SELECT employee, role
FROM emp_record_table
WHERE employee = 'Eric Hoffman';

-- Write a query to calculate the bonus for all the employees, based on their ratings and salaries (Use the formula: 5% of salary * employee rating). --

CREATE VIEW BONUSES AS (
SELECT employee, role, dept, salary, round((0.05 * salary)) * emp_rating as bonus_amount
FROM emp_record_table
);

SELECT * FROM bonuses;

-- Write a query to calculate the average salary distribution based on the continent and country. Take data from the employee record table. --
SELECT * FROM emp_record_table;

SELECT DISTINCT country, continent, round(avg(salary)) AS average FROM emp_record_table
GROUP BY country, continent
ORDER BY average DESC;
