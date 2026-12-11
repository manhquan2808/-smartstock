# Giai đoạn 5 — Lõi kho (phần quan trọng nhất)

> Đây là giai đoạn quyết định phần mềm có dùng được hay không. Mọi thứ khác chỉ là giao diện
> quanh phần này.

---

## 1. Mục tiêu của giai đoạn

- `InventoryService`: **nơi duy nhất** được phép sửa tồn kho.
- Phiếu nhập, phiếu xuất, luồng duyệt, hủy phiếu, sinh mã phiếu.
- Tra cứu tồn kho, thẻ kho, in phiếu PDF.
- Thông báo (trong web + trực tiếp qua SSE + email), nhật ký hoạt động.

Tiêu chí hoàn thành: toàn bộ unit test và test đồng thời pass.

---

## 2. Quy tắc bất di bất dịch

```
inventories.quantity == SUM(stock_transactions.quantity_change)
```

cho **mọi** cặp (sản phẩm, kho), tại **mọi** thời điểm.

Để bất biến này không bao giờ bị phá, dự án đặt một quy tắc tuyệt đối:

> **Chỉ `InventoryService` được sửa bảng `inventories`.**
> Không service nào khác được gọi `inventory.setQuantity()` hay
> `inventoryRepository.save()`.

```java
// ĐÚNG — đi qua InventoryService
inventoryService.applyIssue(movements);

// SAI — không bao giờ viết như thế này ở service khác
inventory.setQuantity(soMoi);
inventoryRepository.save(inventory);
```

Lý do: mọi thay đổi tồn **phải** kèm một dòng trong `stock_transactions`. Nếu có chỗ nào sửa
thẳng, bất biến vỡ, và từ lúc đó mọi báo cáo đều sai mà không ai biết sai từ đâu.

Có test tự động kiểm tra: `InventoryServiceIntegrationTest.batBien_tonBangTongGiaoDich`.

---

## 3. Các file chính và vai trò

| File | Vai trò |
|---|---|
| **`inventory/InventoryService.java`** | **Trái tim hệ thống.** `applyReceipt`, `applyIssue`, `applyStocktakeAdjustment`, `reverseTransactions`, `checkAvailability`, `calculateWeightedAverageCost` |
| `inventory/InventoryRepository.java` | `findForUpdate` với `@Lock(PESSIMISTIC_WRITE)`; `findInventoryMismatches()` để kiểm tra bất biến |
| `inventory/StockTransaction.java` | Entity sổ giao dịch, chỉ ghi thêm |
| `inventory/InventoryQueryService.java` | Truy vấn đọc: tra cứu tồn, thẻ kho (tách khỏi service ghi) |
| `inventory/WarehouseScope.java` | Gói phạm vi kho được xem thành một đối tượng, tránh lỗi `IN ()` rỗng |
| `document/DocumentSequenceService.java` | Sinh mã phiếu `PN/PX/KK-yyyyMMdd-xxx` an toàn khi nhiều người cùng tạo |
| `document/DocumentStatus.java` | `DRAFT → PENDING → COMPLETED / REJECTED / CANCELLED` |
| `document/DocumentNotifier.java` | Gửi thông báo khi phiếu đổi trạng thái |
| `receipt/StockReceiptService.java` | Luồng phiếu nhập: tạo, sửa, gửi duyệt, duyệt, từ chối, hủy |
| `issue/StockIssueService.java` | Luồng phiếu xuất, thêm bước kiểm tra tồn |
| `notification/NotificationStreamService.java` | Kênh SSE đẩy thông báo xuống trình duyệt |
| `audit/AuditService.java` | Ghi nhật ký hoạt động ở **giao dịch riêng** |
| `report/PdfExportService.java`, `PdfFontProvider.java` | In phiếu PDF có dấu tiếng Việt |
| `common/InsufficientStockException.java` | Lỗi "không đủ tồn", mang theo danh sách mặt hàng thiếu |

---

## 4. Luồng xử lý: duyệt một phiếu xuất

