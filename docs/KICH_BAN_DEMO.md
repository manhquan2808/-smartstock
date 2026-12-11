# KỊCH BẢN DEMO SMARTSTOCK

Kịch bản trình bày hệ thống trong khoảng **12-15 phút**, đi qua đủ các chức năng trọng tâm
và cho thấy rõ ba vai trò khác nhau.

---

## Chuẩn bị trước khi demo

### Nếu demo trên máy cá nhân

```powershell
# 1. Khởi động MySQL và Mailpit
docker compose --profile dev up -d

# 2. Backend (cửa sổ PowerShell 1)
cd backend
.\mvnw spring-boot:run -D"spring-boot.run.profiles=demo"
# Chờ tới khi thấy dòng: Started SmartStockApplication

# 3. Frontend (cửa sổ PowerShell 2)
cd frontend
npm run dev
```

### Nếu demo trên bản triển khai trực tuyến

Mở trước **2-3 phút**: `https://<ten-dich-vu>.onrender.com/actuator/health`
Chờ tới khi trả về `{"status":"UP"}` thì dịch vụ đã thức (gói miễn phí của Render ngủ sau
15 phút không dùng).

### Mở sẵn các tab trình duyệt

| Tab | Địa chỉ | Dùng để |
|---|---|---|
| 1 | <http://localhost:5173> | Đăng nhập `nhanvien` |
| 2 | <http://localhost:5173> (cửa sổ ẩn danh) | Đăng nhập `quanly` - để thấy thông báo realtime |
| 3 | <http://localhost:8025> | Mailpit, xem email hệ thống gửi |
| 4 | <http://localhost:8080/swagger-ui.html> | Tài liệu API (nếu hội đồng muốn xem) |

> **Mẹo quan trọng:** dùng hai cửa sổ trình duyệt riêng (một thường, một ẩn danh) để đăng
> nhập hai tài khoản cùng lúc. Nhờ vậy khi `nhanvien` gửi duyệt phiếu, hội đồng thấy ngay
> chuông thông báo của `quanly` nhảy số **mà không cần tải lại trang**.

---

## Bước 0. Mở đầu (1 phút)

**Nói:**

> "Em xin trình bày hệ thống SmartStock - website quản lý kho đa chi nhánh. Bài toán đặt
> ra là doanh nghiệp đang quản lý kho bằng Excel nên gặp ba vấn đề: số tồn sai khi nhiều
> người cùng sửa, không truy được ai sửa gì, và thường xuyên xuất bán quá số hàng thực có.
>
> Hệ thống có ba vai trò: nhân viên kho lập phiếu, quản lý kho duyệt phiếu, và quản trị
> viên quản lý người dùng. Em sẽ demo theo đúng luồng làm việc thật của một ngày."

**Làm:** mở trang đăng nhập, chỉ vào ba tài khoản demo ghi sẵn trên trang.

---

## Bước 1. Nhân viên lập phiếu nhập bằng quét mã (2 phút)

**Tab 1** - đăng nhập `nhanvien` / `Nhanvien@123`

**Nói:**

> "Đây là tài khoản nhân viên kho Hà Nội. Để ý ba điểm: menu không có mục Báo cáo và
> Quản trị; dashboard không có ô tổng giá trị tồn; và trên thanh tiêu đề chỉ có kho Hà Nội
> vì nhân viên này chỉ được phân công một kho."

**Làm:**

1. Vào **Phiếu nhập kho** → **Lập phiếu mới**
2. Loại phiếu: *Nhập mua* → chọn một nhà cung cấp
3. Bấm **Quét mã** → chuyển sang tab *Nhập mã bằng tay* → dán mã `8930000000019` → Enter

**Nói:**

> "Hệ thống tra mã vạch và thêm sản phẩm vào phiếu. Trên điện thoại thì quét bằng camera;
> ở máy tính dùng máy quét USB - loại máy này hoạt động như bàn phím nên chỉ cần con trỏ
> đang ở trong ô này. Nếu quét trùng một sản phẩm, hệ thống tăng số lượng thay vì thêm
> dòng mới."

4. Quét lại **cùng mã đó** một lần nữa → chỉ vào số lượng đã tăng lên 2
5. Nhập số lượng 50, kiểm tra đơn giá đã được điền sẵn theo giá nhập tham chiếu
6. Thêm 1-2 sản phẩm nữa bằng ô tìm kiếm
7. Bấm **Lưu và gửi duyệt**

