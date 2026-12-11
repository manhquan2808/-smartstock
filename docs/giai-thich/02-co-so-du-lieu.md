# Giai đoạn 2 — Cơ sở dữ liệu, entity và repository

---

## 1. Mục tiêu của giai đoạn

Thiết kế xong toàn bộ lược đồ cơ sở dữ liệu (22 bảng) và ánh xạ sang các lớp Java, để các giai
đoạn sau chỉ việc viết nghiệp vụ mà không phải sửa bảng nữa.

Tiêu chí hoàn thành: chạy ứng dụng trên một cơ sở dữ liệu **rỗng hoàn toàn** thì Flyway tạo đủ
bảng và Hibernate xác nhận entity khớp với bảng (không có lỗi validate).

---

## 2. Các file chính và vai trò

### Migration — nguồn sự thật của lược đồ

| File | Nội dung |
|---|---|
| `V1__create_user_and_warehouse_tables.sql` | `users`, `user_warehouses`, `warehouses`, `refresh_tokens`, `password_reset_tokens` |
| `V2__create_catalog_tables.sql` | `categories`, `units`, `products`, `suppliers`, `customers` |
| `V3__create_inventory_tables.sql` | `inventories`, `stock_transactions`, `document_sequences` |
| `V4__create_receipt_and_issue_tables.sql` | `stock_receipts`, `stock_receipt_items`, `stock_issues`, `stock_issue_items` |
| `V5__create_stocktake_tables.sql` | `stocktakes`, `stocktake_items` |
| `V6__create_notification_audit_setting_tables.sql` | `notifications`, `audit_logs`, `app_settings` |
| `V7__insert_baseline_data.sql` | Dữ liệu tối thiểu để đăng nhập được: 3 kho, tài khoản admin, một ít danh mục, cấu hình mặc định |

### Entity — ánh xạ bảng sang lớp Java

| File | Bảng |
|---|---|
| `common/BaseEntity.java` | Lớp cha: `id`, `createdAt`, `updatedAt` |
| `common/AuditableEntity.java` | Lớp cha mở rộng: thêm `createdBy`, `updatedBy` |
| `user/User.java` | `users` |
| `warehouse/Warehouse.java` | `warehouses` |
| `catalog/Product.java`, `Category.java`, `Unit.java`, `Supplier.java`, `Customer.java` | Nhóm danh mục |
| `inventory/Inventory.java` | `inventories` — tồn kho hiện tại |
| `inventory/StockTransaction.java` | `stock_transactions` — sổ giao dịch |
| `receipt/StockReceipt.java`, `StockReceiptItem.java` | Phiếu nhập và dòng hàng |
| `issue/StockIssue.java`, `StockIssueItem.java` | Phiếu xuất và dòng hàng |
| `stocktake/Stocktake.java`, `StocktakeItem.java` | Kiểm kê |

### Repository — truy vấn

| File | Điểm đáng chú ý |
|---|---|
| `inventory/InventoryRepository.java` | Có `findForUpdate` dùng `@Lock(PESSIMISTIC_WRITE)` và truy vấn `findInventoryMismatches()` để kiểm tra bất biến |
| `inventory/StockTransactionRepository.java` | Các truy vấn tổng hợp cho báo cáo |
| `catalog/ProductRepository.java` | Truy vấn tìm kiếm có phân trang, dùng `@EntityGraph` để tránh N+1 |

---

## 3. Quyết định thiết kế quan trọng nhất: hai bảng, không phải một

Chỗ dễ làm sai nhất của một hệ thống kho là lưu tồn kho ở **một** bảng rồi sửa trực tiếp mỗi
lần nhập/xuất. Khi đó, nếu số liệu sai thì không có cách nào biết sai từ đâu.

Dự án này dùng hai bảng:

```
stock_transactions  — SỔ GIAO DỊCH, chỉ GHI THÊM
  Mỗi lần tồn thay đổi là một dòng mới: nhập +50, xuất -3, điều chỉnh -2...
  Không bao giờ sửa, không bao giờ xóa dòng cũ.

inventories         — TỒN HIỆN TẠI, là bản tổng hợp cho nhanh
  Mỗi cặp (sản phẩm, kho) một dòng, có quantity và avg_cost.
```

Và một **bất biến** buộc hai bảng phải luôn khớp nhau:

```sql
inventories.quantity == SUM(stock_transactions.quantity_change)
```

cho từng cặp `(product_id, warehouse_id)`.

**Vì sao không bỏ hẳn bảng `inventories` và tính tổng khi cần?** Vì mỗi lần mở trang tồn kho sẽ
phải cộng hàng trăm nghìn dòng giao dịch, rất chậm. Giữ bảng tổng hợp để đọc nhanh, giữ sổ giao
dịch để truy vết, và dùng bất biến trên để bảo đảm chúng không lệch nhau.

