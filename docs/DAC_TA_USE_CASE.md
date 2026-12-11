# ĐẶC TẢ USE CASE - SMARTSTOCK

Tài liệu đặc tả các use case chính theo khuôn dạng bảng, dùng cho chương *Phân tích và
thiết kế hệ thống* của báo cáo thực tập.

Sơ đồ use case dạng hình: xem `diagrams/use-case-tong-quat.puml` và các file trong cùng
thư mục.

---

## Tác nhân (Actor)

| Tác nhân | Mô tả |
|---|---|
| **Quản trị hệ thống (ADMIN)** | Quản lý người dùng, phân quyền, cấu hình hệ thống, xem nhật ký hoạt động. Có mọi quyền của Quản lý kho trên tất cả các kho. |
| **Quản lý kho (MANAGER)** | Duyệt phiếu nhập/xuất/kiểm kê, quản lý danh mục, xem báo cáo - giới hạn trong các kho được gán. |
| **Nhân viên kho (STAFF)** | Lập phiếu nhập/xuất, nhập số đếm kiểm kê, xem tồn kho - giới hạn trong kho được gán, không thấy giá vốn. |
| **Hệ thống (System)** | Tác nhân thời gian: tự gửi email báo cáo tồn thấp lúc 07:00 và dọn dữ liệu hết hạn lúc 03:00 hằng ngày. |

---

## Danh sách use case

| Mã | Tên use case | Tác nhân chính |
|---|---|---|
| UC01 | Đăng nhập | Cả ba vai trò |
| UC02 | Quên và đặt lại mật khẩu | Cả ba vai trò |
| UC03 | Quản lý người dùng | ADMIN |
| UC04 | Quản lý danh mục sản phẩm | ADMIN, MANAGER |
| UC05 | Lập phiếu nhập kho | STAFF, MANAGER, ADMIN |
| UC06 | Duyệt phiếu nhập kho | MANAGER, ADMIN |
| UC07 | Lập phiếu xuất kho | STAFF, MANAGER, ADMIN |
| UC08 | Duyệt phiếu xuất kho | MANAGER, ADMIN |
| UC09 | Hủy phiếu đã hoàn tất | MANAGER, ADMIN |
| UC10 | Thực hiện kiểm kê kho | STAFF, MANAGER |
| UC11 | Duyệt kết quả kiểm kê | MANAGER, ADMIN |
| UC12 | Xem báo cáo nhập - xuất - tồn | MANAGER, ADMIN |
| UC13 | Xem gợi ý nhập hàng | MANAGER, ADMIN |
| UC14 | Quét mã vạch chọn sản phẩm | STAFF, MANAGER, ADMIN |
| UC15 | Gửi email báo cáo tồn thấp | Hệ thống (hẹn giờ) |

---

## UC01. Đăng nhập

| Mục | Nội dung |
|---|---|
| **Mã** | UC01 |
| **Tên** | Đăng nhập hệ thống |
| **Tác nhân** | Quản trị hệ thống, Quản lý kho, Nhân viên kho |
| **Mô tả** | Người dùng xác thực để vào hệ thống. Hệ thống nội bộ, không cho tự đăng ký. |
| **Tiền điều kiện** | Tài khoản đã được quản trị viên tạo và đang ở trạng thái Đang hoạt động. |
| **Hậu điều kiện** | Người dùng có access token (hạn 15 phút) và refresh token (hạn 7 ngày); một bản ghi đăng nhập thành công được ghi vào nhật ký. |

**Luồng chính:**

1. Người dùng mở trang đăng nhập.
2. Nhập tên đăng nhập và mật khẩu.
3. Hệ thống kiểm tra mật khẩu bằng cách so khớp với bản băm BCrypt trong cơ sở dữ liệu.
4. Hệ thống kiểm tra trạng thái tài khoản phải là Đang hoạt động.
5. Hệ thống đặt lại bộ đếm đăng nhập sai về 0, ghi thời điểm đăng nhập.
6. Hệ thống sinh access token (chứa vai trò và danh sách kho được gán) và refresh token.
7. Hệ thống trả access token trong JSON, đặt refresh token vào cookie HttpOnly.
8. Hệ thống ghi nhật ký "Đăng nhập thành công" kèm địa chỉ IP.
9. Giao diện chuyển tới trang Tổng quan.

