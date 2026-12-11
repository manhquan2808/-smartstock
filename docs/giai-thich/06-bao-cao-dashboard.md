# Giai đoạn 6 — Dữ liệu demo, dashboard và báo cáo

---

## 1. Mục tiêu của giai đoạn

- Sinh dữ liệu demo đủ thật để mọi biểu đồ và báo cáo đều có nội dung.
- Dashboard: số liệu tổng quan + biểu đồ.
- Báo cáo nhập – xuất – tồn, báo cáo hàng chậm luân chuyển.
- Xuất Excel và PDF có dấu tiếng Việt.
- Email cảnh báo tồn thấp hằng ngày.

Tiêu chí hoàn thành: số liệu báo cáo **khớp với thẻ kho** trên dữ liệu demo.

---

## 2. Các file chính và vai trò

| File | Vai trò |
|---|---|
| `seed/DemoDataProvider.java` | Dữ liệu thô: 150 sản phẩm hàng tiêu dùng có tên thật, nhà cung cấp, khách hàng |
| `seed/DemoDataSeeder.java` | Sinh dữ liệu: tạo danh mục rồi **lập và duyệt hơn 300 phiếu qua đúng luồng nghiệp vụ** |
| `report/DashboardService.java` | Số liệu tổng quan và dữ liệu cho hai biểu đồ |
| `report/ReportService.java` | Báo cáo nhập – xuất – tồn, hàng chậm luân chuyển |
| `report/ExcelExportService.java` | Xuất Excel bằng Apache POI |
| `report/PdfExportService.java` | Xuất PDF bằng OpenPDF |
| `report/PdfFontProvider.java` | Nhúng font Noto Sans để PDF hiện đúng dấu tiếng Việt |
| `report/VietnameseFormat.java` | Định dạng số, tiền, ngày kiểu Việt Nam; đổi số tiền thành chữ |
| `report/ScheduledReportJob.java` | Hai việc định kỳ: 07:00 gửi email tồn thấp, 03:00 dọn token hết hạn |
| `inventory/projection/` | Các `record` hứng kết quả truy vấn tổng hợp |

Frontend: `pages/DashboardPage.tsx`, `pages/ReportPage.tsx` (biểu đồ dùng Recharts).

---

## 3. Dữ liệu demo được sinh như thế nào

Điều quan trọng nhất của phần này: **dữ liệu demo không được chèn thẳng vào bảng
`inventories`**.

```java
// SAI — nhanh nhưng phá bất biến
inventoryRepository.save(new Inventory(product, warehouse, soLuongNgauNhien));

// ĐÚNG — đi qua đúng luồng nghiệp vụ
StockReceipt phieu = taoPhieuNhap(...);
stockReceiptService.approve(phieu.getId());   // -> InventoryService -> ghi sổ giao dịch
```

Cách thứ hai chậm hơn nhiều (hơn 300 phiếu, mỗi phiếu là một giao dịch cơ sở dữ liệu), nhưng
đổi lại:

- Bất biến `tồn = tổng giao dịch` vẫn đúng trên dữ liệu demo.
- Thẻ kho có lịch sử thật để xem, không phải bảng rỗng.
- Báo cáo nhập – xuất – tồn có số liệu thật để đối chiếu.
- Chính việc chạy seeder đã là một bài kiểm thử cho `InventoryService`.

### Dữ liệu demo gồm gì

| Thành phần | Số lượng | Ghi chú |
|---|---|---|
| Kho | 3 | Hà Nội, Đà Nẵng, TP. Hồ Chí Minh |
| Sản phẩm | 150 | Hàng tiêu dùng nhanh, tên và đơn vị tính thật |
| Mã vạch | 150 | Sinh theo chuẩn EAN-13, **có chữ số kiểm tra hợp lệ** nên máy quét đọc được |
| Phiếu nhập / xuất / kiểm kê | ~330 | Trải đều trong 90 ngày gần nhất. Số lượng dao động nhẹ mỗi lần sinh |
| Dòng giao dịch kho | ~1.790 | |
| Người dùng | 3 | `admin`, `quanly`, `nhanvien` với phạm vi kho khác nhau |