Câu truy vấn kiểm tra bất biến nằm trong [../TRUY_VAN_KIEM_TRA.sql](../TRUY_VAN_KIEM_TRA.sql),
và có test tự động `InventoryServiceIntegrationTest.batBien_tonBangTongGiaoDich`.

---

## 4. Các quy ước về kiểu dữ liệu

| Loại dữ liệu | Kiểu | Lý do |
|---|---|---|
| Tiền | `DECIMAL(18,2)` ↔ `BigDecimal` | **Không dùng `double`**: `0.1 + 0.2` trong số thực nhị phân không bằng `0.3`, tiền sẽ lệch dần |
| Số lượng | `DECIMAL(18,3)` ↔ `BigDecimal` | 3 chữ số thập phân để dùng được cho kg, lít |
| Thời điểm | `DATETIME(6)` ↔ `LocalDateTime` | Độ chính xác micro giây, cần khi sắp xếp các giao dịch xảy ra gần nhau |
| Trạng thái | `VARCHAR(20)` ↔ `enum` + `@Enumerated(EnumType.STRING)` | Lưu chữ (`COMPLETED`) chứ **không** lưu số thứ tự: nếu sau này chèn thêm một giá trị vào giữa enum, dữ liệu cũ vẫn đọc đúng |
| Xóa dữ liệu danh mục | `deleted_at DATETIME NULL` | Xóa mềm: sản phẩm đã phát sinh giao dịch không được xóa thật, nếu không sổ giao dịch cũ mất tham chiếu |

---

## 5. Luồng xử lý: ứng dụng khởi động trên cơ sở dữ liệu rỗng

```
./mvnw spring-boot:run
   |
   v
Spring Boot đọc application.yml, lấy thông tin kết nối MySQL
   |
   v
Flyway chạy TRƯỚC Hibernate
   |  - Tạo bảng flyway_schema_history nếu chưa có
   |  - Đọc bảng này xem đã chạy tới migration nào
   |  - Chạy lần lượt các file CHƯA chạy: V1, V2, ... V7
   |  - Ghi lại checksum của từng file đã chạy
   v
Hibernate với ddl-auto = validate
   |  - So sánh từng entity với bảng thật
   |  - Lệch một cột -> ứng dụng KHÔNG khởi động, báo lỗi rõ ràng
   v
Ứng dụng sẵn sàng nhận request
```

Điểm cốt lõi: **Flyway quyết định lược đồ, Hibernate chỉ kiểm tra.** Nếu đặt
`ddl-auto = update`, Hibernate sẽ tự thêm cột theo entity — nghe tiện nhưng thực tế rất nguy
hiểm: nó không bao giờ xóa cột cũ, không đổi được kiểu dữ liệu, và mỗi máy có thể ra một lược
đồ khác nhau. Khi lên môi trường thật thì không ai biết lược đồ thật đang là gì.

### Quy tắc bất di bất dịch về migration

> **Không bao giờ sửa một file migration đã chạy.**

Flyway lưu checksum của từng file. Sửa file cũ thì lần chạy sau nó báo lỗi "checksum mismatch"
và từ chối khởi động. Muốn đổi lược đồ thì **tạo file mới** `V8__mo_ta.sql`.

Quy tắc này nghe khó chịu lúc phát triển nhưng chính là thứ bảo đảm cơ sở dữ liệu trên máy
mình, máy bạn cùng nhóm và máy server luôn cùng một lược đồ.

---

## 6. Khái niệm mới, đối chiếu với PHP/Laravel

| Java / Spring | Tương đương Laravel | Khác biệt cần lưu ý |
|---|---|---|
| Flyway, file `.sql` thuần | `php artisan make:migration`, viết bằng PHP | Flyway chỉ chạy **xuôi**, không có `down()`. Muốn hoàn tác thì viết migration mới |
| `@Entity` | Model của Eloquent | Entity **không** tự biết cách lưu mình. Phải qua repository. Eloquent thì `$model->save()` |
| `@ManyToOne(fetch = LAZY)` | `belongsTo()` | `LAZY` nghĩa là chưa lấy dữ liệu liên quan tới khi thực sự dùng |
| `@EntityGraph` / `JOIN FETCH` | `with()` (eager loading) | Cùng mục đích: tránh N+1 query |
| `@Version` | — (Laravel không có sẵn) | Khóa lạc quan: mỗi lần lưu, Hibernate kiểm tra `version` còn đúng không. Nếu người khác đã sửa thì ném lỗi thay vì ghi đè âm thầm |
| `@Lock(PESSIMISTIC_WRITE)` | `sharedLock()` / `lockForUpdate()` | Sinh ra `SELECT ... FOR UPDATE`. Dòng bị khóa tới khi giao dịch kết thúc |
| `ddl-auto = validate` | — | Laravel không tự sinh bảng từ model nên không có vấn đề này |
| `BigDecimal` | `decimal` cast + bcmath | Java bắt buộc dùng `.add()`, `.multiply()` chứ không dùng `+`, `*` |

