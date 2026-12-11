# CÁC GIẢ ĐỊNH VÀ QUYẾT ĐỊNH THIẾT KẾ

Tài liệu này ghi lại những điểm đặc tả chưa nói rõ, cùng phương án đã chọn và **lý do**.
Mục đích: khi bảo vệ đồ án, người trình bày giải thích được tại sao làm như vậy; và khi
người khác tiếp nhận mã nguồn, họ hiểu được bối cảnh của từng quyết định.

---

## 1. Nghiệp vụ kho

### 1.1. Giá vốn khi tồn cũ bằng 0

**Chưa rõ:** công thức bình quân gia quyền chia cho `(tồn cũ + SL nhập)`; nếu tồn cũ là 0
thì giá vốn cũ không có ý nghĩa.

**Đã chọn:** khi tồn cũ ≤ 0, lấy luôn đơn giá nhập làm giá vốn mới.

**Lý do:** không có hàng cũ nào để bình quân, nên giá vốn phải bằng đúng giá của lô vừa nhập.

### 1.2. Giá vốn khi xuất kho

**Chưa rõ:** xuất kho có làm đổi giá vốn không.

**Đã chọn:** không đổi. Giá vốn bình quân tại thời điểm xuất được **ghi vào dòng phiếu**
(`stock_issue_items.unit_cost`) và vào sổ giao dịch.

**Lý do:** đây là bản chất của phương pháp bình quân gia quyền. Ghi lại giá vốn lúc xuất
giúp báo cáo giá trị xuất kho của kỳ cũ vẫn đúng, dù giá vốn hiện tại đã thay đổi vì các
lần nhập sau.

### 1.3. Mã phiếu có thể nhảy số

**Chưa rõ:** mã phiếu có bắt buộc liên tục không.

**Đã chọn:** bộ đếm mã phiếu tăng trong **giao dịch riêng** (`REQUIRES_NEW`). Nếu phiếu bị
rollback, số đã cấp bị bỏ trống (ví dụ có PN-...-001 và PN-...-003, thiếu 002).

**Lý do:** đánh đổi có chủ đích. Nếu để bộ đếm trong cùng giao dịch với phiếu, hai người
tạo phiếu cùng lúc có thể nhận trùng mã khi một giao dịch rollback. **Trùng mã nguy hiểm
hơn nhảy số** vì nó phá ràng buộc truy vết chứng từ.

### 1.4. Hủy phiếu nhập khi hàng đã xuất đi

**Chưa rõ:** xử lý thế nào khi hủy phiếu nhập mà tồn không còn đủ để trừ lại.

**Đã chọn:** **chặn** thao tác hủy, kèm thông báo nêu rõ sản phẩm nào thiếu và còn bao nhiêu.
Người dùng phải lập phiếu xuất điều chỉnh thay vì hủy.

**Lý do:** cho hủy sẽ làm tồn kho âm - trạng thái không có thật trong kho vật lý và sẽ
phá vỡ mọi báo cáo sau đó.

### 1.5. Một kho chỉ có một đợt kiểm kê mở

**Chưa rõ:** có cho mở nhiều đợt kiểm kê song song trên cùng một kho không.

**Đã chọn:** chặn tạo đợt mới khi kho còn đợt chưa hoàn tất.

**Lý do:** hai đợt cùng chụp số tồn ở hai thời điểm khác nhau rồi lần lượt điều chỉnh sẽ
ghi đè kết quả của nhau, không ai biết số nào đúng.

### 1.6. Kiểm kê không tính vào nhu cầu dự báo

**Chưa rõ:** giao dịch điều chỉnh kiểm kê có tính vào "lượng xuất" khi dự báo nhập hàng không.

**Đã chọn:** không. Chỉ giao dịch loại `ISSUE` được tính.

**Lý do:** điều chỉnh kiểm kê phản ánh sai lệch kiểm đếm hoặc thất thoát, không phải nhu
cầu mua của khách. Tính vào sẽ làm dự báo bị lệch.

### 1.7. Ngày chứng từ không được ở tương lai

**Chưa rõ:** đặc tả không giới hạn ngày chứng từ.

**Đã chọn:** chặn ngày lớn hơn hôm nay.

**Lý do:** phiếu ghi ngày tương lai làm báo cáo của kỳ hiện tại thiếu số liệu, và tồn kho
thể hiện hàng "đã về" trong khi thực tế chưa.

### 1.8. Lọc tồn kho theo kho khi người dùng chọn "Tất cả kho"

**Chưa rõ:** MANAGER phụ trách nhiều kho thì mặc định xem gì.

**Đã chọn:** mặc định xem **gộp các kho được gán**. ADMIN gộp toàn bộ kho.
Riêng trang *Gợi ý nhập hàng* bắt buộc chọn một kho cụ thể.

