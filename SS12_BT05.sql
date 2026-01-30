-- [ Luyện tập ] Ghi nhật ký cập nhật thông tin nhân viên


CREATE TABLE employees (
    emp_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    position VARCHAR(50)
);


CREATE TABLE employee_log (
    log_id SERIAL PRIMARY KEY,
    emp_name VARCHAR(50),
    action_time TIMESTAMP
);

-- Thêm dữ liệu mẫu để có cái mà sửa
INSERT INTO employees (name, position) VALUES 
('Nguyen Van A', 'Developer'),
('Tran Thi B', 'Tester');

-- Viết TRIGGER AFTER UPDATE để ghi log khi thông tin nhân viên thay đổi
CREATE OR REPLACE FUNCTION log_employee_update()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO employee_log (emp_name, action_time)
    VALUES (NEW.name, NOW());
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_log_update
AFTER UPDATE ON employees
FOR EACH ROW
EXECUTE FUNCTION log_employee_update();

-- Thực hiện UPDATE và kiểm tra bảng employee_log
-- Thăng chức cho Nguyen Van A từ 'Developer' lên 'Project Manager'
UPDATE employees 
SET position = 'Project Manager' 
WHERE name = 'Nguyen Van A';

SELECT * FROM employee_log;