### Một cái bẫy hay gặp khi mới chuyển sang JPA

Trong Eloquent, `$product->category->name` tự động truy vấn thêm. Trong JPA, nếu
`fetch = LAZY` và đối tượng đã ra khỏi phạm vi giao dịch, truy cập `product.getCategory()
.getName()` sẽ ném `LazyInitializationException`.

Cách xử lý trong dự án này: **luôn chuyển entity thành DTO ngay trong tầng service**, khi còn
trong giao dịch. Controller chỉ nhận DTO, không bao giờ nhận entity. Nhờ vậy lỗi này không bao
giờ xảy ra, và cũng tránh được việc trả cả những cột không nên trả (ví dụ `password_hash`).

---

## 7. Câu hỏi hội đồng có thể hỏi

**1. Vì sao có cả bảng `inventories` và bảng `stock_transactions`? Có bị trùng dữ liệu không?**

Có trùng, và đó là chủ ý. `stock_transactions` là sổ ghi mọi lần tồn thay đổi, chỉ ghi thêm,
dùng để truy vết và làm nguồn cho mọi báo cáo. `inventories` là bản tổng hợp để đọc nhanh — nếu
mỗi lần mở trang tồn kho đều cộng lại hàng trăm nghìn dòng thì rất chậm. Để hai bảng không lệch
nhau, hệ thống giữ bất biến `inventories.quantity = SUM(stock_transactions.quantity_change)`,
có truy vấn kiểm tra trong `docs/TRUY_VAN_KIEM_TRA.sql` và có test tự động.

**2. Vì sao dùng `BigDecimal` chứ không dùng `double` cho tiền?**

`double` biểu diễn số theo cơ số 2 nên không lưu chính xác được các số thập phân cơ số 10. Ví dụ
`0.1 + 0.2` cho ra `0.30000000000000004`. Với tiền, sai số này cộng dồn qua hàng nghìn giao dịch
sẽ làm lệch số liệu kế toán. `BigDecimal` lưu chính xác và cho phép chỉ định rõ quy tắc làm tròn.

**3. `ddl-auto = validate` khác gì `update`? Vì sao không dùng `update` cho nhanh?**

`update` để Hibernate tự sửa bảng theo entity. Nó không bao giờ xóa cột cũ, không đổi được kiểu
dữ liệu, không thêm được ràng buộc phức tạp, và kết quả phụ thuộc thứ tự thao tác nên mỗi máy
có thể ra lược đồ khác nhau. `validate` thì chỉ kiểm tra entity có khớp bảng không: lược đồ do
Flyway quyết định, nên luôn biết chính xác cơ sở dữ liệu đang có gì.

**4. Tại sao các bảng danh mục có `deleted_at` thay vì xóa thật?**

Vì phiếu đã lập tham chiếu tới sản phẩm, nhà cung cấp, khách hàng. Xóa thật thì phiếu cũ mất
tham chiếu, báo cáo lịch sử sẽ sai hoặc lỗi. Xóa mềm giữ nguyên dữ liệu lịch sử nhưng ẩn mục đó
khỏi các danh sách chọn khi lập phiếu mới. Riêng tài khoản người dùng thì không có cả xóa mềm —
chỉ khóa, vì còn phải biết ai đã lập phiếu nào.

**5. Vì sao `version` trong bảng `inventories` lại cần, khi đã có khóa dòng `FOR UPDATE`?**

Khóa dòng bảo vệ các đường ghi đi qua `InventoryService` — đó là đường duy nhất được phép sửa
tồn. `@Version` là lớp bảo vệ thứ hai: nếu sau này có ai vô tình viết mã sửa `inventories` mà
không khóa dòng, Hibernate sẽ phát hiện `version` đã thay đổi và ném lỗi thay vì ghi đè âm thầm
mất một giao dịch. Nói cách khác: khóa bi quan ngăn xung đột xảy ra, khóa lạc quan phát hiện
xung đột nếu lớp đầu bị bỏ qua.

---

## 8. Liên kết

- Giai đoạn trước: [01-khung-du-an.md](01-khung-du-an.md)
- Giai đoạn tiếp theo: [03-xac-thuc-phan-quyen.md](03-xac-thuc-phan-quyen.md)
- Sơ đồ ERD: [../diagrams/erd.puml](../diagrams/erd.puml)
- Truy vấn kiểm tra: [../TRUY_VAN_KIEM_TRA.sql](../TRUY_VAN_KIEM_TRA.sql)
