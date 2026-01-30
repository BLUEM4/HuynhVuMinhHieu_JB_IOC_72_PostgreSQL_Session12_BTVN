-- [ Luyện tập ] Ghi log giao dịch với Transaction


CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    price NUMERIC(10, 2) NOT NULL,
    stock INT NOT NULL
);

CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity INT NOT NULL,
    total_amount NUMERIC(10, 2)
);

-- Tạo bảng Order Log (Nhật ký)
CREATE TABLE order_log (
    log_id SERIAL PRIMARY KEY,
    order_id INT, 
    action_time TIMESTAMP DEFAULT NOW()
);

-- Thêm dữ liệu mẫu: Laptop giá 15tr, tồn kho 5 cái
INSERT INTO products (name, price, stock) VALUES ('Laptop Gaming', 15000000, 5);

-- Viết Transaction Xử lý Đơn hàng
DO $$
DECLARE
    -- Thông tin đơn hàng muốn mua
    v_product_id INT := 1;
    v_buy_qty INT := 2; 
    
    -- Biến tạm
    v_current_stock INT;
    v_price NUMERIC;
    v_new_order_id INT;
BEGIN
    -- [BƯỚC 1] Kiểm tra tồn kho và lấy giá
    SELECT stock, price INTO v_current_stock, v_price 
    FROM products 
    WHERE product_id = v_product_id;

    -- Kiểm tra logic
    IF v_current_stock < v_buy_qty THEN
        RAISE EXCEPTION 'Giao dịch thất bại: Không đủ hàng tồn kho! (Có: %, Mua: %)', v_current_stock, v_buy_qty;
    END IF;

    -- Thêm đơn hàng vào bảng orders
    INSERT INTO orders (product_id, quantity, total_amount)
    VALUES (v_product_id, v_buy_qty, v_buy_qty * v_price)
    RETURNING order_id INTO v_new_order_id; 

    -- Giảm tồn kho trong bảng products
    UPDATE products 
    SET stock = stock - v_buy_qty 
    WHERE product_id = v_product_id;

    -- Ghi log vào bảng order_log
    INSERT INTO order_log (order_id, action_time)
    VALUES (v_new_order_id, NOW());

    RAISE NOTICE 'Thành công! Đã tạo đơn hàng % và trừ kho.', v_new_order_id;
END;
$$;

SELECT * FROM products;   -- Stock còn 3
SELECT * FROM orders;     -- Có 1 đơn hàng
SELECT * FROM order_log;  -- Có 1 dòng log