**Lý do:** nhu cầu nhập hàng của mỗi kho khác nhau; gộp nhiều kho sẽ cho ra con số không
dùng được để đặt hàng.

---

## 2. Phân quyền

### 2.1. STAFF được xem đơn giá trên phiếu do chính mình lập

**Theo đặc tả:** "STAFF chỉ thấy đơn giá trên phiếu do mình lập".

**Đã chọn:** DTO phiếu trả đơn giá và thành tiền khi `createdBy` là chính người đang xem;
các trường hợp khác trả `null`. Trên tồn kho, báo cáo và dashboard, STAFF **không bao giờ**
thấy giá vốn/giá trị tồn.

**Lý do:** nhân viên cần biết đơn giá mình vừa nhập để đối chiếu với hóa đơn nhà cung cấp,
nhưng không cần biết giá vốn toàn kho.

### 2.2. ADMIN sửa được phiếu nháp của người khác

**Chưa rõ:** đặc tả nói "phiếu nháp của mình".

**Đã chọn:** người lập sửa phiếu của mình; **ADMIN** sửa được phiếu nháp của mọi người.

**Lý do:** tình huống thực tế là nhân viên nghỉ việc hoặc nghỉ phép, để lại phiếu nháp dở
dang mà không ai xử lý được.

### 2.3. Tài khoản chưa được gán kho không thấy dữ liệu nào

**Chưa rõ:** MANAGER/STAFF chưa được gán kho thì thấy gì.

**Đã chọn:** báo lỗi rõ ràng "Tài khoản của bạn chưa được gán kho nào. Vui lòng liên hệ
quản trị viên." thay vì trả danh sách rỗng.

**Lý do:** danh sách rỗng khiến người dùng tưởng hệ thống chưa có dữ liệu; thông báo rõ
giúp họ biết phải làm gì.

### 2.4. Phải luôn còn ít nhất một ADMIN đang hoạt động

**Chưa rõ:** đặc tả không nói.

**Đã chọn:** chặn khóa hoặc hạ quyền ADMIN cuối cùng. Không ai tự khóa chính mình.

**Lý do:** nếu không, hệ thống có thể rơi vào trạng thái không ai vào quản trị được, phải
sửa trực tiếp cơ sở dữ liệu.

---

## 3. Kỹ thuật

### 3.1. Access token giữ trong bộ nhớ, không lưu localStorage

**Đã chọn:** access token chỉ nằm trong biến JavaScript; refresh token trong cookie
`HttpOnly`. Tải lại trang (F5) thì ứng dụng tự gọi `/api/auth/refresh` để lấy lại.

**Lý do:** token trong `localStorage` có thể bị đọc nếu website bị tấn công XSS. Cookie
`HttpOnly` thì JavaScript không đọc được.

**Đánh đổi:** mỗi lần tải lại trang có thêm một request refresh (khoảng 100-200 ms).

### 3.2. Access token mang sẵn vai trò và danh sách kho

**Đã chọn:** nhúng `role` và danh sách `warehouseIds` vào access token.

**Lý do:** mỗi request không phải truy vấn lại bảng người dùng và bảng gán kho.

**Hệ quả cần biết:** khi ADMIN đổi quyền của ai đó, thay đổi có hiệu lực sau khi access
token cũ hết hạn (tối đa 15 phút) hoặc khi người đó làm mới token. Khi **khóa tài khoản**,
hệ thống thu hồi toàn bộ refresh token nên người đó bị đăng xuất ngay ở lần refresh kế tiếp.

### 3.3. Giá trị tồn trong báo cáo dùng giá vốn hiện tại

**Chưa rõ:** giá trị tồn cuối kỳ của kỳ quá khứ nên tính theo giá vốn nào.

**Đã chọn:** dùng giá vốn **hiện tại** của sản phẩm, và ghi rõ điều này trên giao diện.

**Lý do:** tính lại giá vốn tại từng thời điểm quá khứ đòi hỏi dựng lại toàn bộ lịch sử
bình quân gia quyền - chi phí xử lý lớn, trong khi mục đích quản trị chỉ cần biết giá trị
hàng đang nằm trong kho. Số lượng nhập/xuất/tồn trong báo cáo vẫn **chính xác tuyệt đối**
vì tính từ sổ giao dịch.

### 3.4. Thông báo realtime chỉ trong một tiến trình backend

**Đã chọn:** danh sách kết nối SSE lưu trong bộ nhớ của tiến trình.

**Lý do:** phạm vi đồ án chạy một bản backend. Nếu mở rộng nhiều bản song song, cần thêm
Redis Pub/Sub để phát thông báo giữa các bản.

**Đường dự phòng đã có:** giao diện vẫn hỏi lại số thông báo chưa đọc mỗi 60 giây, nên số
đếm không bao giờ "đứng" quá một phút dù SSE bị proxy chặn.

### 3.5. Tác vụ hẹn giờ chưa có khóa phân tán

