/*
Phần A: Phân tích
	- Call tái hiện: CALL AddInventory(10, -100)
    - Giải thích: p_quantity âm vẫn được cộng trực tiếp → làm stock_quantity giảm → gây mất hàng.
*/
-- Phần B: Sửa chữa mã nguồn
-- Lệnh DROP xóa thủ tục cũ:
DROP PROCEDURE IF EXISTS AddInventory;
-- Viết lệnh CREATE tạo lại thủ tục AddInventory mới:
DELIMITER \\
CREATE PROCEDURE AddInventory(IN p_item_id INT, IN p_quantity INT)
BEGIN
    IF p_quantity > 0 THEN
        UPDATE Inventory
        SET stock_quantity = stock_quantity + p_quantity
        WHERE item_id = p_item_id;
    END IF;
END \\
DELIMITER ;