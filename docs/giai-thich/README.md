# Tài liệu giải thích theo giai đoạn

Tám tài liệu dưới đây giải thích hệ thống được xây dựng như thế nào, theo đúng tám giai đoạn
thực hiện. Văn phong dành cho **người đã quen PHP (Laravel) và mới chuyển sang Java + React**:
mỗi khái niệm mới đều có một dòng đối chiếu với thứ tương đương bên PHP.

Mỗi tài liệu có cùng một bố cục:

1. Mục tiêu của giai đoạn
2. Các file chính và vai trò của từng file
3. Luồng xử lý một request tiêu biểu: frontend → controller → service → repository → CSDL
4. Khái niệm mới, đối chiếu với PHP/Laravel
5. Câu hỏi hội đồng có thể hỏi, kèm gợi ý trả lời

| # | Tài liệu | Nội dung chính |
|---|---|---|
| 1 | [01-khung-du-an.md](01-khung-du-an.md) | Dựng khung: Docker Compose, Spring Boot, React + Vite, quy ước dự án |
| 2 | [02-co-so-du-lieu.md](02-co-so-du-lieu.md) | Flyway, 22 bảng, entity, repository, **bất biến tồn = tổng giao dịch** |
| 3 | [03-xac-thuc-phan-quyen.md](03-xac-thuc-phan-quyen.md) | JWT, refresh token, BCrypt, phân quyền hai tầng (vai trò + kho) |
| 4 | [04-danh-muc.md](04-danh-muc.md) | CRUD danh mục, xóa mềm, kiểm tra dữ liệu hai phía, bộ lọc trên URL |
| 5 | [05-loi-kho.md](05-loi-kho.md) | **Phần quan trọng nhất.** `InventoryService`, khóa dòng, chống deadlock, giá vốn bình quân |
| 6 | [06-bao-cao-dashboard.md](06-bao-cao-dashboard.md) | Dữ liệu demo, dashboard, báo cáo, xuất Excel/PDF, gợi ý nhập hàng |
| 7 | [07-mo-rong.md](07-mo-rong.md) | Kiểm kê, quét mã vạch, in tem, giao diện tối, màn hình nhỏ |
| 8 | [08-hoan-thien.md](08-hoan-thien.md) | Docker, triển khai Netlify/Render/Aiven, rà soát bảo mật, tài liệu |

## Nên đọc theo thứ tự nào

- **Đọc để hiểu toàn bộ hệ thống:** đọc tuần tự từ 1 đến 8.
- **Chuẩn bị bảo vệ, có ít thời gian:** đọc kỹ **bài 5** (lõi kho) và **bài 3** (phân quyền).
  Đây là hai phần hội đồng hay hỏi nhất vì chúng quyết định phần mềm có đúng đắn hay không.
- **Chỉ cần biết cách chạy và triển khai:** đọc bài 1 và bài 8, rồi xem
  [README ở gốc dự án](../../README.md).

## Tổng hợp các câu hỏi hội đồng

Tám tài liệu có tổng cộng 41 câu hỏi kèm gợi ý trả lời. Nhóm theo chủ đề:

| Chủ đề | Xem ở bài |
|---|---|
| Vì sao chọn công nghệ này | 1, 8 |
| Thiết kế cơ sở dữ liệu, vì sao hai bảng tồn kho và giao dịch | 2 |
| Bảo mật, lưu token, chống dò mật khẩu | 3 |
| Phân quyền, vì sao STAFF không thấy giá vốn | 3, 4 |
| Tồn kho không âm, xử lý đồng thời, deadlock | 5 |
| Giá vốn bình quân gia quyền, vì sao không FIFO | 5, 6 |
| Phiếu đã duyệt không sửa được | 5 |
| Số liệu báo cáo có khớp thẻ kho không | 6 |
| Gợi ý nhập hàng dựa trên cơ sở nào | 6 |
| Kiểm kê, quét mã vạch | 7 |
| Triển khai, hạn chế của gói miễn phí | 8 |