**Nói:**

> "Mã phiếu PN-20261031-xxx được hệ thống tự sinh, an toàn khi nhiều người tạo phiếu cùng
> lúc nhờ khóa dòng ở cơ sở dữ liệu. Phiếu đang ở trạng thái Chờ duyệt và **chưa làm thay
> đổi tồn kho** - chỉ khi quản lý duyệt thì tồn mới tăng."

---

## Bước 2. Quản lý nhận thông báo realtime và duyệt phiếu (2 phút)

**Tab 2** (cửa sổ ẩn danh) - đã đăng nhập `quanly` / `Quanly@123`

**Nói:**

> "Chuyển sang tài khoản quản lý kho. Chuông thông báo vừa nhảy số **ngay lập tức**, không
> cần tải lại trang - hệ thống dùng Server-Sent Events để đẩy thông báo từ máy chủ xuống
> trình duyệt. Đồng thời quản lý cũng nhận được một email."

**Làm:**

1. Chỉ vào số trên **chuông thông báo**, bấm vào để mở
2. Chuyển sang **tab 3 (Mailpit)** → chỉ vào email "Phiếu nhập PN-... chờ duyệt"
3. Quay lại tab 2 → bấm vào thông báo để mở phiếu
4. Chỉ vào thanh tiến trình trạng thái (Nháp → Chờ duyệt → Hoàn tất)
5. Bấm **Duyệt** → xác nhận

**Nói:**

> "Khi duyệt, hệ thống làm bốn việc trong **một giao dịch duy nhất**: cộng tồn kho, tính
> lại giá vốn bình quân gia quyền, ghi một dòng vào sổ giao dịch kho cho mỗi dòng phiếu,
> và đổi trạng thái phiếu. Nếu một bước lỗi thì tất cả được hoàn lại, không bao giờ có
> trạng thái nửa vời."

6. Vào **Tồn kho** → tìm sản phẩm vừa nhập → chỉ vào số tồn đã tăng
7. Bấm biểu tượng **thẻ kho** ở cuối dòng

**Nói:**

> "Đây là thẻ kho - lịch sử biến động của sản phẩm. Dòng cuối là phiếu vừa duyệt. Cột tồn
> lũy kế cho thấy số tồn sau từng giao dịch. Đây là công cụ đối chiếu khi có nghi vấn về
> số liệu: mỗi thay đổi tồn đều truy được về một chứng từ cụ thể."

---

## Bước 3. Chặn xuất vượt tồn (2 phút) - **điểm nhấn kỹ thuật**

**Tab 1** (`nhanvien`)

**Làm:**

1. Vào **Phiếu xuất kho** → **Lập phiếu mới**
2. Loại phiếu: *Xuất bán* → chọn khách hàng
3. Thêm một sản phẩm, xem cột **Tồn hiện có** (ví dụ còn 10)
4. Nhập số lượng **lớn hơn tồn** (ví dụ 50)

**Nói:**

> "Ngay khi nhập quá số tồn, dòng này bị tô đỏ và hệ thống hiện cảnh báo nêu rõ cần bao
> nhiêu, còn bao nhiêu. Phiếu nháp vẫn lưu được - vì nhân viên có thể đang chuẩn bị phiếu
> cho lô hàng sắp về - nhưng không gửi duyệt được."

5. Bấm **Lưu và gửi duyệt** → hệ thống chặn, hiện bảng liệt kê sản phẩm thiếu

**Nói:**

> "Hệ thống kiểm tra tồn ở **ba thời điểm**: khi lưu nháp thì chỉ cảnh báo, khi gửi duyệt
> thì chặn, và kiểm tra lại lần nữa khi quản lý duyệt. Lần kiểm tra thứ ba là quan trọng
> nhất vì nó diễn ra sau khi đã khóa dòng tồn kho.
>
> Em có viết một test tự động cho tình huống này: hai phiếu xuất 60 đơn vị trên tồn 100,
> được duyệt **đồng thời** từ hai luồng khác nhau. Kết quả luôn là chỉ một phiếu thành
> công, phiếu còn lại bị chặn, và tồn cuối là 40 - không bao giờ âm."

6. Sửa số lượng xuống trong tồn → **Lưu và gửi duyệt** → thành công
7. **Tab 2** (`quanly`) → duyệt phiếu xuất này

