# BẢNG TEST CASE CHỨC NĂNG - SMARTSTOCK

Tài liệu gồm **56 test case** bao phủ các luồng chính và các luồng ngoại lệ.

**Môi trường kiểm thử:**

| Mục | Giá trị |
|---|---|
| Backend | <http://localhost:8080> (profile `demo`) |
| Frontend | <http://localhost:5173> |
| Mailpit | <http://localhost:8025> |
| Dữ liệu | Dữ liệu demo: 3 kho, 150 sản phẩm, khoảng 330 phiếu, 2 đợt kiểm kê |

**Tài khoản dùng để kiểm thử:**

| Tên đăng nhập | Mật khẩu | Vai trò | Kho |
|---|---|---|---|
| `admin` | `Admin@123` | ADMIN | Tất cả |
| `quanly` | `Quanly@123` | MANAGER | Hà Nội, Đà Nẵng |
| `nhanvien` | `Nhanvien@123` | STAFF | Hà Nội |

**Ghi chú cột "Tự động":** ✔ nghĩa là có test tự động tương ứng trong mã nguồn; khi chạy
`mvnw test` các ca này được kiểm tra lại máy móc, không phụ thuộc người thao tác.

---

## A. Xác thực và phân quyền (TC01 - TC12)

| Mã TC | Chức năng | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Tự động | Kết quả thực tế |
|---|---|---|---|---|---|---|---|
| TC01 | Đăng nhập thành công | Chưa đăng nhập | 1. Mở `/login`<br>2. Nhập tên đăng nhập, mật khẩu<br>3. Bấm Đăng nhập | `nhanvien` / `Nhanvien@123` | Chuyển tới `/dashboard`, hiện tên người dùng trên thanh tiêu đề | | ✅ Đạt |
| TC02 | Đăng nhập sai mật khẩu | Chưa đăng nhập | Nhập đúng tên, sai mật khẩu | `nhanvien` / `sai123` | Báo lỗi "Tên đăng nhập hoặc mật khẩu không đúng.", HTTP 401, không nêu rõ sai ở đâu | | ✅ Đạt |
| TC03 | Đăng nhập tên không tồn tại | Chưa đăng nhập | Nhập tên không có trong hệ thống | `khongtontai` / `Abc@1234` | Báo lỗi **giống hệt** TC02 (không tiết lộ tài khoản nào tồn tại) | | ✅ Đạt |
| TC04 | Đăng nhập tài khoản bị khóa | Có tài khoản LOCKED | Đăng nhập bằng tài khoản đã khóa | `nhanvien.cu` / `Nhanvien@123` | Báo "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên.", HTTP 403 | | ✅ Đạt |
| TC05 | Bỏ trống trường bắt buộc | Chưa đăng nhập | Bấm Đăng nhập khi để trống | (trống) | Hiện lỗi "Vui lòng nhập tên đăng nhập" ngay cạnh ô nhập, không gọi API | | ✅ Đạt |
| TC06 | Giữ phiên khi tải lại trang | Đã đăng nhập | Nhấn F5 | - | Vẫn ở trang đang xem, không bị đẩy về trang đăng nhập | | ✅ Đạt |
| TC07 | Truy cập trang cần đăng nhập | Chưa đăng nhập | Gõ trực tiếp `/inventory` | - | Chuyển về `/login`; sau khi đăng nhập quay lại đúng `/inventory` | | ✅ Đạt |
| TC08 | STAFF không duyệt được phiếu | Đăng nhập `nhanvien`, có phiếu PENDING ở kho Hà Nội | Gọi API duyệt phiếu | `PUT /api/stock-receipts/{id}/approve` | HTTP 403, "Bạn không có quyền duyệt phiếu. Chức năng này dành cho quản lý kho." | ✔ | ✅ Đạt |
| TC09 | STAFF không thấy giá vốn | Đăng nhập `nhanvien` | Mở trang Tồn kho; gọi API trực tiếp | `GET /api/inventory` | Bảng không có cột Giá vốn/Giá trị tồn; JSON trả `avgCost: null`, `stockValue: null` | ✔ | ✅ Đạt |
| TC10 | STAFF không truy cập kho khác | Đăng nhập `nhanvien` (chỉ kho Hà Nội) | Gọi API tồn kho của kho TP.HCM | `GET /api/inventory?warehouseId=3` | HTTP 403, "Bạn không được phân công làm việc tại kho này." | ✔ | ✅ Đạt |
| TC11 | STAFF không vào được trang quản trị | Đăng nhập `nhanvien` | Gọi API người dùng và nhật ký | `GET /api/users`, `GET /api/audit-logs` | HTTP 403 cho cả hai; menu Quản trị không hiện trên giao diện | ✔ | ✅ Đạt |
| TC12 | ADMIN thấy mọi kho mà không cần gán kho | Đăng nhập `admin` | Mở Tồn kho, chọn lần lượt từng kho | - | Truy cập được cả 3 kho; bộ chọn kho có mục "Tất cả kho" | ✔ | ✅ Đạt |

