# Nội dung yêu cầu bài tập phân tích session 11

# Phần A: Phân tích & Đề xuất đa giải pháp

1. Định nghĩa I/O: Xác định rõ số lượng và loại tham số (IN, OUT, INOUT) cần dùng.
   Có 4 tham số:
   - Tham số 1: IN p_id INT
   - Tham số 2: p_phone VARCHAR(15)
   - OUT v_total_dept DECIMAL(12,2)
   - OUT v_msg VARCHAR(255)
2. Đề xuất 2 giải pháp: Bằng kiến thức về cấu trúc rẽ nhánh hoặc mệnh đề truy vấn linh hoạt, hãy đề xuất bằng lời ít nhất 2 cách viết logic bên trong Procedure để xử lý yêu cầu "tìm theo ID hoặc Phone".
   Đề xuất 2 giải pháp:
   - Thứ nhất em sẽ dùng cú pháp câu lệnh rẽ nhánh để duyệt ra từng trường hợp trường hợp 1 là kiểm tra cả id và phone đều null, trường hợp 2 kiểm tra xem cả id và phone đều nhập đúng, trường hợp 3 kiểm tra id có nhưng phone null, trường hợp 4 kiểm tra id null và phone có, mỗi trường hợp sẽ có từng log riêng trong v_msg

   ```sql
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
            SET v_msg = 'Không tìm thấy bệnh nhân khớp ID và số điện thoại'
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
            SET v_msg = 'Không tìm thấy bệnh nhân khớp ID và số điện thoại'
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
   ```

   - Thứ hai em chọn cách dùng select link hoạt khi vẫn sẽ join lại giống một phần của cách 1 nhưng mà nó chỉ sử dụng 2 vòng if để kiểm tra có 1 trong 2 trường có dữ liệu khác null hay không rồi mới join lại và kiểm tra điều kiện theo toán tử or cho các trường hợp.

   ```sql
   IF p_id IS NULL AND p_phone IS NULL THEN
        SET v_total_dept = 0;
        SET v_msg = 'Vui lòng nhập ID hoặc số điện thoại';
    ELSE

        SELECT pi.total_due INTO v_total_dept
        FROM Patients p
        JOIN Patient_Invoices pi
            ON p.patient_id = pi.patient_id
        WHERE
            (p_id IS NOT NULL AND p.patient_id = p_id)
            OR
            (p_id IS NULL AND p_phone IS NOT NULL AND p.phone = p_phone)
        LIMIT 1;

        IF v_total_dept IS NULL THEN
            SET v_total_dept = 0;
            SET v_msg = 'Không tìm thấy bệnh nhân';
        ELSE
            SET v_msg = 'Tra cứu thành công';
        END IF;

    END IF;
   ```

3. So sánh & Lựa chọn: Lập bảng so sánh Ưu/Nhược điểm của 2 cách trên.

|        | Ưu điểm                                                                       | Nhược điểm                                                                                     |
| ------ | ----------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| Cách 1 | Thể hiện rõ được logic, Dễ đọc, dễ debug, Dễ thêm xử lý riêng từng trường hợp | Bị lặp code, Càng nhiều điều kiện code càng rối, Dễ sinh “nhánh chết”                          |
| Cách 2 | Sự đơn giản với cú pháp phổ biến, Dễ mở rộng điều kiện tìm kiếm, Ít lặp code  | Mệnh đề where dễ rồi với nhiều toán tử logic biến, Khó debug hơn, OR có thể làm giảm hiệu năng |

# Thiết kế luồng code:

# Thiết kế luồng xử lý Procedure GetPatientDebt

- B1: Tạo Stored Procedure `GetPatientDebt` với 4 tham số:
  - `p_id`: mã bệnh nhân truyền vào.
  - `p_phone`: số điện thoại bệnh nhân truyền vào.
  - `v_total_dept`: biến OUT trả về tổng nợ.
  - `v_msg`: biến OUT trả về thông báo trạng thái.

- B2: Khởi tạo giá trị mặc định:
  - Gán `v_total_dept = 0`.
  - Gán `v_msg = ''`.
  - Khai báo biến `v_count` để kiểm tra dữ liệu có tồn tại hay không.

- B3: Kiểm tra nếu người dùng có nhập `p_id`.
  - Nếu `p_id IS NOT NULL`, hệ thống ưu tiên tìm kiếm theo mã bệnh nhân.
  - Đếm số bản ghi trong bảng `Patient_Invoices` có `patient_id = p_id`.

- B4: Xử lý kết quả khi tìm theo `p_id`.
  - Nếu `v_count > 0`, tức là tìm thấy bệnh nhân có công nợ:
    - Lấy `total_due` từ bảng `Patient_Invoices`.
    - Gán kết quả vào `v_total_dept`.
    - Gán `v_msg = 'Tra cứu thành công'`.
  - Nếu `v_count = 0`, tức là không tìm thấy bệnh nhân:
    - Gán `v_total_dept = 0`.
    - Gán `v_msg = 'Không tìm thấy bệnh nhân'`.

- B5: Nếu không nhập `p_id` nhưng có nhập `p_phone`.
  - Kiểm tra điều kiện `p_id IS NULL AND p_phone IS NOT NULL`.
  - Đếm số bản ghi trong bảng `Patients` có `phone = p_phone`.

- B6: Xử lý kết quả khi tìm theo `p_phone`.
  - Nếu `v_count > 0`, tức là tìm thấy số điện thoại trong bảng `Patients`:
    - Dùng số điện thoại để tìm ra `patient_id`.
    - Dùng `patient_id` đó để truy vấn bảng `Patient_Invoices`.
    - Lấy `total_due` và gán vào `v_total_dept`.
    - Gán `v_msg = 'Tra cứu thành công'`.
  - Nếu `v_count = 0`, tức là số điện thoại không tồn tại:
    - Gán `v_total_dept = 0`.
    - Gán `v_msg = 'Không tìm thấy bệnh nhân'`.

- B7: Nếu người dùng không nhập cả `p_id` và `p_phone`.
  - Hệ thống không thực hiện truy vấn lấy công nợ.
  - Gán `v_total_dept = 0`.
  - Gán `v_msg = 'Không tìm thấy id hay số điện thoại'`.

- B8: Kết thúc Procedure.
  - Frontend hoặc người dùng nhận kết quả thông qua 2 biến OUT:
    - `v_total_dept`: tổng nợ cần hiển thị.
    - `v_msg`: trạng thái tra cứu.

- B9: Viết các lệnh `CALL` để kiểm thử các trường hợp:
  - Chỉ truyền ID.
  - Chỉ truyền Phone.
  - Không truyền cả ID và Phone.
  - Truyền dữ liệu không tồn tại.