**Luồng thay thế:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| 1a | Tài khoản bị đặt cờ bắt buộc đổi mật khẩu | Chuyển tới trang Đổi mật khẩu, chặn các trang khác tới khi đổi xong |

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Tên đăng nhập không tồn tại | Ghi nhật ký "Đăng nhập thất bại"; trả HTTP 401 với thông điệp chung "Tên đăng nhập hoặc mật khẩu không đúng." |
| E2 | Mật khẩu sai | Tăng bộ đếm đăng nhập sai; ghi nhật ký; trả thông điệp **giống hệt** E1 |
| E3 | Tài khoản đã bị khóa | Ghi nhật ký; trả HTTP 403 "Tài khoản của bạn đã bị khóa. Vui lòng liên hệ quản trị viên." |

> **Ghi chú thiết kế:** E1 và E2 cố ý trả cùng một thông điệp. Nếu phân biệt, kẻ tấn công
> có thể dò ra danh sách tên đăng nhập đang tồn tại trong hệ thống.

---

## UC05. Lập phiếu nhập kho

| Mục | Nội dung |
|---|---|
| **Mã** | UC05 |
| **Tên** | Lập phiếu nhập kho |
| **Tác nhân** | Nhân viên kho (chính), Quản lý kho, Quản trị hệ thống |
| **Mô tả** | Ghi nhận hàng nhập vào kho. Phiếu phải được duyệt mới làm thay đổi tồn kho. |
| **Tiền điều kiện** | Đã đăng nhập; được gán kho cần nhập; sản phẩm đang ở trạng thái Đang kinh doanh. |
| **Hậu điều kiện** | Phiếu được lưu ở trạng thái Nháp (hoặc Chờ duyệt nếu gửi duyệt ngay). **Tồn kho chưa thay đổi.** |

**Luồng chính:**

1. Người dùng chọn Phiếu nhập kho → Lập phiếu mới.
2. Hệ thống điền sẵn kho đang làm việc và ngày hôm nay.
3. Người dùng chọn loại phiếu nhập: Nhập mua / Khách trả lại / Nhập khác.
4. Hệ thống hiện ô chọn đối tác hoặc ô lý do tương ứng loại phiếu đã chọn.
5. Người dùng chọn nhà cung cấp (hoặc khách hàng, hoặc ghi lý do).
6. Người dùng thêm dòng hàng bằng ô tìm sản phẩm hoặc nút Quét mã (xem UC14).
7. Hệ thống điền sẵn đơn giá theo giá nhập tham chiếu của sản phẩm và hiện tồn hiện có.
8. Người dùng nhập số lượng và điều chỉnh đơn giá nếu cần.
9. Hệ thống tính thành tiền từng dòng và tổng tiền phiếu ngay khi người dùng nhập.
10. Người dùng bấm Lưu nháp.
11. Hệ thống kiểm tra ràng buộc nghiệp vụ (đối tác/lý do theo loại phiếu, ngày chứng từ
    không ở tương lai, mỗi dòng có số lượng > 0 và đơn giá ≥ 0).
12. Hệ thống sinh mã phiếu `PN-yyyyMMdd-xxx` bằng bộ đếm có khóa dòng.
13. Hệ thống lưu phiếu, ghi người lập và thời điểm lập, ghi nhật ký hoạt động.

