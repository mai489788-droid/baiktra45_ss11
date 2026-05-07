-- Tạo database
CREATE DATABASE QLSinhVien;
USE QLSinhVien;

-- Tạo bảng Department
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50)
);

-- Tạo bảng Student
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- Tạo bảng Course
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- Tạo bảng Enrollment
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2),
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

-- Thêm dữ liệu vào bảng Department
INSERT INTO Department VALUES
('D001', 'Information Technology'),
('D002', 'Business Administration'),
('D003', 'Graphic Design');

-- Thêm dữ liệu vào bảng Student
INSERT INTO Student VALUES
('S00001', 'Nguyen Van A', 'Male', '2003-01-01', 'D001'),
('S00002', 'Tran Thi B', 'Female', '2003-05-10', 'D001'),
('S00003', 'Le Van C', 'Male', '2002-08-20', 'D002'),
('S00004', 'Pham Thi D', 'Female', '2003-09-15', 'D003');

-- Thêm dữ liệu vào bảng Course
INSERT INTO Course VALUES
('C00001', 'Database Systems', 3),
('C00002', 'Java Programming', 4);

-- Thêm dữ liệu vào bảng Enrollment
INSERT INTO Enrollment VALUES
('S00001', 'C00001', 8.5),
('S00002', 'C00001', 9.2),
('S00003', 'C00001', 7.0),
('S00001', 'C00002', 8.0);

-- Câu 1: Tạo View ViewStudentBasic
CREATE VIEW ViewStudentBasic AS
SELECT 
    s.StudentID,
    s.FullName,
    d.DeptName
FROM Student s
JOIN Department d ON s.DeptID = d.DeptID;

-- Truy vấn dữ liệu từ View
SELECT * FROM ViewStudentBasic;

-- Câu 2: Tạo Index cho cột FullName
CREATE INDEX idxFullName
ON Student(FullName);

-- Câu 3: Tạo Stored Procedure GetStudentsIT
DELIMITER //

CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        s.Gender,
        s.BirthDate,
        d.DeptName
    FROM Student s
    JOIN Department d 
        ON s.DeptID = d.DeptID
    WHERE d.DeptName = 'Information Technology';
END //

DELIMITER ;

-- Gọi Procedure GetStudentsIT
CALL GetStudentsIT();

-- Câu 4a: Tạo View thống kê số lượng sinh viên theo khoa
CREATE VIEW ViewStudentCountByDept AS
SELECT 
    d.DeptName,
    COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s
    ON d.DeptID = s.DeptID
GROUP BY d.DeptID, d.DeptName;

-- Câu 4b: Hiển thị khoa có nhiều sinh viên nhất
SELECT *
FROM ViewStudentCountByDept
WHERE TotalStudents = (
    SELECT MAX(TotalStudents)
    FROM ViewStudentCountByDept
);

CREATE PROCEDURE GetTopScoreStudent(
    IN varCourseID VARCHAR(6)
)
BEGIN
    SELECT 
        s.StudentID,
        s.FullName,
        e.Score,
        c.CourseName
    FROM Enrollment e
    JOIN Student s 
        ON e.StudentID = s.StudentID
    JOIN Course c
        ON e.CourseID = c.CourseID
    WHERE e.CourseID = varCourseID
      AND e.Score = (
            SELECT MAX(Score)
            FROM Enrollment
            WHERE CourseID = varCourseID
      );
END //

DELIMITER ;

-- Câu 5b: Gọi Procedure tìm sinh viên điểm cao nhất môn C00001
CALL GetTopScoreStudent('C00001');

-- Câu 6a: Tạo View quản lý sinh viên IT đăng ký môn C00001
CREATE VIEW ViewITEnrollmentDB AS
SELECT 
    e.StudentID,
    e.CourseID,
    e.Score
FROM Enrollment e
JOIN Student s 
    ON e.StudentID = s.StudentID
JOIN Department d
    ON s.DeptID = d.DeptID
WHERE d.DeptName = 'Information Technology'
  AND e.CourseID = 'C00001'
WITH CHECK OPTION;

-- Câu 6b: Tạo Procedure cập nhật điểm
DELIMITER //

CREATE PROCEDURE UpdateScoreITDB(
    IN varStudentID VARCHAR(6),
    INOUT inoutNewScore DECIMAL(4,2)
)
BEGIN

    -- Nếu điểm lớn hơn 10 thì gán lại bằng 10
    IF inoutNewScore > 10 THEN
        SET inoutNewScore = 10;
    END IF;

    -- Cập nhật điểm thông qua View
    UPDATE ViewITEnrollmentDB
    SET Score = inoutNewScore
    WHERE StudentID = varStudentID;

END //

DELIMITER ;

-- Câu 6c: Khai báo biến session
SET @newScore = 11;