---

## Bước 4. Cảnh báo tồn thấp (1 phút)

**Tab 2** (`quanly`) → vào **Tổng quan**

**Nói:**

> "Sau khi xuất hàng, dashboard hiện cảnh báo các mặt hàng xuống dưới mức tồn tối thiểu.
> Mức tối thiểu đặt riêng cho từng sản phẩm. Quản lý cũng nhận được thông báo trên chuông.
> Ngoài ra hệ thống gửi email tổng hợp hàng tồn thấp vào 7 giờ sáng mỗi ngày."

**Làm:**

1. Chỉ vào ô cảnh báo "Có N mặt hàng đang ở mức tồn thấp"
2. Chỉ vào bảng **Hàng sắp hết** (cột Tồn / Tối thiểu, số tô màu cam)
3. Bấm **Xem danh sách tồn thấp** → trang Tồn kho với bộ lọc *Sắp hết*
4. Chỉ vào thanh địa chỉ

**Nói:**

> "Để ý đường dẫn có `?stockState=LOW`. Mọi bộ lọc của hệ thống đều lưu trên URL, nên bấm
> F5 không mất bộ lọc, và gửi đường dẫn cho đồng nghiệp thì họ thấy đúng dữ liệu đó."

---

## Bước 5. Kiểm kê kho (2 phút)

**Tab 2** (`quanly`) → **Kiểm kê kho**

**Làm:**

1. Mở đợt kiểm kê đang **Chờ duyệt** đã có sẵn trong dữ liệu demo (kho Đà Nẵng)
2. Chỉ vào các cột: Tồn hệ thống, Số đếm thực tế, Chênh lệch, Giá trị lệch

**Nói:**

> "Khi tạo đợt kiểm kê, hệ thống chụp lại số tồn tại thời điểm đó. Nhân viên đi đếm và
> nhập số thực tế - trên điện thoại có thể quét mã để nhảy nhanh tới đúng sản phẩm đang
> cầm trên tay. Hệ thống tính chênh lệch và giá trị chênh lệch theo giá vốn.
>
> Một chi tiết nghiệp vụ: nếu trong lúc kiểm kê có phiếu nhập/xuất được duyệt tại kho đó,
> hệ thống hiện cảnh báo kèm mã các phiếu đó - vì số tồn đã chụp không còn khớp thực tế."

3. Bấm **Duyệt kiểm kê** → xác nhận
4. Vào **Tồn kho** của kho Đà Nẵng → chỉ vào sản phẩm có chênh lệch đã được điều chỉnh
5. Mở **thẻ kho** của sản phẩm đó → chỉ vào dòng *Điều chỉnh kiểm kê*

**Nói:**

> "Tồn kho đã được điều chỉnh về số thực tế. Quan trọng là hệ thống không sửa âm thầm mà
> ghi một giao dịch loại Điều chỉnh kiểm kê - thẻ kho vẫn truy được nguyên nhân thay đổi."

---

## Bước 6. Gợi ý nhập hàng (2 phút) - **điểm nhấn nghiệp vụ**

**Tab 2** (`quanly`) → **Gợi ý nhập hàng**

**Nói:**

> "Đây là chức năng dự báo nhu cầu nhập hàng. Công thức được giải thích ngay trên giao
> diện:
>
> *Số lượng nên nhập = lượng xuất bình quân mỗi ngày × (thời gian chờ hàng + số ngày dự
> trữ) + tồn tối thiểu − tồn hiện tại*
>
> Ý nghĩa: lượng nhập phải đủ bán trong thời gian chờ hàng về, cộng thêm một khoảng dự trữ
> an toàn, đồng thời bù cho mức tồn tối thiểu mà doanh nghiệp muốn luôn giữ."

**Làm:**

1. Chỉ vào một dòng và đọc số liệu thật, ví dụ:
   - Tồn hiện tại 33, tối thiểu 30
   - Xuất bình quân 0,933/ngày (tổng 28 trong 30 ngày)
   - Số ngày còn đủ: 33 ÷ 0,933 = 35,4 ngày
   - **SL nên nhập: 0,933 × (7 + 14) + 30 − 33 = 16,6 → làm tròn lên 17**
2. Đổi khoảng thời gian sang *60 ngày gần nhất* → số liệu tính lại
3. Bấm biểu tượng **biểu đồ** ở một dòng