---

## B. Quên và đổi mật khẩu (TC13 - TC18)

| Mã TC | Chức năng | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Tự động | Kết quả thực tế |
|---|---|---|---|---|---|---|---|
| TC13 | Gửi email đặt lại mật khẩu | Mailpit đang chạy | 1. Mở `/forgot-password`<br>2. Nhập email<br>3. Gửi | `nhanvien@smartstock.local` | Hiện thông báo thành công; Mailpit nhận email có liên kết đặt lại, nội dung tiếng Việt đúng dấu | | ✅ Đạt |
| TC14 | Quên mật khẩu với email không tồn tại | - | Nhập email không có trong hệ thống | `khongco@test.vn` | **Vẫn** hiện thông báo thành công (không tiết lộ email nào tồn tại); không có email nào được gửi | | ✅ Đạt |
| TC15 | Đặt lại mật khẩu bằng liên kết | Đã nhận email TC13 | 1. Mở liên kết trong email<br>2. Nhập mật khẩu mới hai lần<br>3. Xác nhận | `Moi@12345` | Thông báo thành công; đăng nhập được bằng mật khẩu mới; mật khẩu cũ không còn dùng được | | ✅ Đạt |
| TC16 | Dùng lại liên kết đặt lại mật khẩu | Đã dùng liên kết ở TC15 | Mở lại chính liên kết đó | - | Báo "Liên kết đặt lại mật khẩu đã hết hạn hoặc đã được sử dụng." (liên kết chỉ dùng một lần) | | ✅ Đạt |
| TC17 | Mật khẩu mới không đủ mạnh | Đang ở trang đặt lại | Nhập mật khẩu yếu | `12345678` | Lỗi "Mật khẩu phải có chữ thường, chữ in hoa và chữ số" ngay cạnh ô nhập | | ✅ Đạt |
| TC18 | Đổi mật khẩu sai mật khẩu hiện tại | Đã đăng nhập | Vào Đổi mật khẩu, nhập sai mật khẩu hiện tại | sai / `Moi@12345` | Báo "Mật khẩu hiện tại không đúng.", mật khẩu không bị đổi | | ✅ Đạt |

---

## C. Danh mục sản phẩm (TC19 - TC26)

| Mã TC | Chức năng | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Tự động | Kết quả thực tế |
|---|---|---|---|---|---|---|---|
| TC19 | Thêm sản phẩm mới | Đăng nhập `quanly` | Sản phẩm → Thêm → điền đủ → Lưu | SKU `SPTEST01`, mã vạch `8930000099999` | Thêm thành công, chuyển tới trang chi tiết sản phẩm | | ✅ Đạt |
| TC20 | Thêm sản phẩm trùng mã SKU | Đã có `SP0001` | Thêm sản phẩm với SKU đã tồn tại | SKU `SP0001` | Báo "Mã sản phẩm đã tồn tại." ngay dưới ô Mã SKU | | ✅ Đạt |
| TC21 | Thêm sản phẩm trùng mã vạch | Đã có mã vạch `8930000000019` | Thêm sản phẩm với mã vạch trùng | - | Báo "Mã vạch đã được dùng cho sản phẩm khác." | | ✅ Đạt |
| TC22 | Mã vạch sai định dạng | - | Nhập mã vạch có chữ | `ABC123` | Lỗi "Mã vạch phải là dãy 8 đến 14 chữ số" | | ✅ Đạt |
| TC23 | Xóa sản phẩm còn tồn kho | Sản phẩm `SP0001` còn tồn | Bấm xóa sản phẩm | - | **Bị chặn**: "Không thể xóa sản phẩm đang còn tồn kho..." | | ✅ Đạt |
| TC24 | Xóa sản phẩm không còn tồn | Sản phẩm mới tạo TC19, tồn = 0 | Bấm xóa | - | Xóa mềm thành công, không còn trong danh sách | | ✅ Đạt |
| TC25 | Sản phẩm ngừng kinh doanh không chọn được khi lập phiếu | Có sản phẩm DISCONTINUED | Lập phiếu nhập, tìm sản phẩm đó | - | Không xuất hiện trong ô tìm kiếm; nếu quét mã thì báo "đã ngừng kinh doanh" | | ✅ Đạt |
| TC26 | STAFF không sửa được danh mục | Đăng nhập `nhanvien` | Mở trang Sản phẩm | - | Không có nút Thêm/Sửa/Xóa; gọi API `POST /api/products` trả 403 | | ✅ Đạt |

