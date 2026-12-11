# ADR 0002: Giá vốn bình quân gia quyền theo từng kho

- Trạng thái: Chấp nhận
- Ngày: 2026-10-31

## Bối cảnh
Cần một phương pháp tính giá vốn đủ đơn giản để giải thích và kiểm thử, không đòi hỏi
quản lý lô hàng.

## Quyết định
`giá vốn mới = (tồn cũ × giá vốn cũ + SL nhập × giá nhập) / (tồn cũ + SL nhập)`; tồn cũ ≤ 0
thì lấy giá nhập. Xuất kho không đổi giá vốn, chỉ ghi giá vốn lúc xuất vào dòng phiếu.
Kiểm kê điều chỉnh không đổi giá vốn.

## Hệ quả
- Báo cáo giá trị tồn của kỳ quá khứ dùng giá vốn hiện tại (xem `GIA_DINH.md` §3.3).
- Muốn theo dõi hạn sử dụng cần chuyển sang FIFO theo lô, là thay đổi lớn ở lõi kho
  và sẽ cần ADR mới thay thế ADR này.