```
PUT /api/stock-issues/42/approve
   |
   v  StockIssueController  @PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
   v  StockIssueService.approve(42)   @Transactional  <-- GIAO DỊCH BẮT ĐẦU
   |
   | 1. warehouseAccessGuard.requireAccess(kho của phiếu)
   | 2. Kiểm tra trạng thái phải là PENDING
   | 3. Đổi các dòng hàng thành danh sách StockMovement
   |
   v  InventoryService.applyIssue(movements)   @Transactional(MANDATORY)
   |
   | 4. sortByProductId(movements)   <-- CHỐNG DEADLOCK
   |
   | 5. LƯỢT 1 — khóa và kiểm tra:
   |    với mỗi dòng:
   |       SELECT ... FOR UPDATE trên (product_id, warehouse_id)
   |       so sánh tồn với số lượng cần xuất
   |       nếu thiếu -> ghi vào danh sách thiếu, NHƯNG CHƯA dừng
   |    nếu danh sách thiếu khác rỗng:
   |       throw InsufficientStockException(toàn bộ danh sách)
   |
   | 6. LƯỢT 2 — trừ tồn (chỉ chạy khi đủ hàng mọi dòng):
   |    với mỗi dòng:
   |       quantity -= soLuong
   |       đơn giá xuất = giá vốn hiện tại
   |       INSERT stock_transactions (ISSUE, -soLuong, balance_after)
   |
   v  Quay lại StockIssueService
   | 7. status = COMPLETED, ghi approvedBy + approvedAt
   | 8. Đăng ký việc gửi thông báo SAU KHI COMMIT
   |
   v  COMMIT  <-- tất cả thay đổi có hiệu lực CÙNG LÚC
   |
   v  afterCommit: gửi SSE + email cho người lập phiếu
```

Nếu bất kỳ bước nào ném ngoại lệ, Spring **rollback toàn bộ**: không có chuyện tồn kho bị trừ
mà phiếu vẫn ở trạng thái chờ duyệt.

---

## 5. Bốn kỹ thuật cốt lõi

### 5.1. Khóa dòng bi quan — chống trừ tồn hai lần

Tình huống: tồn 100, hai quản lý cùng duyệt hai phiếu xuất 60.

**Nếu không khóa:**

| Thời điểm | Luồng A | Luồng B |
|---|---|---|
| t1 | đọc tồn = 100 | |
| t2 | | đọc tồn = 100 |
| t3 | 100 ≥ 60 → ghi 40 | |
| t4 | | 100 ≥ 60 → ghi 40 |

Kết quả: xuất 120 đơn vị nhưng tồn chỉ giảm 60. Dữ liệu sai vĩnh viễn.

**Với khóa dòng:**

```java
@Lock(LockModeType.PESSIMISTIC_WRITE)   // sinh ra SELECT ... FOR UPDATE
Optional<Inventory> findForUpdate(Long productId, Long warehouseId);
```

Luồng B phải **chờ** tới khi luồng A commit, rồi mới đọc. Lúc đó nó thấy 40, so với 60 thì
thiếu, và bị từ chối với thông điệp rõ ràng. Đúng một phiếu thành công.

Có test chứng minh: `ConcurrentIssueIntegrationTest.haiPhieuXuatVuotTon_chiMotThanhCong`, chạy
được cả trên H2 lẫn MySQL thật.

### 5.2. Khóa theo thứ tự `product_id` tăng dần — chống deadlock

Tình huống: phiếu A xuất {sản phẩm 1, sản phẩm 2}, phiếu B xuất {sản phẩm 2, sản phẩm 1}.

| Thời điểm | Luồng A | Luồng B |
|---|---|---|
| t1 | khóa SP1 | khóa SP2 |
| t2 | chờ SP2 (B đang giữ) | chờ SP1 (A đang giữ) |

Hai luồng chờ nhau vĩnh viễn — deadlock. MySQL sẽ hủy một giao dịch, người dùng thấy lỗi khó
hiểu.

Cách xử lý: **mọi nơi đều khóa theo cùng một thứ tự**.

