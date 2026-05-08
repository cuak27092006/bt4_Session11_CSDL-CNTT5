 /*
 Phần A
1. I/O
Input
IN p_patient_id INT
IN p_phone VARCHAR(15)
Output
OUT p_total_due DECIMAL(18,2)
OUT p_message VARCHAR(100)
2. Đề xuất 2 giải pháp
Cách 1 — IF...ELSE
Nếu có ID → tìm theo ID
Nếu không có ID nhưng có Phone → tìm theo Phone
Nếu NULL cả 2 → báo lỗi
Cách 2 — WHERE linh hoạt
WHERE patient_id = p_patient_id
   OR phone = p_phone
3. So sánh
Cách	         Ưu điểm					Nhược điểm
IF...ELSE	     Dễ đọc, dễ kiểm soát		Code dài hơn
WHERE 			 linh hoạt	Code ngắn		Khó xử lý NULL
Chọn:
→ Dùng IF...ELSE vì dễ kiểm tra lỗi và đúng nghiệp vụ hơn.

Phần B
1. Luồng xử lý
Kiểm tra NULL cả ID và Phone
Nếu NULL → báo lỗi
Nếu có ID → tìm theo ID
Nếu có Phone → tìm theo Phone
Nếu không tồn tại → nợ = 0 + báo không tìm thấy
Nếu tồn tại → trả tổng nợ  */

USE RikkeiClinicDB;
DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(18,2),
    OUT p_message VARCHAR(100)
)
BEGIN

    -- NULL cả 2
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
    
        SET p_total_due = 0;
        SET p_message = 'Lỗi: Thiếu thông tin tra cứu';

    -- Tìm theo ID
    ELSEIF p_patient_id IS NOT NULL THEN
    
        SELECT total_due
        INTO p_total_due
        FROM Patient_Invoices
        WHERE patient_id = p_patient_id;

    -- Tìm theo Phone
    ELSE
    
        SELECT pi.total_due
        INTO p_total_due
        FROM Patient_Invoices pi
        JOIN Patients p
            ON pi.patient_id = p.patient_id
        WHERE p.phone = p_phone;

    END IF;

    -- Không tìm thấy
    IF p_total_due IS NULL THEN
    
        SET p_total_due = 0;
        SET p_message = 'Không tìm thấy bệnh nhân';

    ELSE
    
        SET p_message = 'Tra cứu thành công';

    END IF;

END //

DELIMITER ;

-- Chỉ truyền ID
CALL GetPatientDebt(1,NULL,@debt,@msg);
SELECT @debt,@msg;
-- Chỉ truyền Phone
CALL GetPatientDebt(NULL,'0901111222',@debt,@msg);
SELECT @debt,@msg;
-- NULL cả 2
CALL GetPatientDebt(NULL,NULL,@debt,@msg);
SELECT @debt,@msg;
-- Không tồn tại
CALL GetPatientDebt(999,NULL,@debt,@msg);
SELECT @debt,@msg;