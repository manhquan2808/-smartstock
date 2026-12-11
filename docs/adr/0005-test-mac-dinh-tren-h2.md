# ADR 0005: Test mặc định trên H2, kiểm chứng lại trên MySQL

- Trạng thái: Chấp nhận
- Ngày: 2026-10-31

## Bối cảnh
Người chấm và máy phát triển (Windows 8 GB, không có Docker) cần chạy được `mvnw test`.
Nhưng khóa dòng `SELECT ... FOR UPDATE` và kiểu `DECIMAL` phải được kiểm chứng trên MySQL thật.

## Quyết định
Hồ sơ `test` dùng H2 chế độ MySQL; hồ sơ `mysqltest` chạy cùng bộ test trên MySQL 8, chọn bằng
`-DtestDb=mysql` qua `TestProfileResolver`. Không dùng `@ActiveProfiles("test")` cố định.

## Hệ quả
- CI phải chạy cả hai chế độ (Pha 1), vì chỉ H2 thì chưa chứng minh được hành vi khóa dòng.