```java
private List<StockMovement> sortByProductId(List<StockMovement> movements) {
    return movements.stream()
            .sorted(Comparator.comparing(StockMovement::productId))
            .toList();
}
```

Khi cả hai luồng đều khóa SP1 trước rồi mới tới SP2, luồng tới sau chỉ việc xếp hàng chờ. Không
còn vòng chờ nên không còn deadlock.

### 5.3. Hai lượt khi xuất kho — để báo lỗi một lần cho đủ

Cách làm ngây thơ là vừa duyệt vừa trừ: tới dòng nào thiếu thì ném lỗi ngay. Nhưng khi đó phiếu
có 10 dòng thiếu 3 dòng, người dùng chỉ được báo dòng đầu tiên, sửa xong gửi lại thì bị báo
dòng thứ hai... phải thử 3 lần.

`applyIssue` chia hai lượt: lượt một khóa toàn bộ dòng và **thu thập hết** các mặt hàng thiếu,
lượt hai mới trừ tồn và chỉ chạy khi mọi dòng đều đủ. Nhờ vậy thông điệp lỗi liệt kê đầy đủ:
mặt hàng nào, cần bao nhiêu, còn bao nhiêu — người dùng sửa một lần là xong.

### 5.4. Giá vốn bình quân gia quyền

```
giá vốn mới = (tồn cũ × giá vốn cũ + SL nhập × đơn giá nhập) / (tồn cũ + SL nhập)
```

Ví dụ: đang có 100 cái giá vốn 10.000đ, nhập thêm 50 cái giá 13.000đ.

```
(100 × 10.000 + 50 × 13.000) / (100 + 50) = 1.650.000 / 150 = 11.000đ
```

Khi xuất kho, đơn giá xuất lấy đúng giá vốn hiện tại. **Xuất kho không làm đổi giá vốn** — chỉ
nhập mới làm đổi.

Vì sao chọn bình quân gia quyền mà không phải FIFO? Vì FIFO đòi hỏi theo dõi từng lô hàng
riêng, kéo theo một bảng lô và logic trừ theo lô phức tạp hơn nhiều. Bình quân gia quyền được
chuẩn mực kế toán Việt Nam chấp nhận, đủ chính xác cho hàng tiêu dùng nhanh, và đơn giản hơn
hẳn. Ghi nhận trong [../GIA_DINH.md](../GIA_DINH.md).

---

## 6. Phiếu COMPLETED là bất biến

Phiếu đã duyệt **không sửa, không xóa**. Muốn điều chỉnh thì **hủy kèm lý do**, và hệ thống ghi
giao dịch đảo ngược:

```java
inventoryService.reverseTransactions(giaoDichCu, lyDo);
// -> sinh các dòng REVERSAL với quantity_change ngược dấu giao dịch gốc
```

Sau khi hủy, thẻ kho hiện **cả hai** dòng: giao dịch gốc và dòng đảo ngược. Không dòng nào bị
xóa.

Đây là nguyên tắc kế toán, không phải hạn chế kỹ thuật: sổ sách phải giữ nguyên dấu vết, sai
thì ghi thêm bút toán điều chỉnh chứ không tẩy xóa. Nhờ vậy câu hỏi "ngày 15 tồn kho là bao
nhiêu" luôn trả lời được, kể cả sau khi có phiếu bị hủy.

---

## 7. Sinh mã phiếu an toàn

Mã dạng `PN-20261101-001` phải duy nhất và liên tục theo ngày. Khi hai người cùng bấm Lưu trong
một phần nghìn giây, không được cấp trùng số.

```java
@Transactional(propagation = Propagation.REQUIRES_NEW)
public String nextCode(String prefix, LocalDate date) {
    // SELECT ... FOR UPDATE trên document_sequences
    // last_number += 1
}
```

Hai chi tiết quan trọng:

- **Khóa dòng** `document_sequences` nên hai luồng xếp hàng, không cùng đọc một số.
- **`REQUIRES_NEW`** tạo giao dịch *riêng*, commit ngay. Nếu dùng chung giao dịch với việc lập
  phiếu, dòng đếm sẽ bị khóa suốt thời gian lập phiếu, và mọi người khác phải chờ.