**Luồng thay thế:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| 10a | Người dùng bấm "Lưu và gửi duyệt" | Thực hiện bước 11-13 rồi chuyển trạng thái sang Chờ duyệt, gửi thông báo và email cho quản lý kho |
| 6a | Quét mã sản phẩm đã có trên phiếu | Tăng số lượng dòng đó thêm 1 thay vì thêm dòng trùng |

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Phiếu nhập mua chưa chọn nhà cung cấp | Báo "Phiếu nhập mua bắt buộc chọn nhà cung cấp.", không lưu |
| E2 | Phiếu nhập khác chưa ghi lý do | Báo "Phiếu nhập khác bắt buộc ghi lý do.", không lưu |
| E3 | Ngày chứng từ ở tương lai | Báo "Ngày chứng từ không được ở tương lai.", không lưu |
| E4 | Phiếu không có dòng hàng nào | Báo "Phiếu phải có ít nhất một dòng hàng.", không lưu |
| E5 | Sản phẩm đã ngừng kinh doanh | Báo "Sản phẩm ... đã ngừng kinh doanh, không thể chọn vào phiếu mới." |
| E6 | Người dùng không được gán kho đã chọn | Trả HTTP 403 "Bạn không được phân công làm việc tại kho này." |

---

## UC06. Duyệt phiếu nhập kho

| Mục | Nội dung |
|---|---|
| **Mã** | UC06 |
| **Tên** | Duyệt phiếu nhập kho |
| **Tác nhân** | Quản lý kho (chính), Quản trị hệ thống |
| **Mô tả** | Xác nhận phiếu nhập. **Đây là bước duy nhất làm tăng tồn kho.** |
| **Tiền điều kiện** | Phiếu đang ở trạng thái Chờ duyệt; người duyệt có vai trò MANAGER/ADMIN và được gán kho của phiếu. |
| **Hậu điều kiện** | Phiếu ở trạng thái Hoàn tất; tồn kho tăng; giá vốn bình quân được tính lại; mỗi dòng phiếu sinh một giao dịch trong sổ kho. |

**Luồng chính:**

1. Quản lý mở phiếu từ thông báo, email hoặc danh sách phiếu chờ duyệt.
2. Quản lý kiểm tra thông tin phiếu và các dòng hàng.
3. Quản lý bấm Duyệt và xác nhận.
4. Hệ thống **mở một giao dịch cơ sở dữ liệu** và thực hiện trong cùng giao dịch đó:
   - 4.1. Khóa dòng tồn kho của từng sản phẩm, theo thứ tự `product_id` tăng dần.
   - 4.2. Cộng số lượng vào tồn kho của kho tương ứng.
   - 4.3. Tính lại giá vốn bình quân gia quyền:
     `giá vốn mới = (tồn cũ × giá vốn cũ + SL nhập × đơn giá) / (tồn cũ + SL nhập)`
   - 4.4. Ghi một dòng vào `stock_transactions` cho mỗi dòng phiếu, kèm số dư sau giao dịch.
   - 4.5. Đổi trạng thái phiếu sang Hoàn tất, ghi người duyệt và thời điểm duyệt.
5. Hệ thống commit giao dịch.
6. Hệ thống gửi thông báo "Phiếu đã được duyệt" cho người lập.
7. Hệ thống kiểm tra các sản phẩm vừa biến động; nếu tồn ≤ mức tối thiểu thì sinh cảnh báo.
8. Hệ thống ghi nhật ký hoạt động.

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Phiếu không ở trạng thái Chờ duyệt | Báo "Chỉ duyệt được phiếu đang ở trạng thái Chờ duyệt. Phiếu này đang ở trạng thái ..." |
| E2 | Người duyệt là STAFF | Trả HTTP 403 "Bạn không có quyền duyệt phiếu. Chức năng này dành cho quản lý kho." |
| E3 | Người duyệt không được gán kho của phiếu | Trả HTTP 403 "Bạn không được phân công làm việc tại kho này." |
| E4 | Lỗi trong lúc ghi cơ sở dữ liệu | **Rollback toàn bộ** giao dịch: tồn kho và trạng thái phiếu đều không thay đổi |
| E5 | Lỗi gửi email cho người lập | Chỉ ghi log; **không** rollback giao dịch nghiệp vụ (email gửi bất đồng bộ) |

---

## UC08. Duyệt phiếu xuất kho