Dữ liệu được sinh có chủ ý để mọi màn hình đều có thứ để xem:

- Một số mặt hàng ở **dưới mức tồn tối thiểu** → dashboard có cảnh báo, trang gợi ý nhập hàng
  có nội dung.
- Một số mặt hàng **không xuất suốt 60 ngày** → báo cáo hàng chậm luân chuyển không rỗng.
- Phiếu ở **đủ năm trạng thái** → bộ lọc trạng thái có ý nghĩa.
- Lượng nhập/xuất **dao động theo ngày** → biểu đồ xu hướng không phải đường thẳng.

---

## 4. Luồng xử lý: xuất báo cáo ra Excel

```
Người dùng chọn khoảng thời gian, bấm "Xuất Excel"
   |
   v  GET /api/reports/inventory/excel?fromDate=...&toDate=...&warehouseId=...
   |
   v  ReportController -> ReportService
1. Xác định phạm vi kho được phép xem (WarehouseScope)
2. Truy vấn tổng hợp trên stock_transactions:
      tồn đầu kỳ  = SUM(quantity_change) với transaction_date < fromDate
      nhập trong kỳ = SUM(...) WHERE type IN (RECEIPT) trong kỳ
      xuất trong kỳ = SUM(...) WHERE type IN (ISSUE)   trong kỳ
      tồn cuối kỳ  = tồn đầu kỳ + nhập - xuất
3. Nếu vai trò là STAFF -> bỏ các cột giá trị tiền
   |
   v  ExcelExportService
4. Tạo workbook, ghi tiêu đề, bảng dữ liệu, dòng tổng
5. Đặt bề rộng cột bằng setColumnWidths(...)
   |
   v  Trả về byte[] kèm header
      Content-Type: application/vnd.openxmlformats-officedocument.spreadsheetml.sheet
      Content-Disposition: attachment; filename="bao-cao-ton-kho.xlsx"
   |
   v  Frontend: tạo Blob, tạo thẻ <a download>, bấm tự động
```

### Hai bài học rút ra khi làm phần này

**Không dùng `autoSizeColumn` của Apache POI.** Hàm này đo bề rộng chữ bằng thư viện đồ họa của
hệ điều hành. Trên máy có giao diện thì chạy được, nhưng trong container Docker không cài font
thì ném `UnsatisfiedLinkError: no freetype` và API trả 500. Cách thay thế là đặt bề rộng cột
thủ công theo số ký tự — kém linh hoạt hơn một chút nhưng chạy được ở mọi nơi.

**PDF phải nhúng font.** Font mặc định của PDF không có ký tự tiếng Việt, nên "Nước ngọt" sẽ
thành "Nc ngt" hoặc một dãy ô vuông. Cách xử lý: nhúng Noto Sans với mã hóa `IDENTITY_H`.

```java
BaseFont.createFont("fonts/NotoSans-Regular.ttf", BaseFont.IDENTITY_H, BaseFont.EMBEDDED);
```

`IDENTITY_H` cho phép dùng bảng mã Unicode đầy đủ; `EMBEDDED` nhúng font vào file PDF để máy
người nhận không cần cài font. File PDF nặng thêm vài trăm KB, đổi lại mở ở đâu cũng đúng dấu.

---

## 5. Gợi ý nhập hàng — điểm nhấn của đề tài

Đây là phần duy nhất hệ thống **tự đề xuất** thay vì chỉ ghi nhận.

```
SL nên nhập = xuất BQ/ngày × (số ngày chờ hàng + số ngày dự trữ) + tồn tối thiểu − tồn hiện tại
```

Ví dụ thật lấy từ dữ liệu demo (Kẹo Alpenliebe sữa 115g):

```
xuất BQ/ngày   = 28 gói trong 30 ngày = 0,933
ngày chờ hàng  = 7      (cấu hình được)
ngày dự trữ    = 14     (cấu hình được)
tồn tối thiểu  = 30
tồn hiện tại   = 33

SL nên nhập = 0,933 × (7 + 14) + 30 − 33 = 19,6 + 30 − 33 = 16,6  ->  làm tròn lên: 17 gói
```

Ba quy ước trong công thức:

