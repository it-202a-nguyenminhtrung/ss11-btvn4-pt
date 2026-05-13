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
CREATE PROCEDURE GetPatientDebt  (IN p_id INT, IN p_phone VARCHAR(15), OUT v_total_dept DECIMAL(12,2), OUT v_msg VARCHAR(255)) 
BEGIN
	SET v_total_dept = NULL;
	SET v_msg = '';
    
	IF p_id IS NOT NULL THEN 
		SELECT total_due INTO v_total_dept FROM Patient_Invoices WHERE patient_id = p_id;
        IF v_total_dept IS NULL THEN
            SET v_total_dept = 0;
            SET v_msg = 'Không tìm thấy bệnh nhân';
        ELSE
            SET v_msg = 'Tra cứu thành công';
        END IF;
    ELSEIF p_id IS NULL AND p_phone IS NOT NULL THEN 
		SELECT total_due INTO v_total_dept FROM Patient_Invoices WHERE (SELECT patient_id FROM Patients WHERE phone = p_phone) = patient_id;
        IF v_total_dept IS NULL THEN
            SET v_total_dept = 0;
            SET v_msg = 'Không tìm thấy bệnh nhân';
        ELSE
            SET v_msg = 'Tra cứu thành công';
        END IF;
    ELSEIF p_id IS NOT NULL AND p_phone IS NULL THEN 
		SET v_msg = 'Tra cứu thất bại';
        SET v_total_dept = 0;
	ELSE 
		SET v_msg = 'Không tìm thấy id hay số điện thoại';
	END IF;
END //
DELIMITER ;

CALL GetPatientDebt (2, NULL, @total_dept, @msg);
SELECT @total_dept, @msg;

CALL GetPatientDebt (NULL, '0923333444', @total_dept, @msg);
SELECT @total_dept, @msg;

CALL GetPatientDebt (NULL, NULL, @total_dept, @msg);
SELECT @total_dept, @msg;

CALL GetPatientDebt (10, '0123456789', @total_dept, @msg);
SELECT @total_dept, @msg;

