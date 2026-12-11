# ADR 0001: Chỉ `InventoryService` được sửa tồn kho

- Trạng thái: Chấp nhận
- Ngày: 2026-10-31

## Bối cảnh
Báo cáo và thẻ kho đều tính từ `stock_transactions`. Nếu nơi nào đó sửa thẳng
`inventories.quantity`, bất biến `tồn = tổng giao dịch` bị phá và số liệu sai âm thầm.

## Quyết định
Mọi thay đổi tồn đi qua `InventoryService` trong `@Transactional`, khóa dòng
`PESSIMISTIC_WRITE` theo `product_id` tăng dần (tránh deadlock), và luôn ghi một dòng
`stock_transactions`. Dữ liệu seed cũng đi qua service này. Sổ giao dịch chỉ ghi thêm.

## Hệ quả
- Có test bất biến và test đồng thời bảo vệ quyết định này.
- Sửa `InventoryService` bắt buộc chạy lại toàn bộ test trước khi commit.
- Tính năng mới (chuyển kho, lô hàng) phải dùng lại service này, không đi đường tắt.
