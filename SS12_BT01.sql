-- [ Luyện tập ] Tự động ghi nhật ký khi thêm khách hàng mới

CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    email VARCHAR(50)
);

CREATE TABLE customer_log (
    log_id SERIAL PRIMARY KEY,
    customer_name VARCHAR(50), 
    action_time TIMESTAMP      
);

-- Tạo TRIGGER để tự động ghi log khi INSERT vào customers
CREATE OR REPLACE FUNCTION log_customer_insert()
RETURNS TRIGGER AS $$
BEGIN   
    INSERT INTO customer_log (customer_name, action_time)
    VALUES (NEW.name, NOW());
    
    -- Trả về NEW để kết thúc trigger 
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;


CREATE TRIGGER trg_add_customer
AFTER INSERT ON customers       
FOR EACH ROW                    
EXECUTE FUNCTION log_customer_insert();

-- Test
INSERT INTO customers (name, email) VALUES 
('Nguyen Van A', 'a@gmail.com'),
('Tran Thi B', 'b@yahoo.com');

-- Kiểm tra bảng customers
SELECT * FROM customers;

-- Kiểm tra bảng log (Xem trigger có hoạt động không)
SELECT * FROM customer_log;-