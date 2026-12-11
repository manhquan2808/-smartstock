# Bộ sưu tập Postman

| File | Nội dung |
|---|---|
| `SmartStock.postman_collection.json` | 86 request, chia thành 12 thư mục theo phân hệ |
| `SmartStock.postman_environment.json` | Biến môi trường cho máy cá nhân |

Dùng để kiểm thử API bằng tay, để chấm điểm phần kiểm thử trong báo cáo, và để chạy một bộ
kiểm tra tự động bằng dòng lệnh (Newman).

Bộ sưu tập này **đã được chạy thật** bằng Newman trên dữ liệu demo: 65 request, 127 assertion,
0 lỗi. Các request còn lại không chạy tự động được vì lý do nêu ở mục 4.

---

## 1. Nạp vào Postman

1. Mở Postman → **Import** → chọn **cả hai** file trong thư mục này.
2. Góc trên phải, chọn môi trường **SmartStock - may ca nhan**.
3. Chạy request **Xác thực → Đăng nhập (admin)**.

Script "sau phản hồi" của request đăng nhập tự lưu `accessToken` vào môi trường, nên **không
phải copy token bằng tay**. Toàn bộ bộ sưu tập đặt xác thực ở mức collection là
`Bearer {{accessToken}}`.

Trước đó cần có backend đang chạy kèm dữ liệu demo:

```powershell
docker compose --profile dev up -d
cd backend
.\mvnw spring-boot:run -D"spring-boot.run.profiles=demo"
```

---

## 2. Cấu trúc thư mục

| Thư mục | Nội dung chính |
|---|---|
| Xác thực | Đăng nhập 3 vai trò, sai mật khẩu, làm mới token, quên/đổi mật khẩu, đăng xuất |
| Kho và chi nhánh | Danh sách kho, kho tôi được gán, tạo kho |
| Danh mục | Loại hàng, đơn vị tính, nhà cung cấp, khách hàng |
| Sản phẩm | Danh sách, tra nhanh, tìm theo mã vạch, tạo/sửa/đổi trạng thái/xóa |
| Tồn kho | Tra cứu tồn, hàng sắp hết, thẻ kho |
| Phiếu nhập kho | Trọn vòng đời: nháp → gửi duyệt → duyệt → thử sửa → hủy |
| Phiếu xuất kho | Kiểm tra tồn, lập, duyệt, và **thử xuất vượt tồn** |
| Kiểm kê kho | Tạo đợt → nhập số đếm → gửi duyệt → duyệt |
| Báo cáo và xuất file | Dashboard, báo cáo nhập-xuất-tồn, Excel, PDF, gợi ý nhập hàng, in phiếu |
| Thông báo | Danh sách, số chưa đọc, đánh dấu đã đọc, kênh SSE |
| Người dùng và hệ thống | Người dùng, khóa/mở khóa, đặt lại mật khẩu, hồ sơ, cấu hình, nhật ký, tải ảnh |
| **Kiểm thử phân quyền** | 9 request chứng minh backend tự chặn, chạy được cả thư mục |

Các request đánh số thứ tự (`1.`, `2.`, `3.`...) phải chạy theo đúng thứ tự vì request trước
lưu id cho request sau.

---

## 3. Những điều bộ sưu tập này tự kiểm tra

84 assertion nằm rải trong các request. Các điểm đáng chú ý:

| Request | Kiểm tra điều gì |
|---|---|
| Đăng nhập (admin) | Refresh token **không** lọt vào JSON phản hồi (nó ở cookie HttpOnly) |
| Đăng nhập sai mật khẩu | Thông điệp không tiết lộ tài khoản có tồn tại hay không |
| Tạo sản phẩm thiếu trường | Backend trả `fieldErrors` chỉ rõ từng trường sai |
| Tạo sản phẩm | Sản phẩm mới có tồn = 0 ở mọi kho (nếu khác 0 thì có nơi sửa tồn ngoài `InventoryService`) |
| Thẻ kho | **Tồn cuối = tồn đầu + tổng phát sinh** — kiểm tra bất biến lõi trên dữ liệu trả về |
| Báo cáo nhập - xuất - tồn | **Mọi dòng**: tồn cuối kỳ = tồn đầu kỳ + nhập − xuất; và dòng tổng khớp tổng các dòng |
| Tạo phiếu nhập | Mã phiếu đúng định dạng `PN-yyyyMMdd-xxx` |
| Duyệt phiếu nhập | Chuyển sang COMPLETED, có ghi người duyệt và thời điểm |
| Sửa phiếu đã duyệt | Bị từ chối — phiếu COMPLETED là bất biến |
| Lưu nháp vượt tồn | **Lưu được** (nháp không đụng tồn kho) |
| Gửi duyệt phiếu vượt tồn | Bị chặn 400, `code = INSUFFICIENT_STOCK`, `details.shortages` nêu rõ SKU / cần / còn |
| Xuất Excel | File bắt đầu bằng `PK` (xlsx thực chất là file zip) |
| Xuất PDF | File bắt đầu bằng `%PDF-` |
| Tạo người dùng | Phản hồi không chứa mật khẩu lẫn `passwordHash`; `mustChangePassword = true` |
| Danh sách người dùng | Phản hồi không bao giờ chứa `passwordHash` |
| Thư mục Kiểm thử phân quyền | STAFF không nhận giá vốn; bị 403 khi duyệt phiếu, xem người dùng, xem nhật ký, xem kho không được gán; 401 khi không có token hoặc token bị sửa |