**Nói:**

> "Biểu đồ lượng xuất theo ngày giúp kiểm tra xem con số bình quân có đại diện không: nếu
> hàng chỉ bán dồn vào vài ngày cao điểm thì bình quân sẽ gây nhầm lẫn."

4. Chọn 2-3 dòng bằng ô tích → bấm **Tạo phiếu nhập từ gợi ý**

**Nói:**

> "Hệ thống tạo sẵn một phiếu nhập **nháp** với đúng các mặt hàng và số lượng gợi ý. Cố ý
> để ở trạng thái nháp vì gợi ý chỉ là ước lượng - người phụ trách cần chọn nhà cung cấp
> và kiểm tra lại đơn giá trước khi trình duyệt."

---

## Bước 7. Báo cáo và xuất file (2 phút)

**Tab 2** (`quanly`) → **Báo cáo**

**Làm:**

1. Tab *Nhập - xuất - tồn*: chọn khoảng thời gian 3 tháng → chỉ vào các cột
   Tồn đầu kỳ, Nhập, Xuất, Tồn cuối kỳ, Giá trị tồn

**Nói:**

> "Mọi số liệu báo cáo được tính từ **sổ giao dịch kho**, không lấy từ bảng tồn kho. Nhờ
> vậy báo cáo của bất kỳ kỳ nào trong quá khứ cũng chính xác, và luôn khớp với thẻ kho của
> từng sản phẩm.
>
> Cụ thể: tồn đầu kỳ = tổng mọi giao dịch trước ngày bắt đầu; tồn cuối kỳ = tồn đầu + nhập
> − xuất."

2. Bấm **Excel** → mở file vừa tải

**Nói:**

> "File Excel có tiêu đề, kỳ báo cáo, người xuất, thời điểm xuất. Số được ghi dưới dạng số
> thật kèm định dạng phân cách nghìn kiểu Việt Nam, nên mở lên vẫn cộng trừ và vẽ biểu đồ
> được."

3. Bấm **PDF** → mở file

**Nói:**

> "File PDF hiển thị đúng tiếng Việt có dấu. Để làm được điều này phải nhúng font Noto Sans
> vào file với mã hóa Unicode 2 byte - 14 font mặc định của thư viện PDF không có dấu tiếng
> Việt, nếu dùng sẽ ra 'Phi?u nh?p kho'."

4. Chuyển tab *Hàng tồn lâu* → chỉ vào các mặt hàng không xuất quá 90 ngày
5. Quay lại một phiếu nhập đã hoàn tất → bấm **In phiếu (PDF)**

**Nói:**

> "Phiếu in theo mẫu quen thuộc của doanh nghiệp Việt Nam: tiêu đề giữa trang, thông tin
> đối tác, bảng chi tiết, tổng tiền kèm **số tiền bằng chữ**, và khu vực ký tên cho người
> lập, người giao, người nhận, thủ kho."

---

## Bước 8. Quản trị viên: nhật ký và khóa tài khoản (2 phút)

**Tab 3 hoặc đăng xuất tab 2** → đăng nhập `admin` / `Admin@123`

**Nói:**

> "Tài khoản quản trị có thêm hai mục: Người dùng và Nhật ký hoạt động."

**Làm:**

1. Vào **Quản trị → Nhật ký hoạt động**
2. Lọc theo hành động *Duyệt* → chỉ vào các bản ghi vừa tạo trong buổi demo
3. Bấm biểu tượng **con mắt** ở một dòng Cập nhật

**Nói:**

> "Mỗi bản ghi có người thực hiện, thời điểm, địa chỉ IP, và **dữ liệu trước/sau khi thay
> đổi** dạng JSON. Đây là công cụ truy vết khi có nghi vấn: ai đã sửa số liệu này, lúc nào,
> từ máy nào. Bảng này chỉ ghi thêm, không sửa và không xóa."

4. Lọc hành động *Đăng nhập thất bại* → chỉ vào các bản ghi (nếu có)
5. Vào **Quản trị → Người dùng**
6. Bấm biểu tượng **khóa** ở một tài khoản → xác nhận

**Nói:**