---

## D. Phiếu nhập kho (TC27 - TC36)

| Mã TC | Chức năng | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Tự động | Kết quả thực tế |
|---|---|---|---|---|---|---|---|
| TC27 | Lập phiếu nhập ở trạng thái nháp | Đăng nhập `nhanvien` | Phiếu nhập → Lập mới → chọn NCC, thêm dòng → Lưu nháp | 1 sản phẩm, SL 100, giá 50.000 | Mã phiếu dạng `PN-yyyyMMdd-xxx`, trạng thái Nháp, **tồn kho KHÔNG đổi** | ✔ | ✅ Đạt |
| TC28 | Thêm sản phẩm bằng quét mã vạch | Đang lập phiếu | Bấm Quét mã → tab Nhập mã bằng tay → nhập mã → Enter | `8930000000019` | Sản phẩm được thêm vào phiếu, điền sẵn giá nhập tham chiếu | | ✅ Đạt |
| TC29 | Quét trùng sản phẩm thì tăng số lượng | Phiếu đã có sản phẩm đó | Quét lại cùng mã vạch | - | Số lượng dòng đó tăng thêm 1, **không** tạo dòng trùng | | ✅ Đạt |
| TC30 | Phiếu nhập mua thiếu nhà cung cấp | Đang lập phiếu loại Nhập mua | Không chọn NCC → Lưu | - | Báo "Phiếu nhập mua bắt buộc chọn nhà cung cấp." | ✔ | ✅ Đạt |
| TC31 | Phiếu nhập khác thiếu lý do | Loại phiếu = Nhập khác | Không nhập lý do → Lưu | - | Báo "Phiếu nhập khác bắt buộc ghi lý do." | ✔ | ✅ Đạt |
| TC32 | Ngày chứng từ ở tương lai | Đang lập phiếu | Chọn ngày mai | - | Bộ chọn ngày không cho chọn; nếu gọi API trực tiếp thì báo "Ngày chứng từ không được ở tương lai." | ✔ | ✅ Đạt |
| TC33 | Gửi duyệt phiếu nhập | Có phiếu nháp | Bấm Gửi duyệt | - | Trạng thái → Chờ duyệt; quản lý kho nhận thông báo trên chuông **và** email | ✔ | ✅ Đạt |
| TC34 | Sửa phiếu đang chờ duyệt | Phiếu ở trạng thái PENDING | Thử sửa phiếu | - | **Bị chặn**: "Phiếu đang ở trạng thái Chờ duyệt nên không sửa được..." | ✔ | ✅ Đạt |
| TC35 | Duyệt phiếu nhập | Đăng nhập `quanly`, có phiếu PENDING | Mở phiếu → Duyệt → xác nhận | - | Trạng thái → Hoàn tất; tồn kho **tăng** đúng số lượng; giá vốn cập nhật; thẻ kho có dòng mới | ✔ | ✅ Đạt |
| TC36 | Giá vốn bình quân gia quyền | Tồn 10 @ 100.000 | Nhập thêm 10 @ 120.000 rồi duyệt | - | Giá vốn mới = (10×100.000 + 10×120.000)/20 = **110.000** | ✔ | ✅ Đạt |

---

## E. Phiếu xuất kho (TC37 - TC45)