Ngoài ra có hai assertion áp dụng cho **mọi** request, đặt ở mức collection: không bao giờ trả
5xx, và lỗi nghiệp vụ luôn có trường `message`.

### Những request CỐ TÌNH thất bại

Đây là một phần của bộ kiểm thử, không phải lỗi:

| Request | Mã trả về mong đợi |
|---|---|
| Đăng nhập sai mật khẩu | 401 |
| Tạo sản phẩm thiếu trường | 400 kèm `fieldErrors` |
| Sửa phiếu đã duyệt | 400 |
| Gửi duyệt phiếu vượt tồn | 400 kèm `details.shortages` |
| Kiểm kê — gửi duyệt khi chưa đếm đủ | 400 |
| Tải ảnh lên (khi chưa chọn file) | 400 |
| Toàn bộ thư mục Kiểm thử phân quyền | 401 / 403 |

Một số request phụ thuộc trạng thái phiếu (từ chối phiếu, xóa phiếu nháp, duyệt đợt kiểm kê).
Khi chạy tuần tự cả thư mục, phiếu đã sang trạng thái khác nên chúng trả 400 — assertion của
các request này viết theo dạng "nếu 200 thì kiểm tra kết quả, nếu 400 thì kiểm tra bị chặn đúng
cách", nên vẫn xanh. Phần mô tả của từng request ghi rõ cách chạy để thấy nhánh thành công.

---

## 4. Chạy bằng dòng lệnh (Newman)

Hữu ích khi muốn có kết quả dạng báo cáo để chụp vào phần kiểm thử của báo cáo.

```powershell
npm install -g newman

cd docs\postman

# 1. Chạy thư mục kiểm thử phân quyền (an toàn, không sửa dữ liệu).
#    Thư mục này tự đăng nhập nên chạy độc lập được.
#    --export-environment lưu lại token để các lần chạy sau dùng tiếp.
newman run SmartStock.postman_collection.json `
  -e SmartStock.postman_environment.json `
  --folder "Kiểm thử phân quyền" `
  --export-environment env-dalogin.json

# 2. Chạy các thư mục nghiệp vụ bằng môi trường đã có token
newman run SmartStock.postman_collection.json `
  -e env-dalogin.json `
  --folder "Danh mục" --folder "Sản phẩm" `
  --folder "Phiếu nhập kho" --folder "Phiếu xuất kho" --folder "Kiểm kê kho" `
  --folder "Tồn kho" --folder "Báo cáo và xuất file" `
  --folder "Người dùng và hệ thống" --folder "Kho và chi nhánh" `
  --timeout-request 20000
