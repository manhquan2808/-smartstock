# ADR 0004: SSE và `@Scheduled` chạy trong một tiến trình

- Trạng thái: Chấp nhận (có giới hạn)
- Ngày: 2026-10-31

## Bối cảnh
Hệ thống chạy một bản backend trên gói miễn phí.

## Quyết định
Danh sách kết nối SSE lưu trong bộ nhớ; `@Scheduled` không có khóa phân tán. Giao diện vẫn
hỏi lại số thông báo chưa đọc mỗi 60 giây để không phụ thuộc hoàn toàn vào SSE.

## Hệ quả
- Chạy từ hai bản backend trở lên thì thông báo realtime không tới mọi người dùng và
  email báo cáo tồn thấp bị gửi trùng.
- Khi cần mở rộng: Redis Pub/Sub cho SSE và ShedLock cho tác vụ hẹn giờ. Làm khi có nhu cầu
  thật, không làm trước.
