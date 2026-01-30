-- [ Luyện tập ] Thực hành cơ bản Commit và Rollback

CREATE TABLE accounts (
    account_id SERIAL PRIMARY KEY,
    account_name VARCHAR(50),
    balance NUMERIC
);

-- Thêm 2 tài khoản mẫu
-- Ông A có 1000, Bà B có 500
INSERT INTO accounts (account_name, balance) VALUES 
('Nguyen Van A', 1000),
('Tran Thi B', 500);

-- Viết Transaction Chuyển tiền
DO $$
DECLARE
    -- Khai báo thông tin giao dịch
    v_sender_id INT := 1;      
    v_receiver_id INT := 2;    
    v_amount NUMERIC := 200;   
    
    -- số dư hiện tại của người gửi
    v_sender_balance NUMERIC;
BEGIN
    -- Kiểm tra số dư người gửi 
    SELECT balance INTO v_sender_balance 
    FROM accounts 
    WHERE account_id = v_sender_id;

    -- Kiểm tra điều kiện
    IF v_sender_balance >= v_amount THEN
        -- A. Nếu ĐỦ tiền: Thực hiện trừ và cộng
        UPDATE accounts SET balance = balance - v_amount WHERE account_id = v_sender_id;
        UPDATE accounts SET balance = balance + v_amount WHERE account_id = v_receiver_id;
        
        RAISE NOTICE 'Giao dịch thành công: Chuyển % từ ID % sang ID %', v_amount, v_sender_id, v_receiver_id;
    ELSE
        -- Nếu KHÔNG đủ tiền: Báo lỗi
      
        RAISE EXCEPTION 'Giao dịch thất bại: Số dư không đủ (Hiện có: %, Cần: %)', v_sender_balance, v_amount;
    END IF;
END;
$$;

-- Thực hành chuyển tiền hợp lệ và không hợp lệ, quan sát kết quả trên bảng accounts
SELECT * FROM accounts;