**Đã chọn:** dùng `@Scheduled` thuần.

**Lý do:** một bản backend thì không có xung đột. Nếu chạy nhiều bản, email báo cáo tồn
thấp có thể bị gửi trùng; khi đó bổ sung ShedLock.

### 3.6. Test mặc định chạy trên H2 thay vì MySQL

**Đã chọn:** hồ sơ `test` dùng H2 ở chế độ tương thích MySQL. Có thêm hồ sơ `mysqltest`
để chạy cùng bộ test trên MySQL thật.

**Lý do:** người chấm có thể chạy `mvnw test` ngay mà không cần cài MySQL hay Docker.
Các hành vi phụ thuộc MySQL (khóa dòng `SELECT ... FOR UPDATE`) được kiểm chứng lại bằng
hồ sơ `mysqltest`.

### 3.7. Độ rộng cột Excel đặt tường minh

**Đã chọn:** không dùng `autoSizeColumn` của Apache POI.

**Lý do:** hàm đó cần thư viện vẽ font của hệ điều hành (freetype/fontconfig). Trên ảnh
Docker gọn nhẹ, thư viện này không có sẵn nên chức năng xuất Excel sẽ lỗi ngay trên môi
trường thật dù máy phát triển vẫn chạy tốt. (Dockerfile đã cài `fontconfig`, nhưng đặt
độ rộng tường minh vẫn nhanh hơn và chắc chắn hơn.)

### 3.8. Font Noto Sans thay cho Roboto

**Theo đặc tả:** "nhúng font hỗ trợ tiếng Việt (Noto Sans/Roboto)".

**Đã chọn:** Noto Sans (SIL Open Font License 1.1).

**Lý do:** đặc tả cho phép cả hai. Noto Sans phủ đầy đủ bảng chữ Latin mở rộng của tiếng
Việt và tải được trực tiếp từ kho chính thức của dự án Noto Fonts.

### 3.9. Dev proxy xóa header Origin

**Đã chọn:** proxy của Vite xóa header `Origin` khi chuyển request sang backend.

**Lý do:** nếu cổng 5173 bị chiếm, Vite tự chuyển sang 5174 và backend sẽ từ chối vì origin
đó không nằm trong danh sách CORS. Xóa header khiến backend coi đây là request thường, nhờ
vậy môi trường phát triển chạy được ở bất kỳ cổng nào mà không phải sửa cấu hình backend.

---

## 4. Dữ liệu demo

### 4.1. Dùng hạt giống ngẫu nhiên cố định

**Đã chọn:** `new Random(20261031L)`.

**Lý do:** mỗi lần chạy lại seed cho ra **cùng một bộ dữ liệu**, nên ảnh chụp màn hình
trong tài liệu luôn khớp với hệ thống, và lỗi phát hiện được có thể tái hiện.

### 4.2. Seed đi qua InventoryService

**Theo đặc tả:** bắt buộc.

**Cách làm:** mỗi phiếu demo được lưu rồi gọi `applyReceipt`/`applyIssue`/
`applyStocktakeAdjustment` như khi người dùng bấm Duyệt.

**Kết quả kiểm chứng:** trên dữ liệu demo (khoảng 330 phiếu, hơn 1.700 giao dịch), truy vấn đối
chiếu `tồn = tổng giao dịch` cho **0 dòng lệch**.

### 4.3. Hai nhóm dữ liệu cố ý tạo ra để minh họa

- **8 sản phẩm dưới mức tồn tối thiểu**: để dashboard, cảnh báo tồn thấp và gợi ý nhập
  hàng có số liệu ngay khi mở lần đầu.
- **20 sản phẩm đầu danh sách không phát sinh xuất** sau giai đoạn nhập mồi: để báo cáo
  hàng tồn lâu có dữ liệu.

---

## 5. Ngoài phạm vi (không làm, theo mục 5.4 của đặc tả)

Kế toán, công nghệ nợ, hóa đơn điện tử; bán hàng/POS; thanh toán trực tuyến; ứng dụng di
động riêng (chỉ web responsive); tích hợp sàn thương mại điện tử và đơn vị vận chuyển;
chuyển kho giữa các kho; quản lý vị trí khu - kệ - tầng - ô.

Hai điểm đáng lưu ý khi mở rộng sau này:

- **Chuyển kho giữa các kho**: có thể làm bằng cách ghép một phiếu xuất ở kho nguồn và một
  phiếu nhập ở kho đích, dùng lại `InventoryService` mà không phải sửa lõi kho.
- **Theo dõi hạn sử dụng**: bối cảnh đề bài có nêu nhưng mục 5 không đưa vào danh sách
  chức năng. Nếu làm, cần thêm bảng lô hàng (batch) và đổi cách tính giá vốn sang FIFO
  theo lô - đây là thay đổi lớn ở lõi kho.