| Quy ước | Lý do |
|---|---|
| Làm tròn **lên** | Thiếu hàng tốn nhiều hơn thừa hàng một chút |
| Kết quả âm → bỏ qua, không hiện | Hàng đang thừa thì không cần gợi ý |
| Sắp xếp theo **số ngày còn đủ** tăng dần | Mặt hàng nguy cấp nhất nằm trên cùng, không phải mặt hàng cần nhiều tiền nhất |

Công thức được hiển thị **ngay trên màn hình** cho người dùng xem. Đây là chủ ý: một con số đề
xuất mà người dùng không hiểu từ đâu ra thì họ sẽ không tin và không dùng.

Chi tiết ở [`report/ReplenishmentService.java`](../../backend/src/main/java/com/smartstock/report/ReplenishmentService.java).

---

## 6. Một vướng mắc kỹ thuật đáng kể: truy vấn tổng hợp

Thử viết thế này thì Hibernate báo lỗi:

```java
@Query("""
    SELECT new com.smartstock.inventory.projection.DailyFlowRow(
        t.transactionDate,
        COALESCE(SUM(CASE WHEN t.type = 'RECEIPT' THEN t.quantityChange ELSE 0 END), 0),
        ...)
    FROM StockTransaction t ...""")
List<DailyFlowRow> thongKeTheoNgay(...);
// -> Missing constructor for type DailyFlowRow
```

Nguyên nhân: Hibernate không suy ra được kiểu dữ liệu đi qua `COALESCE` và `CASE WHEN`, nên
không tìm được constructor khớp.

Cách xử lý trong dự án: repository trả về `List<Object[]>` thô, rồi một phương thức `default`
trong chính interface đó chuyển thành `record` bằng `ProjectionMapper`.

```java
@Query("SELECT t.transactionDate, COALESCE(SUM(...), 0), ... FROM StockTransaction t ...")
List<Object[]> thongKeTheoNgayRaw(...);

default List<DailyFlowRow> thongKeTheoNgay(...) {
    return thongKeTheoNgayRaw(...).stream().map(ProjectionMapper::toDailyFlowRow).toList();
}
```

Phần "thô" bị giấu sau một phương thức có kiểu rõ ràng, nên tầng service vẫn làm việc với
`record` như bình thường.

---

## 7. Hai việc chạy định kỳ

```java
@Scheduled(cron = "0 0 7 * * *")   // 07:00 mỗi ngày
public void guiEmailTonThap() { ... }

@Scheduled(cron = "0 0 3 * * *")   // 03:00 mỗi ngày
public void donTokenHetHan() { ... }
```

Email tồn thấp gửi cho quản lý của từng kho, chỉ liệt kê mặt hàng của kho đó, và **không gửi
email nếu không có mặt hàng nào dưới mức tối thiểu** — email rỗng gửi hằng ngày sẽ nhanh chóng
bị người nhận bỏ qua, làm mất luôn giá trị cảnh báo.

Việc dọn token xóa các refresh token và mã đặt lại mật khẩu đã hết hạn, để bảng không phình to
vô hạn.

---

## 8. Khái niệm mới, đối chiếu với PHP/Laravel

| Java / Spring | Tương đương Laravel | Ghi chú |
|---|---|---|
| `@Scheduled(cron = ...)` | Task Scheduling trong `Kernel.php` | Spring chạy sẵn trong ứng dụng, không cần cron hệ điều hành |
| Apache POI | PhpSpreadsheet | Cùng mục đích: đọc/ghi file Excel |
| OpenPDF | DomPDF / TCPDF | OpenPDF dựng PDF bằng mã, không render từ HTML |
| `record` làm projection | DTO / mảng kết quả | Hứng kết quả truy vấn tổng hợp với kiểu rõ ràng |
| Recharts | Chart.js | Thư viện vẽ biểu đồ |
| `ResponseEntity<byte[]>` | `response()->download()` | Trả file nhị phân kèm header tải về |

---

## 9. Câu hỏi hội đồng có thể hỏi

**1. Dữ liệu demo được tạo ra như thế nào? Có bị "chế" không?**

