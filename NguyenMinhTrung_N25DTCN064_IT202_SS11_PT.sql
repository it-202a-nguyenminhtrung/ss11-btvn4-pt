CREATE DATABASE dept_db;
USE dept_db;

-- 1. Bảng Bệnh nhân (Patients)
CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);


-- 8. Bảng Công nợ Bệnh nhân (Patient_Invoices)
CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- Chèn Bệnh nhân
INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

-- Chèn Công nợ Bệnh nhân
INSERT INTO Patient_Invoices (patient_id, total_due) VALUES
(1, 1500000.00), -- Đã sửa: Nợ 1.5tr để test bài Giải phóng giường bệnh
(2, 0),
(3, 0);

DROP PROCEDURE IF EXISTS GetPatientDebt;
DELIMITER // 

CREATE PROCEDURE GetPatientDebt (
    IN p_id INT, 
    IN p_phone VARCHAR(15), 
    OUT v_total_debt DECIMAL(12,2), 
    OUT v_msg VARCHAR(255)
) 
BEGIN
	DECLARE v_found INT DEFAULT 0;
    -- Khởi tạo giá trị ban đầu
    SET v_total_debt = 0;
    SET v_msg = '';
	
    IF p_id IS NULL AND p_phone IS NULL THEN
		SET v_msg = 'Lỗi: Thiếu thông tin tra cứu (ID hoặc SĐT)';
        SET v_total_debt = 0;
	ELSEIF p_id IS NOT NULL AND p_phone IS NOT NULL THEN
		SELECT COUNT(*), COALESCE(MAX(pi.total_due), 0) INTO v_found, v_total_debt
        FROM patients p
        JOIN Patient_Invoices pi ON pi.patient_id = p.patient_id
        WHERE p.patient_id = p_id AND p.phone = p_phone;
        
        IF v_found = 0 THEN
			SET v_msg = 'Không tìm thấy bệnh nhân khớp ID và số điện thoại';
		ELSE 
			SET v_msg = 'Tra cứu thành công';
        END IF;
    -- TRƯỜNG HỢP 1: Ưu tiên tra cứu theo ID bệnh nhân
    ELSEIF p_id IS NOT NULL THEN 
        SELECT COUNT(*), COALESCE(MAX(pi.total_due), 0) INTO v_found, v_total_debt
        FROM patients p
        JOIN Patient_Invoices pi ON pi.patient_id = p.patient_id
        WHERE p.patient_id = p_id;
        
        IF v_found = 0 THEN
			SET v_msg = 'Không tìm thấy bệnh nhân khớp ID và số điện thoại';
		ELSE 
			SET v_msg = 'Tra cứu thành công';
        END IF;

    -- TRƯỜNG HỢP 2: Nếu không có ID, tra cứu theo Số điện thoại
    ELSEIF p_phone IS NOT NULL THEN 
        SELECT COUNT(*), COALESCE(MAX(pi.total_due), 0) INTO v_found, v_total_debt
        FROM patients p
        JOIN Patient_Invoices pi ON pi.patient_id = p.patient_id
        WHERE p.phone = p_phone;
        
        IF v_found = 0 THEN
			SET v_msg = 'Không tìm thấy bệnh nhân khớp ID và số điện thoại';
		ELSE 
			SET v_msg = 'Tra cứu thành công';
        END IF;
    END IF;

END //
DELIMITER ;

CALL GetPatientDebt (1, NULL, @total_dept, @msg);
SELECT @total_dept, @msg;

CALL GetPatientDebt (NULL, '0923333444', @total_dept, @msg);
SELECT @total_dept, @msg;

CALL GetPatientDebt (NULL, NULL, @total_dept, @msg);
SELECT @total_dept, @msg;

CALL GetPatientDebt (10, '0123456789', @total_dept, @msg);
SELECT @total_dept, @msg;