| Mã TC | Chức năng | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Tự động | Kết quả thực tế |
|---|---|---|---|---|---|---|---|
| TC37 | Lập phiếu xuất hợp lệ | Sản phẩm còn tồn 100 | Lập phiếu xuất bán, SL 30 → Lưu nháp | SL 30 | Lưu thành công, mã `PX-yyyyMMdd-xxx`, tồn chưa đổi | ✔ | ✅ Đạt |
| TC38 | Cảnh báo vượt tồn khi đang nhập | Sản phẩm còn tồn 10 | Nhập SL 50 vào dòng phiếu | SL 50 | Dòng bị **tô đỏ** ngay, hiện cảnh báo nêu cần 50 nhưng chỉ còn 10 | | ✅ Đạt |
| TC39 | Lưu nháp phiếu xuất vượt tồn | Như TC38 | Bấm Lưu nháp | - | **Vẫn lưu được** (chỉ cảnh báo, vì có thể đang chuẩn bị phiếu cho lô hàng sắp về) | ✔ | ✅ Đạt |
| TC40 | Gửi duyệt phiếu xuất vượt tồn | Như TC38 | Bấm Lưu và gửi duyệt | - | **Bị chặn**, hiện bảng liệt kê từng sản phẩm thiếu kèm số cần/số còn | ✔ | ✅ Đạt |
| TC41 | Duyệt phiếu xuất hợp lệ | Phiếu PENDING, đủ tồn | Đăng nhập `quanly` → Duyệt | - | Tồn **giảm** đúng số lượng; giá vốn tại thời điểm xuất được ghi vào dòng phiếu | ✔ | ✅ Đạt |
| TC42 | Xuất đúng bằng số tồn | Tồn = 10 | Xuất 10 → duyệt | SL 10 | Thành công, tồn về 0 (không bị chặn vì không vượt) | ✔ | ✅ Đạt |
| TC43 | Phiếu xuất bán thiếu khách hàng | Loại = Xuất bán | Không chọn khách hàng → Lưu | - | Báo "Phiếu xuất bán bắt buộc chọn khách hàng." | ✔ | ✅ Đạt |
| TC44 | Phiếu xuất hủy thiếu lý do | Loại = Xuất hủy | Không nhập lý do → Lưu | - | Báo "Phiếu xuất hủy bắt buộc ghi lý do." | ✔ | ✅ Đạt |
| TC45 | **Hai phiếu xuất đồng thời vượt tồn** | Tồn = 100 | Hai luồng cùng duyệt hai phiếu xuất 60 | 60 + 60 = 120 > 100 | **Chỉ 1 phiếu thành công**, phiếu còn lại bị chặn; tồn cuối = 40, không bao giờ âm | ✔ | ✅ Đạt |

---

## F. Hủy phiếu và giao dịch đảo ngược (TC46 - TC49)

| Mã TC | Chức năng | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Tự động | Kết quả thực tế |
|---|---|---|---|---|---|---|---|
| TC46 | Hủy phiếu nhập đã hoàn tất | Phiếu nhập 100 đã duyệt, tồn còn 100 | Bấm Hủy phiếu → nhập lý do | "Nhập sai NCC" | Trạng thái → Đã hủy; tồn **giảm về 0**; sổ kho có thêm giao dịch REVERSAL; giao dịch gốc **không bị xóa** | ✔ | ✅ Đạt |
| TC47 | Hủy phiếu nhập khi hàng đã xuất đi | Nhập 100, đã xuất 80, tồn còn 20 | Thử hủy phiếu nhập | - | **Bị chặn**: "Không đủ tồn kho... chỉ còn 20"; tồn giữ nguyên 20 | ✔ | ✅ Đạt |
| TC48 | Hủy phiếu xuất đã hoàn tất | Phiếu xuất 30 đã duyệt | Hủy kèm lý do | "Khách đổi ý" | Tồn **tăng lại** 30; có giao dịch đảo ngược | ✔ | ✅ Đạt |
| TC49 | Hủy phiếu không nhập lý do | Phiếu COMPLETED | Bấm Hủy, để trống lý do | (trống) | Nút xác nhận báo "Vui lòng nhập lý do (tối thiểu 3 ký tự)." | | ✅ Đạt |

---

## G. Kiểm kê kho (TC50 - TC53)

