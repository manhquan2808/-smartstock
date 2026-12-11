# ADR 0003: Access token trong bộ nhớ, refresh token trong cookie HttpOnly

- Trạng thái: Chấp nhận
- Ngày: 2026-10-31

## Bối cảnh
Token trong `localStorage` bị đọc được khi có XSS.

## Quyết định
Access token (15 phút) chỉ nằm trong biến JavaScript và mang sẵn `role`, `warehouseIds`.
Refresh token (7 ngày) nằm trong cookie `HttpOnly`, xoay vòng mỗi lần dùng, lưu bản băm
trong CSDL, thu hồi khi đăng xuất hoặc khóa tài khoản. Tải lại trang thì gọi `/api/auth/refresh`.

## Hệ quả
- Mỗi lần tải lại trang tốn thêm một request refresh.
- Đổi vai trò hoặc kho có hiệu lực chậm tối đa 15 phút. Phương án cải thiện: thêm
  `token_version` trên người dùng để vô hiệu hóa token cũ ngay (dự kiến Pha 4).