| Mục | Nội dung |
|---|---|
| **Mã** | UC08 |
| **Tên** | Duyệt phiếu xuất kho |
| **Tác nhân** | Quản lý kho (chính), Quản trị hệ thống |
| **Mô tả** | Xác nhận phiếu xuất và trừ tồn kho. Đây là use case có ràng buộc đồng thời khắt khe nhất. |
| **Tiền điều kiện** | Phiếu ở trạng thái Chờ duyệt; tồn kho đủ cho mọi dòng. |
| **Hậu điều kiện** | Phiếu Hoàn tất; tồn kho giảm; giá vốn tại thời điểm xuất được ghi vào từng dòng phiếu; sổ kho có giao dịch tương ứng. |

**Luồng chính:**

1. Quản lý mở phiếu xuất đang chờ duyệt.
2. Quản lý bấm Duyệt và xác nhận.
3. Hệ thống mở một giao dịch và thực hiện:
   - 3.1. Đọc giá vốn hiện tại của từng sản phẩm, ghi vào dòng phiếu (`unit_cost`).
   - 3.2. Khóa dòng tồn kho của mọi sản phẩm trên phiếu, theo `product_id` tăng dần.
   - 3.3. **Kiểm tra lại tồn** trên số liệu vừa khóa. Thu thập toàn bộ dòng thiếu.
   - 3.4. Nếu đủ tồn: trừ số lượng, ghi giao dịch kho cho từng dòng.
   - 3.5. Đổi trạng thái phiếu sang Hoàn tất, tính tổng giá trị xuất.
4. Hệ thống commit giao dịch.
5. Hệ thống thông báo cho người lập; kiểm tra và cảnh báo tồn thấp nếu có.

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Không đủ tồn ở một hoặc nhiều dòng | Rollback toàn bộ; trả lỗi liệt kê **từng** sản phẩm thiếu kèm số cần và số còn lại |
| E2 | Một phiếu khác vừa được duyệt trước và lấy hết hàng | Nhờ khóa dòng ở 3.2, phiếu này đọc được số tồn **đã cập nhật** và rơi vào E1 |
| E3 | Phiếu không ở trạng thái Chờ duyệt | Báo lỗi trạng thái, không xử lý |

> **Ghi chú thiết kế quan trọng:** bước 3.2 và 3.3 phải theo đúng thứ tự này. Nếu kiểm tra
> tồn *trước* khi khóa dòng, hai người duyệt đồng thời đều thấy "đủ hàng" rồi cùng trừ,
> làm tồn kho âm. Có integration test (`ConcurrentIssueIntegrationTest`) chạy hai luồng
> song song để chứng minh chỉ một phiếu thành công.

---

## UC09. Hủy phiếu đã hoàn tất

| Mục | Nội dung |
|---|---|
| **Mã** | UC09 |
| **Tên** | Hủy phiếu đã hoàn tất |
| **Tác nhân** | Quản lý kho, Quản trị hệ thống |
| **Mô tả** | Điều chỉnh sai sót của phiếu đã duyệt. Hệ thống **không sửa** phiếu cũ mà sinh giao dịch đảo ngược. |
| **Tiền điều kiện** | Phiếu ở trạng thái Hoàn tất; người thực hiện là MANAGER/ADMIN của kho đó. |
| **Hậu điều kiện** | Phiếu ở trạng thái Đã hủy, lưu lý do và người hủy; sổ kho có thêm giao dịch REVERSAL; giao dịch gốc **được giữ nguyên**. |

**Luồng chính:**

1. Người dùng mở phiếu đã hoàn tất, bấm Hủy phiếu.
2. Hệ thống yêu cầu nhập lý do (bắt buộc, tối thiểu 3 ký tự).
3. Hệ thống lấy danh sách giao dịch gốc của phiếu.
4. Hệ thống khóa dòng tồn của mọi sản phẩm liên quan.
5. Hệ thống kiểm tra khả năng đảo ngược: với giao dịch làm **giảm** tồn khi đảo (tức hủy
   phiếu nhập), tồn phải còn đủ.
