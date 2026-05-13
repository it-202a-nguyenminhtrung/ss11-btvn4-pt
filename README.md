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
   - Thức nhất em sẽ dùng if việc dùng if và elseif liên tục so sánh từng trạng thái của 2 tham số truyền vào như trường hợp có id mà không có điện thoại có điện thoại mà không có id có hoặc không có cả 2.
   - Thứ 2 em sẽ dùng select linh hoạt khi em sẽ join 2 bảng lại và lấy ra tổng nợ sau đó check tổng nợ có = 0 không
3. So sánh & Lựa chọn: Lập bảng so sánh Ưu/Nhược điểm của 2 cách trên.

|        | Ưu điểm                                                                       | Nhược điểm                                                                                     |
| ------ | ----------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------- |
| Cách 1 | Thể hiện rõ được logic, Dễ đọc, dễ debug, Dễ thêm xử lý riêng từng trường hợp | Bị lặp code, Càng nhiều điều kiện code càng rối, Dễ sinh “nhánh chết”                          |
| Cách 2 | Sự đơn giản với cú pháp phổ biến, Dễ mở rộng điều kiện tìm kiếm, Ít lặp code  | Mệnh đề where dễ rồi với nhiều toán tử logic biến, Khó debug hơn, OR có thể làm giảm hiệu năng |

# Thiết kế luồng code:

- B1: Tạo procedure
- B2: Xét từng trường hợp về trạng thái của id và phone
  - B3: Nếu id hoặc phone không null thì select ra tổng nợ
  - B4: Kiểm tra số nợ đó có Null không
    - B5: Nếu NULL thì in lỗi không tìm thấy thông tin và gán tổng nợ bằng 0
    - B6: Nếu không Null thì thông báo thành công
- B7: Xét các trường hợp còn lại tương tự các bước trên
- B8: Chạy procedure và kiểm tra kết quả