Ngoài ra bảng còn có ràng buộc `UNIQUE (prefix, sequence_date)` làm lưới an toàn cuối cùng.

---

## 8. Thông báo gửi sau khi commit

```java
TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
    @Override
    public void afterCommit() {
        notificationStreamService.push(...);
    }
});
```

Vì sao không gửi ngay? Vì nếu gửi trong lúc giao dịch chưa commit, và sau đó giao dịch bị
rollback, người dùng đã nhận thông báo "phiếu đã được duyệt" trong khi thực tế không có gì xảy
ra. `afterCommit` bảo đảm chỉ thông báo những việc **đã thật sự xảy ra**.

Email thì thêm một lớp nữa: `@Async` và bắt hết ngoại lệ. Máy chủ SMTP chết không được phép làm
hỏng một phiếu nhập kho đã duyệt xong.

---

## 9. Khái niệm mới, đối chiếu với PHP/Laravel

| Java / Spring | Tương đương Laravel | Ghi chú |
|---|---|---|
| `@Transactional` | `DB::transaction(function () { ... })` | Spring tự mở/commit/rollback quanh phương thức |
| `Propagation.MANDATORY` | — | **Bắt buộc** phải đã có giao dịch sẵn, nếu không thì ném lỗi. Dùng để không ai gọi `InventoryService` ngoài giao dịch |
| `Propagation.REQUIRES_NEW` | — | Luôn mở giao dịch mới, độc lập với giao dịch đang chạy |
| `@Lock(PESSIMISTIC_WRITE)` | `lockForUpdate()` | Cùng sinh ra `SELECT ... FOR UPDATE` |
| `@Version` | — | Khóa lạc quan, lớp bảo vệ thứ hai |
| `afterCommit` | `DB::afterCommit()` / event sau transaction | Chạy việc phụ sau khi dữ liệu chắc chắn đã lưu |
| `@Async` | Queue job | `@Async` chạy luồng khác cùng tiến trình, không cần worker riêng |
| SSE (`SseEmitter`) | Laravel Echo / WebSocket | SSE một chiều server → client, nhẹ hơn WebSocket và đủ cho thông báo |

### Cái bẫy "tự gọi chính mình"

```java
@Service
public class AuditService {
    public void log(...) {
        save(...);   // Gọi phương thức của CHÍNH MÌNH
    }

    @Transactional(propagation = Propagation.REQUIRES_NEW)
    private void save(...) { ... }   // <-- @Transactional KHÔNG có tác dụng!
}
```

Spring hiện thực `@Transactional` bằng cách bọc đối tượng trong một proxy. Khi gọi từ bên trong
chính đối tượng đó, lời gọi không đi qua proxy, nên chú thích bị bỏ qua hoàn toàn — im lặng,
không báo lỗi.

Đây là lỗi đã thật sự xảy ra trong dự án: nhật ký hoạt động tưởng chạy ở giao dịch riêng nhưng
hóa ra vẫn nằm chung giao dịch nghiệp vụ, nên khi nghiệp vụ rollback thì nhật ký cũng mất —
đúng lúc cần ghi lại nhất. Cách sửa: đưa `@Transactional` lên phương thức **public** được gọi
từ bên ngoài.

---

## 10. Câu hỏi hội đồng có thể hỏi

**1. Làm sao bảo đảm tồn kho không bao giờ âm khi nhiều người thao tác cùng lúc?**

Bằng khóa dòng bi quan. Khi duyệt phiếu xuất, `InventoryService` gọi `findForUpdate` để sinh
`SELECT ... FOR UPDATE` trên dòng tồn — dòng đó bị khóa tới khi giao dịch kết thúc. Người duyệt
thứ hai phải chờ, và khi được chạy thì đọc được số tồn **đã cập nhật**, nên nếu không đủ hàng
sẽ bị chặn. Điểm then chốt là **kiểm tra tồn diễn ra SAU khi khóa dòng**; nếu kiểm tra trước
khi khóa thì cả hai luồng đều thấy số cũ và đều trừ. Có test tự động
`ConcurrentIssueIntegrationTest` mô phỏng đúng tình huống này, chạy cả trên MySQL thật.