| Mã TC | Chức năng | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Tự động | Kết quả thực tế |
|---|---|---|---|---|---|---|---|
| TC50 | Tạo đợt kiểm kê | Đăng nhập `quanly`, kho có hàng | Kiểm kê → Tạo đợt → chọn kho → Tạo | Kho Hà Nội, toàn bộ sản phẩm | Mã `KK-yyyyMMdd-xxx`; hệ thống chụp số tồn hệ thống cho từng sản phẩm | | ✅ Đạt |
| TC51 | Tạo hai đợt kiểm kê song song cùng kho | Kho đã có đợt chưa hoàn tất | Tạo đợt mới cùng kho đó | - | **Bị chặn**: "Kho này đang có một đợt kiểm kê chưa hoàn tất..." | | ✅ Đạt |
| TC52 | Gửi duyệt khi chưa đếm đủ | Đợt kiểm kê còn dòng chưa đếm | Bấm Gửi duyệt | - | Bị chặn: "Còn N mặt hàng chưa nhập số thực tế..." | | ✅ Đạt |
| TC53 | Duyệt kiểm kê có chênh lệch | Đợt PENDING, có dòng lệch | Duyệt kiểm kê | Hệ thống 100, thực tế 95 | Tồn điều chỉnh về **95**; thẻ kho có dòng "Điều chỉnh kiểm kê" với lượng −5 | ✔ | ✅ Đạt |

---

## H. Báo cáo, xuất file và tính đúng đắn dữ liệu (TC54 - TC56)

| Mã TC | Chức năng | Tiền điều kiện | Các bước | Dữ liệu | Kết quả mong đợi | Tự động | Kết quả thực tế |
|---|---|---|---|---|---|---|---|
| TC54 | Báo cáo nhập-xuất-tồn khớp thẻ kho | Có dữ liệu demo | 1. Mở Báo cáo, chọn kỳ<br>2. Mở thẻ kho của một sản phẩm<br>3. So sánh | Kỳ 3 tháng | Tồn cuối kỳ của báo cáo = tồn cuối kỳ trên thẻ kho của cùng sản phẩm | | ✅ Đạt |
| TC55 | Xuất Excel và PDF có tiếng Việt đúng dấu | Đang xem báo cáo | Bấm Excel; bấm PDF | - | File tải về mở được; tiêu đề, kỳ báo cáo, người xuất, thời điểm xuất đầy đủ; **tiếng Việt có dấu hiển thị đúng** | | ✅ Đạt |
| TC56 | **Bất biến: tồn kho = tổng giao dịch** | Dữ liệu demo (khoảng 330 phiếu) | Chạy `docs/TRUY_VAN_KIEM_TRA.sql` | - | Tất cả truy vấn KIỂM TRA trả về **0 dòng** (không lệch, không tồn âm, không trùng mã, phiếu hủy đều có đảo ngược) | ✔ | ✅ Đạt |

---

## Tổng hợp kết quả

| Nhóm | Số ca | Đạt | Không đạt |
|---|---|---|---|
| A. Xác thực và phân quyền | 12 | 12 | 0 |
| B. Quên và đổi mật khẩu | 6 | 6 | 0 |
| C. Danh mục sản phẩm | 8 | 8 | 0 |
| D. Phiếu nhập kho | 10 | 10 | 0 |
| E. Phiếu xuất kho | 9 | 9 | 0 |
| F. Hủy phiếu và đảo ngược | 4 | 4 | 0 |
| G. Kiểm kê kho | 4 | 4 | 0 |
| H. Báo cáo và tính đúng đắn | 3 | 3 | 0 |
| **Tổng** | **56** | **56** | **0** |

### Kiểm thử tự động

Trong 56 ca trên, **31 ca** có test tự động tương ứng. Chạy bằng:

```powershell
cd backend
.\mvnw test                      # trên H2, không cần cài MySQL
.\mvnw test -D"testDb=mysql"     # trên MySQL thật
```

Kết quả: **67/67 test pass** trên cả H2 và MySQL 8.

| Lớp test | Số test | Nội dung |
|---|---|---|
| `InventoryCostCalculationTest` | 11 | Công thức giá vốn bình quân gia quyền |
| `InventoryServiceIntegrationTest` | 16 | Cộng/trừ tồn, chặn vượt tồn, đảo ngược, kiểm kê, **bất biến tồn = tổng giao dịch** |
| `ConcurrentIssueIntegrationTest` | 2 | Hai phiếu xuất đồng thời |
| `DocumentWorkflowIntegrationTest` | 21 | Luồng trạng thái phiếu và các ràng buộc nghiệp vụ |
| `PermissionIntegrationTest` | 17 | Phân quyền theo vai trò và theo kho |