Không chèn thẳng vào bảng tồn kho. Seeder lập và duyệt hơn 300 phiếu đi qua đúng luồng nghiệp
vụ, tức là qua `InventoryService`. Nhờ vậy tồn kho trong dữ liệu demo là kết quả thật của các
giao dịch, bất biến `tồn = tổng giao dịch` vẫn đúng, thẻ kho có lịch sử thật, và báo cáo có số
liệu đối chiếu được. Nếu chèn thẳng thì nhanh hơn nhiều nhưng thẻ kho sẽ trống và báo cáo sẽ
không khớp — người chấm chỉ cần mở thẻ kho là thấy ngay.

**2. Số liệu trên báo cáo có khớp với thẻ kho không? Chứng minh thế nào?**

Có, vì cả hai cùng lấy từ **một nguồn duy nhất** là bảng `stock_transactions`. Thẻ kho liệt kê
từng dòng giao dịch, báo cáo cộng các dòng đó theo kỳ. Có ba cách kiểm chứng: file
`docs/TRUY_VAN_KIEM_TRA.sql` có truy vấn so tồn với tổng giao dịch (chạy trên dữ liệu demo trả
về 0 dòng lệch); bộ sưu tập Postman có assertion kiểm tra "tồn cuối kỳ = tồn đầu kỳ + nhập −
xuất" trên **mọi dòng** của báo cáo; và có test tự động
`InventoryServiceIntegrationTest.batBien_tonBangTongGiaoDich`.

**3. Vì sao file PDF hiện đúng tiếng Việt?**

Vì font Noto Sans được **nhúng** vào file PDF với mã hóa `IDENTITY_H`. Font mặc định của chuẩn
PDF chỉ có bảng mã Latin-1, không có các ký tự có dấu của tiếng Việt, nên sẽ hiện thành ô vuông
hoặc mất dấu. `IDENTITY_H` cho phép dùng Unicode đầy đủ, còn việc nhúng khiến máy người nhận
không cần cài font. File nặng thêm vài trăm KB nhưng mở ở đâu cũng đúng.

**4. Gợi ý nhập hàng dựa trên cơ sở nào? Có phải học máy không?**

Không phải học máy, và đó là lựa chọn có cân nhắc. Công thức là bài toán điểm đặt hàng lại
(reorder point) kinh điển trong quản trị kho: lượng cần nhập bằng tốc độ bán bình quân ngày
nhân với thời gian chờ hàng cộng số ngày dự trữ an toàn, cộng mức tồn tối thiểu, trừ tồn hiện
tại. Tốc độ bán lấy từ 30 ngày gần nhất. Lý do không dùng học máy: dữ liệu một kho nhỏ không đủ
để huấn luyện mô hình đáng tin, và quan trọng hơn là công thức này **giải thích được** — màn
hình hiện rõ từng số liệu đầu vào nên người dùng kiểm tra lại được và tin dùng. Một con số do
mô hình đưa ra mà không giải thích được thì người quản lý kho sẽ không dám đặt hàng theo.

**5. Nếu dữ liệu nhiều lên thì báo cáo có chậm không?**

Các truy vấn báo cáo đều tổng hợp bằng `SUM`/`GROUP BY` ngay trong cơ sở dữ liệu thay vì tải
toàn bộ dòng về rồi cộng bằng Java. Bảng `stock_transactions` có chỉ mục trên
`(product_id, warehouse_id, transaction_date)` là các cột dùng để lọc. Danh sách đều phân
trang, không có truy vấn nào không giới hạn. Với quy mô của đề tài (vài chục nghìn dòng) thì
báo cáo trả về dưới một giây. Nếu lên tới hàng triệu dòng, bước tiếp theo sẽ là bảng tổng hợp
theo tháng — nhưng đó là tối ưu chưa cần thiết ở thời điểm này.

---

## 10. Liên kết

- Giai đoạn trước: [05-loi-kho.md](05-loi-kho.md)
- Giai đoạn tiếp theo: [07-mo-rong.md](07-mo-rong.md)
- Truy vấn kiểm tra: [../TRUY_VAN_KIEM_TRA.sql](../TRUY_VAN_KIEM_TRA.sql)