**2. Deadlock là gì và hệ thống tránh bằng cách nào?**

Deadlock xảy ra khi hai giao dịch giữ khóa của nhau và cùng chờ: A giữ sản phẩm 1 chờ sản phẩm
2, B giữ sản phẩm 2 chờ sản phẩm 1. Cách tránh là **luôn khóa theo cùng một thứ tự**. Trong dự
án, `InventoryService.sortByProductId` sắp mọi dòng hàng theo `product_id` tăng dần trước khi
khóa, nên không bao giờ hình thành vòng chờ: luồng tới sau chỉ việc xếp hàng.

**3. Vì sao phiếu đã duyệt không cho sửa?**

Vì phiếu đã duyệt đã sinh ra các dòng trong sổ giao dịch và đã làm đổi tồn kho. Cho sửa thì
phải đoán xem sửa đó ảnh hưởng ngược lại thế nào tới tồn, rất dễ sai và không truy vết được.
Thay vào đó hệ thống bắt **hủy kèm lý do**: ghi thêm các giao dịch `REVERSAL` ngược dấu để trả
tồn về như cũ, nhưng giữ nguyên phiếu gốc và giao dịch gốc. Đây đúng là cách làm của kế toán:
sai thì ghi bút toán điều chỉnh, không tẩy xóa sổ.

**4. Giá vốn được tính thế nào? Vì sao chọn phương pháp đó?**

Bình quân gia quyền di động: mỗi lần nhập, giá vốn mới = (tồn cũ × giá vốn cũ + lượng nhập ×
đơn giá nhập) / (tồn cũ + lượng nhập). Xuất kho dùng giá vốn hiện tại và không làm đổi giá vốn.
Chọn phương pháp này thay vì FIFO vì FIFO phải theo dõi từng lô hàng riêng, kéo theo bảng lô và
logic trừ theo lô phức tạp hơn nhiều, trong khi bình quân gia quyền được chuẩn mực kế toán Việt
Nam chấp nhận và đủ chính xác cho hàng tiêu dùng nhanh. Giả định này ghi trong `docs/GIA_DINH.md`.

**5. Nếu gửi email bị lỗi thì phiếu đã duyệt có bị hủy không?**

Không, và đây là chủ ý. Việc gửi email chạy bất đồng bộ bằng `@Async` và bắt hết ngoại lệ, nằm
ngoài giao dịch nghiệp vụ. Máy chủ SMTP chết hay chậm là chuyện của hạ tầng bên ngoài, không
được phép làm mất một phiếu nhập kho đã duyệt xong. Ngược lại, thông báo chỉ được gửi **sau khi
commit** (`afterCommit`), để không bao giờ báo "đã duyệt" cho một giao dịch rồi bị rollback.

**6. Mã phiếu có bao giờ bị trùng không?**

Không. Bộ đếm nằm ở bảng `document_sequences`, mỗi lần cấp mã đều khóa dòng bằng
`SELECT ... FOR UPDATE` nên hai người bấm cùng lúc sẽ được xếp hàng chứ không cùng đọc một số.
Việc cấp mã chạy trong giao dịch riêng (`REQUIRES_NEW`) và commit ngay, để không khóa dòng đếm
suốt thời gian lập phiếu. Lưới an toàn cuối cùng là ràng buộc `UNIQUE (prefix, sequence_date)`
ở cơ sở dữ liệu.

---

## 11. Liên kết

- Giai đoạn trước: [04-danh-muc.md](04-danh-muc.md)
- Giai đoạn tiếp theo: [06-bao-cao-dashboard.md](06-bao-cao-dashboard.md)
- Sơ đồ sequence xuất kho: [../diagrams/sequence-xuat-kho-kiem-tra-ton.puml](../diagrams/sequence-xuat-kho-kiem-tra-ton.puml)
- Truy vấn kiểm tra bất biến: [../TRUY_VAN_KIEM_TRA.sql](../TRUY_VAN_KIEM_TRA.sql)
