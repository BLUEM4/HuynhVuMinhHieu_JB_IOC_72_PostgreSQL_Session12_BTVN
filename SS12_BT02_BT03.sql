-- [ Luyện tập ] Kiểm tra tồn kho trước khi bán sản phẩm

CREATE TABLE products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(50),
    stock INT
);

CREATE TABLE sales (
    sale_id SERIAL PRIMARY KEY,
    product_id INT REFERENCES products(product_id),
    quantity INT
);

-- Thêm dữ liệu mẫu: Nhập kho 10 chiếc iPhone
INSERT INTO products (name, stock) VALUES ('iPhone 15', 10);

-- Viết Function Trigger Kiểm tra Tồn kho
CREATE OR REPLACE FUNCTION check_stock_before_sale()
RETURNS TRIGGER AS $$
DECLARE
    v_current_stock INT; 
BEGIN
    -- Lấy số lượng tồn kho của sản phẩm đang được mua
    SELECT stock INTO v_current_stock
    FROM products
    WHERE product_id = NEW.product_id;

    -- Kiểm tra điều kiện
    IF v_current_stock < NEW.quantity THEN
        -- Nếu không đủ hàng, ném ra lỗi (RAISE EXCEPTION)
        RAISE EXCEPTION 'Lỗi bán hàng: Không đủ tồn kho! (Có sẵn: %, Yêu cầu: %)', 
                        v_current_stock, NEW.quantity;
    END IF;

    -- Nếu đủ hàng, trả về NEW để cho phép INSERT tiếp tục
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_stock
BEFORE INSERT ON sales
FOR EACH ROW
EXECUTE FUNCTION check_stock_before_sale();

-- Test
INSERT INTO sales (product_id, quantity) VALUES (1, 2);
SELECT * FROM sales;

-- [ Luyện tập ] Cập nhật tồn kho sau khi bán sản phẩm

-- Viết TRIGGER AFTER INSERT để giảm số lượng stock trong products
CREATE OR REPLACE FUNCTION update_stock_after_sale()
RETURNS TRIGGER AS $$
BEGIN
    -- Cập nhật bảng products: stock = stock - quantity vừa bán
    UPDATE products
    SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_update_stock
AFTER INSERT ON sales
FOR EACH ROW
EXECUTE FUNCTION update_stock_after_sale();

-- Test
INSERT INTO sales (product_id, quantity) VALUES (1, 3);
SELECT * FROM products;