-- 1. TẠO DATABASE
CREATE DATABASE CenterManagement;
USE CenterManagement;
-- 2. BẢNG COURSE (KHÓA HỌC)
CREATE TABLE Course (
    course_id VARCHAR(10) PRIMARY KEY,          
    course_name VARCHAR(100) NOT NULL,          
    teacher VARCHAR(100),                       
    price DECIMAL(12,0) NOT NULL CHECK(fee >= 0), 
    duration INT CHECK(duration > 0)          
);
-- 3. BẢNG STUDENT (HỌC VIÊN)
CREATE TABLE Student (
    student_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    birth_date DATE
);
-- 4. BẢNG ENROLLMENT (PHIẾU ĐĂNG KÝ)
CREATE TABLE Enrollment (
    enrollment_id VARCHAR(10) PRIMARY KEY,
    student_id VARCHAR(10),
    enroll_date DATE,
    payment_method VARCHAR(50), -- Tiền mặt / Chuyển khoản
    FOREIGN KEY (student_id) REFERENCES Student(student_id)
);
-- 5. BẢNG ENROLLMENT_DETAIL
CREATE TABLE Enrollment_Detail (
    enrollment_id VARCHAR(10),
    course_id VARCHAR(10),
    status_study VARCHAR(50),     -- Đang học / Bảo lưu
    final_score DECIMAL(4,2),
    PRIMARY KEY(enrollment_id, course_id),
    FOREIGN KEY (enrollment_id) REFERENCES Enrollment(enrollment_id),
    FOREIGN KEY (course_id) REFERENCES Course(course_id)
);
-- Thêm cột ghi chú
ALTER TABLE Enrollment
ADD ghi_chu TEXT;
-- Đổi tên cột teacher → giao_vien
ALTER TABLE Course
CHANGE teacher giao_vien VARCHAR(100);
-- Xóa bảng con trước
DROP TABLE Enrollment_Detail;
-- Sau đó xóa bảng cha
DROP TABLE Enrollment;

-- THÊM DỮ LIỆU 
-- BẢNG KHOÁ HỌC
INSERT INTO Course VALUES
('C01','IELTS 6.5','Trần Anh',2000000,60),
('C02','TOEIC','Nguyen B',1500000,50),
('C03','Giao tiếp','Trần Anh',1000000,40),
('C04','Python','Le C',3000000,70),
('C05','Java','Pham D',2500000,80);
-- BẢNG HỌC VIÊN 
INSERT INTO Student VALUES
('S01','Nguyen Van A','a@gmail.com','0901','2000-01-01'),
('S02','Tran Thi B','b@gmail.com','0902','2001-02-02'),
('S03','Le Van C',NULL,'0903','2002-03-03'),
('S04','Pham Thi D','d@gmail.com','0904','2000-04-04'),
('S05','Hoang Van E','e@gmail.com','0905','2001-05-05');
-- BẢNG ĐĂNG KÝ
INSERT INTO Enrollment(enrollment_id, student_id, enroll_date, payment_method) VALUES
('PDK001','S01','2026-07-01','Tiền mặt'),
('PDK002','S02','2026-07-10','Chuyển khoản'),
('PDK003','S03','2026-07-15','Tiền mặt'),
('PDK004','S04','2026-06-20','Chuyển khoản'),
('PDK005','S05','2026-07-25','Tiền mặt');
-- ĐĂNG KÝ CHI TIẾT
INSERT INTO Enrollment_Detail VALUES
('PDK001','C01','Đang học',8),
('PDK001','C02','Đang học',7),
('PDK002','C02','Bảo lưu',NULL),
('PDK003','C01','Đang học',NULL),
('PDK004','C03','Đang học',6);
-- Giảm Học phí đi 10% cho tất cả các khóa học do giảng viên 'Trần Anh' phụ trách.
UPDATE Course
SET price = price * 0.9
WHERE giao_vien = 'Trần Anh';
-- XOÁ THÔNG TIN HỌC VIÊN KH CÓ EMAIL
DELETE FROM Student
WHERE email IS NULL;

-- TRUY VẤN DỮ LIỆU 
-- Tìm tất cả các khóa học có học phí nằm trong khoảng từ 1,000,000 VNĐ đến 3,000,000 VNĐ.
SELECT * FROM Course
WHERE fee BETWEEN 1000000 AND 3000000;
-- Hiển thị Họ tên học viên và Mã phiếu đăng ký của những người đã ghi danh trong tháng 7 năm 2026.
SELECT s.full_name, e.enrollment_id
FROM Student s
JOIN Enrollment e ON s.student_id = e.student_id
WHERE MONTH(e.enroll_date) = 7
AND YEAR(e.enroll_date) = 2026;
-- Liệt kê danh sách Tên khóa học đã được đăng ký trong phiếu có mã là 'PDK001'.
SELECT c.course_name
FROM Course c
JOIN Enrollment_Detail ed ON c.course_id = ed.course_id
WHERE ed.enrollment_id = 'PDK001';
-- Tìm thông tin những học viên (Họ tên, SĐT, Email) đã từng đăng ký khóa học có tên là 'IELTS 6.5'.
SELECT DISTINCT s.full_name, s.phone, s.email
FROM Student s
JOIN Enrollment e ON s.student_id = e.student_id
JOIN Enrollment_Detail ed ON e.enrollment_id = ed.enrollment_id
JOIN Course c ON ed.course_id = c.course_id
WHERE c.course_name = 'IELTS 6.5';