```

Kết quả thực tế của lệnh thứ hai trên dữ liệu demo: **65 request, 127 assertion, 0 lỗi.**

### Hai thứ không chạy được bằng Newman

| Request | Lý do |
|---|---|
| `Thông báo → Kênh thông báo trực tiếp (SSE)` | Kết nối SSE mở vô hạn nên Newman treo. Nếu buộc phải chạy cả thư mục, thêm `--timeout-request 10000` |
| `Người dùng → Tải ảnh lên` | Cần chọn file thủ công trong tab Body → form-data |

### Request làm thay đổi dữ liệu thật

- `Xác thực → Đổi mật khẩu` đổi mật khẩu thật của `admin`, sau đó các request đăng nhập trong
  bộ sưu tập sẽ sai mật khẩu. **Nên tắt (disable) request này** trước khi chạy cả bộ.
- Nhóm phiếu nhập / phiếu xuất / kiểm kê tạo phiếu thật và làm tồn kho thay đổi.
- `Người dùng → Tạo người dùng` tạo tài khoản thật (tên đăng nhập có hậu tố thời gian).

Bộ sưu tập được viết để **chạy lại nhiều lần không bị lỗi "mã đã tồn tại"**: các request tạo mới
sinh mã có hậu tố theo thời gian (`runSuffix`), và request tạo đợt kiểm kê tự hủy đợt còn mở của
lần chạy trước. Dù vậy, muốn có dữ liệu sạch hoàn toàn thì nạp lại demo:

```powershell
docker compose --profile dev down -v
docker compose --profile dev up -d
cd backend
.\mvnw spring-boot:run -D"spring-boot.run.profiles=demo"
```

---

## 5. Biến môi trường

| Biến | Ý nghĩa | Ai đặt |
|---|---|---|
| `baseUrl` | Địa chỉ backend | Người dùng (sửa khi triển khai thật) |
| `accessToken` | JWT 15 phút | Script của request đăng nhập |
| `currentRole` | Vai trò đang đăng nhập, dùng cho assertion có điều kiện | Script |
| `warehouseId` | Kho đang làm việc | Script hoặc người dùng |
| `otherWarehouseId` | **Kho mà `nhanvien` KHÔNG được gán** (mặc định 3 = TP.HCM) | Người dùng |
| `existingCategoryId`, `unitId` | Loại hàng / ĐVT có sẵn, dùng khi tạo sản phẩm | Script của hai request "lấy tất cả" |
| `productId`, `categoryId`, `supplierId`, `customerId` | Id dữ liệu mẫu | Script lấy từ danh sách |
| `receiptId`, `issueId`, `overIssueId`, `stocktakeId`, `stocktakeItemId`, `newProductId`, `userId` | Id bản ghi vừa tạo | Script |
| `runSuffix` | Hậu tố thời gian để mã mới không trùng | Script trước request |
| `today`, `fromDate`, `toDate` | Ngày dạng yyyy-MM-dd | Script trước request |

Nếu chạy trên bản triển khai thật, chỉ cần sửa `baseUrl` thành địa chỉ Render, ví dụ
`https://smartstock-api.onrender.com`. Request đầu tiên có thể mất 30–60 giây vì gói free của
Render phải thức dậy.

---

## 6. Vài giá trị enum dễ nhầm

Tên biến và hằng số trong hệ thống dùng **tiếng Anh** (quy ước ở `CLAUDE.md`), còn nhãn hiển thị
mới là tiếng Việt. Khi gọi API phải truyền tên tiếng Anh:

| Trường | Giá trị hợp lệ |
|---|---|
| `receiptType` | `PURCHASE` (nhập mua), `CUSTOMER_RETURN` (khách trả lại), `OTHER` (nhập khác) |
| `issueType` | `SALE` (xuất bán), `SUPPLIER_RETURN` (trả NCC), `INTERNAL` (dùng nội bộ), `DISPOSAL` (xuất hủy) |
| `status` của phiếu | `DRAFT`, `PENDING`, `COMPLETED`, `REJECTED`, `CANCELLED` |
| `status` của sản phẩm | `ACTIVE` (đang kinh doanh), `DISCONTINUED` (ngừng kinh doanh) |
| `stockState` (lọc tồn kho) | `ALL`, `IN_STOCK`, `LOW`, `OUT` |
| `type` của giao dịch kho | `RECEIPT`, `ISSUE`, `ADJUSTMENT`, `REVERSAL` |
| `role` | `ADMIN`, `MANAGER`, `STAFF` |

---

## 7. So với Swagger UI

Swagger UI (<http://localhost:8080/swagger-ui.html>) sinh tự động từ mã nguồn nên luôn đầy đủ và
luôn đúng chữ ký API. Bộ sưu tập Postman này bù vào phần Swagger không làm được:

- Chuỗi nhiều bước có trạng thái (lập phiếu → duyệt → hủy) với id truyền tự động.
- Assertion kiểm tra quy tắc nghiệp vụ, không chỉ gọi thử một endpoint.
- Chạy được bằng dòng lệnh để lấy kết quả dạng báo cáo.

Dùng Swagger để tra cứu API, dùng Postman để kiểm thử luồng.
