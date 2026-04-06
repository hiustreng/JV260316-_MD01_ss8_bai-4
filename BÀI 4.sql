CREATE TABLE products (
                          id SERIAL PRIMARY KEY,
                          name VARCHAR(100),
                          price NUMERIC,
                          discount_percent INT
);

INSERT INTO products (name, price, discount_percent)
VALUES
    ('Bàn phím cơ', 1000, 10),
    ('Chuột Gaming', 2000, 70);
CREATE OR REPLACE PROCEDURE calculate_discount(
    p_id INT,
    INOUT p_final_price NUMERIC DEFAULT 0
)
    LANGUAGE plpgsql
AS $$
DECLARE
    v_price NUMERIC;
    v_discount INT;
BEGIN
    SELECT price, discount_percent INTO v_price, v_discount
    FROM products
    WHERE id = p_id;

    IF v_discount > 50 THEN
        v_discount := 50;
    END IF;

    p_final_price := v_price - (v_price * v_discount / 100);

    UPDATE products
    SET price = p_final_price
    WHERE id = p_id;

    IF v_price IS NULL THEN
        RAISE NOTICE 'Không tìm thấy sản phẩm có ID %', p_id;
    END IF;
END;
$$;
DO $$
    DECLARE
        p_final_price NUMERIC;
    BEGIN
        CALL calculate_discount(2, p_final_price);
        RAISE NOTICE 'Giá sau khi giảm của sản phẩm ID 2 là: %', p_final_price;
    END $$;
SELECT * FROM products WHERE id = 2;