> "Hệ thống **không xóa tài khoản**, chỉ khóa - để các phiếu cũ vẫn truy được người lập.
> Khi khóa, hệ thống thu hồi toàn bộ phiên đăng nhập nên người đó bị đăng xuất khỏi mọi
> thiết bị ngay.
>
> Ngoài ra có hai ràng buộc an toàn: không ai tự khóa chính mình, và hệ thống chặn khóa
> tài khoản quản trị cuối cùng - nếu không sẽ không còn ai vào quản trị được."

7. Mở khóa lại tài khoản đó

---

## Phần dự phòng: demo trên khung nhìn điện thoại

Nếu hội đồng hỏi về khả năng dùng trên điện thoại:

1. Nhấn **F12** → biểu tượng điện thoại (Toggle device toolbar) → chọn *iPhone SE* hoặc
   *Pixel 7*
2. Mở trang **Lập phiếu nhập**: menu trái tự ẩn, bảng cuộn ngang, nút Quét mã vẫn to và dễ bấm
3. Mở **Kiểm kê** → trang nhập số đếm dùng được bằng một tay
4. Bấm nút **chuyển chế độ tối** ở thanh tiêu đề → giao diện chuyển sang nền tối, lựa chọn
   được ghi nhớ cho lần sau

---

## Các câu hỏi hội đồng hay hỏi và gợi ý trả lời

**1. Làm sao bảo đảm hai người xuất cùng lúc không làm tồn kho âm?**

> Mọi thay đổi tồn đi qua một service duy nhất. Trước khi sửa, dòng tồn được khóa bằng
> `SELECT ... FOR UPDATE`, nên luồng thứ hai phải chờ luồng đầu commit rồi mới đọc được số
> tồn **đã cập nhật** và phát hiện thiếu hàng. Em có integration test chạy hai luồng song
> song để chứng minh: chỉ một phiếu thành công.

**2. Nếu nhiều dòng hàng thì khóa có bị deadlock không?**

> Có nguy cơ nếu hai phiếu khóa theo thứ tự khác nhau. Hệ thống chống việc này bằng cách
> luôn sắp xếp các dòng theo `product_id` tăng dần trước khi khóa, nên mọi giao dịch đều
> khóa theo cùng một thứ tự.

**3. Tại sao tin được số liệu báo cáo?**

> Vì hệ thống có một bất biến được kiểm tra tự động: tồn kho của mỗi cặp (sản phẩm, kho)
> luôn bằng tổng các giao dịch trong sổ kho. Em có cả test tự động và truy vấn SQL đối
> chiếu trong `docs/TRUY_VAN_KIEM_TRA.sql`. Trên dữ liệu demo gồm khoảng 330 phiếu và hơn 1.700
> giao dịch, truy vấn này trả về 0 dòng lệch.

**4. Nhân viên có thể gọi API trực tiếp để xem giá vốn không?**

> Không. Việc lược bỏ giá vốn làm ở **backend**, trong tầng service khi dựng DTO - không
> phải chỉ ẩn cột trên giao diện. Em có thể mở Swagger và gọi thử bằng token của nhân viên
> để hội đồng thấy trường `avgCost` trả về `null`.

**5. Nếu máy chủ mail lỗi thì phiếu có duyệt được không?**

> Được. Email gửi bất đồng bộ ở luồng nền và mọi lỗi SMTP chỉ được ghi log, không làm
> rollback giao dịch nghiệp vụ. Thông báo trong web vẫn hoạt động bình thường vì nó lưu
> trong cơ sở dữ liệu.

**6. Hệ thống chịu được bao nhiêu người dùng?**

> Mục tiêu đặt ra là khoảng 20 người dùng đồng thời. Các biện pháp đã làm: phân trang phía
> máy chủ cho mọi danh sách, chỉ mục trên các cột lọc/tìm kiếm, dùng `JOIN FETCH` để tránh
> lỗi N+1, và dùng projection cho báo cáo thay vì nạp cả entity.

**7. Phiếu đã duyệt mà phát hiện sai thì sửa thế nào?**

> Không sửa được - đó là nguyên tắc. Phải **hủy phiếu kèm lý do**, hệ thống ghi giao dịch
> đảo ngược trong sổ kho rồi lập phiếu mới. Cách này giữ được dấu vết là "đã từng nhập, sau
> đó bị hủy vì lý do gì". Riêng hủy phiếu nhập, nếu hàng đã xuất đi và tồn không còn đủ để
> trừ lại thì hệ thống chặn.
