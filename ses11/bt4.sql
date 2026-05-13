/*
1. Định nghĩa Input / Output
	- Input (IN)
		p_patient_id INT : có thể NULL
		p_phone VARCHAR(15) : có thể NULL
	- Output (OUT)
		p_total_debt DECIMAL(18,2) : Tổng nợ
		p_message VARCHAR(255) : Trạng thái
2. Đề xuất 2 giải pháp
Cách 1 – IF...ELSE (rẽ nhánh rõ ràng)
	Logic:
		Nếu cả 2 NULL → báo lỗi ngay
		Nếu có ID → ưu tiên tìm theo ID
		Nếu không có ID → tìm theo Phone
Cách 2 – Query linh hoạt (WHERE động)
	Logic:
		Dùng điều kiện OR trong WHERE
		Chỉ lọc khi tham số không NULL
 Tiêu chí        IF...ELSE         WHERE linh hoạt     

 Dễ hiểu         Rất rõ ràng       Hơi khó đọc         
 Hiệu năng       (index chuẩn)  Có thể kém hơn (OR) 
 Kiểm soát logic  Cao               Thấp hơn            
 Debug            Dễ                Khó                 
 Mở rộng         Trung bình        Linh hoạt 
 
 ------
PHẦN B – THIẾT KẾ & TRIỂN KHAI
1. Luồng xử lý
Nếu ID và Phone đều NULL
→ return lỗi ngay
Nếu có ID
→ tìm theo ID
Nếu không có ID nhưng có Phone
→ tìm theo Phone
Nếu không tìm thấy
→ debt = 0 + message
Nếu tìm thấy
→ tính tổng nợ
*/
-- Demo code
DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_count INT DEFAULT 0;

    -- Case 1: cả 2 NULL
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_debt = 0;
        SET p_message = 'Lỗi: Phải nhập ID hoặc Số điện thoại';
    
    ELSE
        -- Kiểm tra tồn tại
        IF p_patient_id IS NOT NULL THEN
            SELECT COUNT(*) INTO v_count
            FROM Patients
            WHERE patient_id = p_patient_id;
        ELSE
            SELECT COUNT(*) INTO v_count
            FROM Patients
            WHERE phone = p_phone;
        END IF;

        -- Không tìm thấy
        IF v_count = 0 THEN
            SET p_total_debt = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';

        ELSE
            -- Tính tổng nợ
            IF p_patient_id IS NOT NULL THEN
                SELECT SUM(debt) INTO p_total_debt
                FROM Patients
                WHERE patient_id = p_patient_id;
            ELSE
                SELECT SUM(debt) INTO p_total_debt
                FROM Patients
                WHERE phone = p_phone;
            END IF;

            SET p_total_debt = IFNULL(p_total_debt, 0);
            SET p_message = 'Tra cứu thành công';
        END IF;

    END IF;

END //

DELIMITER ;

--  Chỉ truyền ID
CALL GetPatientDebt(1, NULL, @debt, @msg);
SELECT @debt, @msg;

--  Chỉ truyền Phone
CALL GetPatientDebt(NULL, '0987654321', @debt, @msg);
SELECT @debt, @msg;

-- NULL cả ID và Phone
CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt, @msg;

-- Dữ liệu không tồn tại
CALL GetPatientDebt(9999, NULL, @debt, @msg);
SELECT @debt, @msg;