CREATE DATABASE StudentDB;
USE StudentDB;

-- 1. Bảng Khoa
CREATE TABLE Department (
    DeptID VARCHAR(5) PRIMARY KEY,
    DeptName VARCHAR(50) NOT NULL
);

-- 2. Bảng SinhVien
CREATE TABLE Student (
    StudentID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    BirthDate DATE,
    DeptID VARCHAR(5),
    FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

-- 3. Bảng MonHoc
CREATE TABLE Course (
    CourseID VARCHAR(6) PRIMARY KEY,
    CourseName VARCHAR(50),
    Credits INT
);

-- 4. Bảng DangKy
CREATE TABLE Enrollment (
    StudentID VARCHAR(6),
    CourseID VARCHAR(6),
    Score DECIMAL(4,2), 
    PRIMARY KEY (StudentID, CourseID),
    FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
    FOREIGN KEY (CourseID) REFERENCES Course(CourseID)
);

INSERT INTO Department VALUES
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

INSERT INTO Student VALUES
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');
INSERT INTO Course VALUES
('C00001','Database Systems',3),
('C00002','Web Development',4),
('C00003','Marketing',2),
('C00004','Accounting Principles',3);

INSERT INTO Enrollment VALUES
('S00001','C00001',8.5),
('S00002','C00001',9.2),
('S00005','C00001',7.8),
('S00008','C00001',9.5),
('S00003','C00003',8.0),
('S00004','C00004',7.0),
('S00006','C00003',6.5),
('S00007','C00004',8.8);
-- Câu 1: Tạo View ViewStudentBasic hiển thị: StudentID, FullName, và DeptName. Sau đó viết lệnh truy vấn toàn bộ dữ liệu từ View này.
CREATE VIEW ViewStudentBasic AS
SELECT s.StudentID,s.FullName,d.DeptName
FROM Student s
JOIN Department d ON s.DeptID=d.DeptID;

SELECT * FROM ViewStudentBasic;
-- Câu 2: Tạo một Regular Index tên là idxFullName cho cột FullName của bảng Student
CREATE INDEX idxFullName
ON Student(FullName);
 /*Câu 3: Viết Stored Procedure GetStudentsIT (không có tham số).
● Chức năng: Hiển thị toàn bộ sinh viên thuộc khoa "Information
Technology" trong bảng Student kết hợp với DeptName từ bảng
Department.
● Yêu cầu: Gọi procedure bằng lệnh CALL để kiểm tra. */ 
DELIMITER $$

CREATE PROCEDURE GetStudentsIT()
BEGIN
    SELECT s.StudentID,s.FullName,s.Gender,s.BirthDate,d.DeptName
    FROM Student s
    JOIN Department d ON s.DeptID=d.DeptID
	WHERE d.DeptName='Information Technology';
END $$
CALL GetStudentsIT();

/* Câu 4:
● a) Tạo View ViewStudentCountByDept hiển thị: DeptName,
TotalStudents (số lượng sinh viên của mỗi khoa).
● b) Từ View trên, viết truy vấn hiển thị khoa có nhiều sinh viên nhất.
*/
CREATE VIEW ViewStudentCountByDept AS
SELECT d.DeptName,COUNT(s.StudentID) AS TotalStudents
FROM Department d
LEFT JOIN Student s ON d.DeptID=s.DeptID
GROUP BY d.DeptName;

SELECT *
FROM ViewStudentCountByDept
WHERE TotalStudents=(
    SELECT MAX(TotalStudents)
    FROM ViewStudentCountByDept
);
/* Câu 5:
● a) Viết Stored Procedure GetTopScoreStudent với tham số: IN
varCourseID VARCHAR(6).
● Chức năng: Hiển thị sinh viên có điểm cao nhất trong môn học được
truyền vào.
● b) Gọi thủ tục trên để tìm sinh viên có điểm cao nhất môn "Database
Systems" (C00001).
*/
DELIMITER $$
CREATE PROCEDURE GetTopScoreStudent(
	IN varCourseID VARCHAR(6)
)
BEGIN
    SELECT s.StudentID,s.FullName,e.Score,c.CourseName
    FROM Enrollment e
    JOIN Student s ON e.StudentID=s.StudentID
    JOIN Course c ON e.CourseID=c.CourseID
    WHERE e.CourseID=varCourseID
    AND e.Score=(
        SELECT MAX(Score)
        FROM Enrollment
        WHERE CourseID=varCourseID
    );
END  $$
CALL GetTopScoreStudent('C00001');
