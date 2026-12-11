# Nhật ký quyết định kiến trúc (ADR)

Mỗi ADR ghi **một** quyết định: bối cảnh, phương án đã chọn, hệ quả. ADR đã chấp nhận
không sửa nội dung; muốn đổi thì tạo ADR mới và đánh dấu ADR cũ là `Bị thay thế`.

Các quyết định nghiệp vụ nhỏ hơn vẫn nằm trong [../GIA_DINH.md](../GIA_DINH.md).

| Số | Quyết định | Trạng thái |
|---|---|---|
| [0001](0001-inventory-service-la-cua-duy-nhat.md) | Chỉ `InventoryService` được sửa tồn kho | Chấp nhận |
| [0002](0002-gia-von-binh-quan-gia-quyen.md) | Giá vốn bình quân gia quyền theo từng kho | Chấp nhận |
| [0003](0003-access-token-trong-bo-nho.md) | Access token trong bộ nhớ, refresh token trong cookie HttpOnly | Chấp nhận |
| [0004](0004-sse-va-scheduled-trong-mot-tien-trinh.md) | SSE và `@Scheduled` chạy trong một tiến trình | Chấp nhận (có giới hạn) |
| [0005](0005-test-mac-dinh-tren-h2.md) | Test mặc định trên H2, kiểm chứng lại trên MySQL | Chấp nhận |

## Mẫu

```markdown
# ADR NNNN: <tiêu đề>

- Trạng thái: Đề xuất | Chấp nhận | Bị thay thế bởi ADR MMMM
- Ngày: yyyy-MM-dd

## Bối cảnh
## Quyết định
## Hệ quả
```
