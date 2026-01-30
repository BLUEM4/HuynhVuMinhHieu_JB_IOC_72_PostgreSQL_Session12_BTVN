-- [ Luyện tập ] Tự động tính tổng số tiền đơn hàng

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS sales;    
DROP TABLE IF EXISTS products;

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    stock INT,
    price NUMERIC(10, 2) 
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity INT,
    total_amount NUMERIC(15, 2) 
);

-- Thêm dữ liệu mẫu: iPhone giá 20 triệu, Chuột giá 500k
INSERT INTO products (name, stock, price) VALUES 
('iPhone 15', 10, 20000000),
('Mouse Logitech', 50, 500000);

-- Viết TRIGGER BEFORE INSERT để tự động tính total_amount
CREATE OR REPLACE FUNCTION calculate_order_total()
RETURNS TRIGGER AS $$
DECLARE
    v_price NUMERIC; -- Biến để lưu giá sản phẩm tìm được
BEGIN
    -- Lấy giá sản phẩm
    SELECT price INTO v_price
    FROM products
    WHERE product_id = NEW.product_id;

    -- Tính tổng tiền và gán vào cột total_amount 
    NEW.total_amount := NEW.quantity * v_price;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_calc_total
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION calculate_order_total();

-- Thêm vài đơn hàng và kiểm tra cột total_amount
-- Mua 2 cái iPhone (Giá 20tr/cái -> Tổng phải là 40tr)
INSERT INTO orders (product_id, quantity) VALUES (1, 2);

-- Mua 5 con chuột (Giá 500k/con -> Tổng phải là 2.5tr)
INSERT INTO orders (product_id, quantity) VALUES (2, 5);

SELECT * FROM orders;