6. Hệ thống ghi giao dịch REVERSAL với lượng ngược dấu, cập nhật tồn kho.
7. Hệ thống đổi trạng thái phiếu sang Đã hủy, lưu lý do, người hủy, thời điểm hủy.
8. Hệ thống thông báo cho người lập và ghi nhật ký.

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Hủy phiếu nhập nhưng hàng đã xuất đi, tồn không đủ để trừ lại | **Chặn**, nêu rõ sản phẩm nào và còn bao nhiêu. Người dùng phải lập phiếu xuất điều chỉnh thay vì hủy |
| E2 | Phiếu chưa hoàn tất | Báo "Chỉ hủy được phiếu đã hoàn tất. Phiếu nháp hoặc chờ duyệt thì xóa hoặc từ chối." |
| E3 | Không nhập lý do | Không cho xác nhận |

---

## UC10. Thực hiện kiểm kê kho

| Mục | Nội dung |
|---|---|
| **Mã** | UC10 |
| **Tên** | Thực hiện kiểm kê kho |
| **Tác nhân** | Nhân viên kho, Quản lý kho |
| **Mô tả** | Đếm số hàng thực tế trong kho và so với số hệ thống. |
| **Tiền điều kiện** | Được gán kho; kho có sản phẩm; kho **không** có đợt kiểm kê nào đang mở. |
| **Hậu điều kiện** | Đợt kiểm kê được tạo với số tồn hệ thống đã chụp lại; số đếm thực tế được lưu. |

**Luồng chính:**

1. Người dùng chọn Kiểm kê kho → Tạo đợt kiểm kê.
2. Người dùng chọn kho, ngày kiểm kê, và phạm vi (toàn bộ hoặc theo loại hàng).
3. Hệ thống **chụp lại** số tồn hiện tại và giá vốn của từng sản phẩm trong phạm vi.
4. Hệ thống sinh mã `KK-yyyyMMdd-xxx` và tạo một dòng kiểm kê cho mỗi sản phẩm.
5. Nhân viên đi đếm trong kho, dùng điện thoại nhập số thực tế từng dòng; có thể quét mã
   để nhảy nhanh tới sản phẩm đang cầm trên tay (UC14).
6. Hệ thống tính chênh lệch (thực tế − hệ thống) và giá trị chênh lệch theo giá vốn,
   hiển thị ngay khi nhập.
7. Người dùng bấm Lưu số đếm (có thể lưu nhiều lần, không cần đếm hết một lượt).
8. Khi đã đếm đủ, người dùng bấm Gửi duyệt.

**Luồng thay thế:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| 5a | Có phiếu nhập/xuất được duyệt tại kho trong lúc kiểm kê | Hệ thống hiện cảnh báo kèm mã các phiếu đó, vì số tồn hệ thống đã chụp không còn khớp thực tế |

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Kho đã có đợt kiểm kê chưa hoàn tất | Chặn: "Kho này đang có một đợt kiểm kê chưa hoàn tất..." |
| E2 | Kho chưa có sản phẩm nào | Chặn: "Kho chưa có sản phẩm nào để kiểm kê." |
| E3 | Gửi duyệt khi còn dòng chưa đếm | Chặn: "Còn N mặt hàng chưa nhập số thực tế." (tránh điều chỉnh nhầm thành 0) |

---

## UC11. Duyệt kết quả kiểm kê

| Mục | Nội dung |
|---|---|
| **Mã** | UC11 |
| **Tên** | Duyệt kết quả kiểm kê |
| **Tác nhân** | Quản lý kho, Quản trị hệ thống |
| **Mô tả** | Chấp nhận kết quả đếm và điều chỉnh tồn kho về đúng số thực tế. |
| **Tiền điều kiện** | Đợt kiểm kê ở trạng thái Chờ duyệt; đã đếm đủ mọi dòng. |
| **Hậu điều kiện** | Tồn kho của các sản phẩm lệch được điều chỉnh về số thực tế; mỗi dòng lệch sinh một giao dịch ADJUSTMENT. |

**Luồng chính:**

1. Quản lý mở đợt kiểm kê, xem danh sách chênh lệch và tổng giá trị chênh lệch.
2. Quản lý bấm Duyệt kiểm kê và xác nhận.
3. Hệ thống lọc ra các dòng **có chênh lệch** (dòng khớp thì không xử lý).
4. Với mỗi dòng lệch, trong một giao dịch: khóa dòng tồn, đặt tồn bằng số thực tế, ghi
   giao dịch ADJUSTMENT với lượng bằng đúng phần lệch.
