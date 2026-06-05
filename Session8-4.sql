CREATE TABLE oddb.products (
        id SERIAL PRIMARY KEY,
        name VARCHAR(100),
        price NUMERIC,
        discount_percent INT
);

TRUNCATE TABLE oddb.products RESTART IDENTITY;
INSERT INTO oddb.products (name, price, discount_percent) VALUES
         ('Laptop Dell XPS', 15000000, 10),
         ('Chuột không dây', 500000, 20),
         ('Tai nghe Bluetooth', 1200000, 60),   -- Giảm 60% (sẽ giới hạn còn 50%)
         ('Bàn phím cơ', 1200000, 30),
         ('Màn hình LG', 4500000, 15),
         ('USB 32GB', 200000, 70);

CREATE OR REPLACE PROCEDURE oddb.calculate_discount(
    IN p_id INT,
    OUT p_final_price NUMERIC
)

LANGUAGE plpgsql
as $$
DECLARE v_name VARCHAR(100);
        v_price NUMERIC;
        v_discount_percent INT;
        v_actual_discount INT;
BEGIN
    SELECT name, price, discount_percent
    INTO v_name, v_price, v_discount_percent
    FROM oddb.products
    WHERE id = p_id;

    -- Kiểm tra nếu sản phẩm không tồn tại
    IF NOT FOUND THEN
        RAISE EXCEPTION 'Không tìm thấy sản phẩm với ID: %', p_id;
    END IF;

    -- Giới hạn giảm giá không quá 50%
    IF v_discount_percent > 50 THEN
        v_actual_discount := 50;
        RAISE NOTICE 'Sản phẩm "%" giá là % chỉ được giảm %', v_name,v_price, v_actual_discount;
    ELSE
        v_actual_discount := v_discount_percent;
        RAISE NOTICE 'Sản phẩm "%" giá % được giảm %', v_name, v_price, v_actual_discount;
    end if;

    -- Tính giá sau giảm
    p_final_price := v_price - (v_price * v_actual_discount/100);


    -- Cập nhật lại cột price thành giá sau giảm
    UPDATE oddb.products
    SET price = p_final_price
    WHERE id = p_id;
end;
$$;

DO
$$
    DECLARE p_final_price NUMERIC;
    BEGIN
        CALL oddb.calculate_discount(2,p_final_price);
        RAISE NOTICE 'Giá sản phẩm sau khi giảm: % ',p_final_price;
    end;
$$;


SELECT  id,
        name,
        price,
        discount_percent
FROM oddb.products
ORDER BY  id;

