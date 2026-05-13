/*
1. Cần xác định Input / Output
	- Input -
		p_total_cost: DECIMAL (tổng chi phí)
		p_type: VARCHAR (diện bệnh nhân: 'BHYT', 'VIP', 'THUONG')
	- Output -
		p_final_amount: DECIMAL (số tiền phải thu) → OUT
		p_message: VARCHAR (thông báo) → OUT
2. Giải pháp & các bước
	- Kiểm tra nếu p_total_cost < 0 → trả lỗi
	- Dựa vào p_type để tính:
		 BHYT → 20%
		 VIP → 90%
		 THUONG → 100%
	Gán kết quả + thông báo

*/
-- Xóa Procedure cũ
DROP PROCEDURE IF EXISTS CalculateBill;
-- Tạo Procedure mới
DELIMITER //
CREATE PROCEDURE CalculateBill(
    IN p_total_cost DECIMAL(18,2),
    IN p_type VARCHAR(10),
    OUT p_final_amount DECIMAL(18,2),
    OUT p_message VARCHAR(100)
)
BEGIN
    IF p_total_cost < 0 THEN
        SET p_final_amount = 0;
        SET p_message = 'Lỗi: Chi phí không hợp lệ';

    ELSEIF p_type = 'BHYT' THEN
        SET p_final_amount = p_total_cost * 0.2;
        SET p_message = 'Đã tính toán xong';

    ELSEIF p_type = 'VIP' THEN
        SET p_final_amount = p_total_cost * 0.9;
        SET p_message = 'Đã tính toán xong';

    ELSE
        SET p_final_amount = p_total_cost;
        SET p_message = 'Đã tính toán xong';
    END IF;
END //
DELIMITER ;
-- Kiểm thử:

-- TH BHYT
CALL CalculateBill(1000000, 'BHYT', @tien, @msg);
SELECT @tien, @msg;
-- TH VIP
CALL CalculateBill(1000000, 'VIP', @tien, @msg);
SELECT @tien, @msg;
-- TH THUONG
CALL CalculateBill(1000000, 'THUONG', @tien, @msg);
SELECT @tien, @msg;
-- TH Chi phí âm
CALL CalculateBill(-500000, 'VIP', @tien, @msg);
SELECT @tien, @msg;