5. Hệ thống đổi trạng thái đợt sang Hoàn tất, ghi người duyệt.
6. Hệ thống thông báo cho người lập đợt kiểm kê.

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Số thực tế âm | Chặn: "Số lượng thực tế không được âm." |
| E2 | Người duyệt là STAFF | Trả HTTP 403 "Bạn không có quyền duyệt kiểm kê." |
| E3 | Hủy đợt kiểm kê đã duyệt | Chặn: "Không thể hủy đợt kiểm kê đã duyệt vì tồn kho đã được điều chỉnh. Vui lòng tạo đợt kiểm kê mới." |

---

## UC13. Xem gợi ý nhập hàng

| Mục | Nội dung |
|---|---|
| **Mã** | UC13 |
| **Tên** | Xem gợi ý nhập hàng (dự báo nhu cầu) |
| **Tác nhân** | Quản lý kho, Quản trị hệ thống |
| **Mô tả** | Hệ thống tính lượng cần nhập cho từng mặt hàng dựa trên lịch sử xuất kho. |
| **Tiền điều kiện** | Đã đăng nhập với vai trò MANAGER/ADMIN; chọn một kho cụ thể. |
| **Hậu điều kiện** | Hiển thị danh sách gợi ý, sắp xếp theo số ngày còn đủ hàng tăng dần. Có thể sinh phiếu nhập nháp từ danh sách đã chọn. |

**Luồng chính:**

1. Người dùng chọn Gợi ý nhập hàng, chọn kho và khoảng thời gian lịch sử (30/60/90 ngày).
2. Hệ thống đọc tham số cấu hình: thời gian chờ hàng (mặc định 7 ngày), số ngày dự trữ
   (mặc định 14 ngày).
3. Với mỗi sản phẩm trong kho, hệ thống tính:
   - Lượng xuất trung bình/ngày = tổng xuất trong N ngày / N
   - Số ngày còn đủ hàng = tồn hiện tại / lượng xuất trung bình mỗi ngày
   - SL nên nhập = trung bình/ngày × (chờ hàng + dự trữ) + tồn tối thiểu − tồn hiện tại,
     làm tròn lên, không âm
4. Hệ thống bỏ qua mặt hàng vừa không cần nhập vừa không ở mức tồn thấp.
5. Hệ thống sắp xếp theo số ngày còn đủ hàng tăng dần và hiển thị kèm công thức giải thích.
6. Người dùng có thể xem biểu đồ lượng xuất theo ngày của một sản phẩm.
7. Người dùng chọn các dòng cần nhập và bấm "Tạo phiếu nhập từ gợi ý".
8. Hệ thống tạo một phiếu nhập ở trạng thái **Nháp** với đúng các mặt hàng và số lượng
   gợi ý, rồi mở trang sửa phiếu đó.

**Luồng thay thế:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| 3a | Sản phẩm chưa từng xuất trong kỳ | Không dự báo được số ngày còn đủ; hiển thị dấu gạch và xếp xuống cuối danh sách |

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Người dùng là STAFF | Menu không hiện; gọi API trả HTTP 403 |
| E2 | Chưa chọn kho | Hệ thống tự chọn kho đang làm việc hoặc kho đầu tiên trong danh sách được gán |

---

## UC14. Quét mã vạch chọn sản phẩm

| Mục | Nội dung |
|---|---|
| **Mã** | UC14 |
| **Tên** | Quét mã vạch/QR để chọn sản phẩm |
| **Tác nhân** | Nhân viên kho, Quản lý kho, Quản trị hệ thống |
| **Mô tả** | Thay vì tìm sản phẩm bằng tay, người dùng quét mã vạch trên bao bì. |
| **Tiền điều kiện** | Đang ở màn hình lập phiếu hoặc nhập số đếm kiểm kê; đã chọn kho. |
| **Hậu điều kiện** | Sản phẩm được thêm vào phiếu (hoặc con trỏ nhảy tới đúng dòng kiểm kê). |

**Luồng chính (quét bằng camera - trên điện thoại):**

1. Người dùng bấm nút Quét mã.
2. Hệ thống xin quyền truy cập camera và mở khung hình.
3. Người dùng đưa mã vạch vào khung.
4. Thư viện nhận dạng mã (EAN-13, EAN-8, Code 128, Code 39, QR).
5. Hệ thống tra sản phẩm theo mã vạch; nếu không khớp thì thử khớp theo mã SKU.
6. Hệ thống thêm sản phẩm vào phiếu kèm tồn hiện có tại kho đang chọn.
7. Hệ thống đóng khung quét.

**Luồng thay thế:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| 1a | Dùng máy quét USB trên máy tính | Người dùng chuyển sang tab "Nhập mã bằng tay"; máy quét hoạt động như bàn phím, tự gõ mã và nhấn Enter |
| 6a | Sản phẩm đã có trên phiếu | Tăng số lượng dòng đó thêm 1 |
| 6b | Đang ở màn hình kiểm kê | Tô sáng và cuộn tới đúng dòng sản phẩm thay vì thêm dòng mới |

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Người dùng từ chối quyền camera | Hiện hướng dẫn "Bạn chưa cho phép truy cập camera..." và gợi ý dùng tab nhập mã bằng tay |
| E2 | Trang không chạy trên HTTPS hoặc localhost | Trình duyệt không cho mở camera; hệ thống giải thích và gợi ý nhập mã bằng tay |
| E3 | Mã vạch không có trong hệ thống | Báo "Không tìm thấy sản phẩm với mã ... Vui lòng kiểm tra lại mã vạch." |
| E4 | Sản phẩm đã ngừng kinh doanh | Báo "Sản phẩm ... đã ngừng kinh doanh, không thể chọn vào phiếu mới." |

---

## UC15. Gửi email báo cáo tồn thấp (tác nhân hệ thống)

| Mục | Nội dung |
|---|---|
| **Mã** | UC15 |
| **Tên** | Gửi email báo cáo hàng tồn thấp hằng ngày |
| **Tác nhân** | Hệ thống (tác vụ hẹn giờ) |
| **Mô tả** | Mỗi sáng hệ thống tổng hợp hàng tồn thấp và gửi email cho người phụ trách. |
| **Tiền điều kiện** | Cấu hình `LOW_STOCK_REPORT_ENABLED` đang bật; đến 07:00 giờ Việt Nam. |
| **Hậu điều kiện** | Mỗi quản lý kho và quản trị viên nhận một email liệt kê hàng tồn thấp **thuộc phạm vi kho của họ**. |

**Luồng chính:**

1. Đến 07:00 (múi giờ `Asia/Ho_Chi_Minh`), bộ hẹn giờ kích hoạt tác vụ.
2. Hệ thống kiểm tra cấu hình bật/tắt.
3. Hệ thống lấy danh sách người nhận: mọi ADMIN và MANAGER đang hoạt động.
4. Với từng người nhận, hệ thống xác định phạm vi kho (ADMIN: tất cả; MANAGER: kho được gán).
5. Hệ thống truy vấn các dòng tồn có `quantity ≤ min_stock` trong phạm vi đó.
6. Nếu danh sách rỗng, **không gửi email** cho người đó.
7. Nếu có, hệ thống dựng email HTML (bảng gồm SKU, tên, kho, tồn hiện tại, tồn tối thiểu)
   và gửi bất đồng bộ.
8. Hệ thống ghi log số người nhận đã gửi.

**Luồng ngoại lệ:**

| Mã | Tình huống | Xử lý |
|---|---|---|
| E1 | Máy chủ SMTP lỗi | Ghi log lỗi; các người nhận còn lại vẫn được gửi; tác vụ không làm sập ứng dụng |
| E2 | Cấu hình đang tắt | Ghi log "bỏ qua tác vụ hôm nay" và kết thúc |
| E3 | Không có người nhận nào đang hoạt động | Ghi log cảnh báo và kết thúc |
