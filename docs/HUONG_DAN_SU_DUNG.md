# Hướng dẫn sử dụng SmartStock

Tài liệu này hướng dẫn **người dùng cuối** (nhân viên kho, quản lý kho, quản trị hệ thống) sử
dụng phần mềm. Không cần kiến thức kỹ thuật.

Ảnh trong tài liệu được chụp tự động từ dữ liệu demo bằng script
[`screenshots/capture.ts`](screenshots/capture.ts), nên luôn khớp với phiên bản phần mềm hiện
tại. Chi tiết: [screenshots/README.md](screenshots/README.md).

---

## Mục lục

1. [Trước khi bắt đầu](#1-trước-khi-bắt-đầu)
2. [Đăng nhập và tài khoản](#2-đăng-nhập-và-tài-khoản)
3. [Màn hình chung của mọi vai trò](#3-màn-hình-chung-của-mọi-vai-trò)
4. [Hướng dẫn cho NHÂN VIÊN KHO (STAFF)](#4-hướng-dẫn-cho-nhân-viên-kho-staff)
5. [Hướng dẫn cho QUẢN LÝ KHO (MANAGER)](#5-hướng-dẫn-cho-quản-lý-kho-manager)
6. [Hướng dẫn cho QUẢN TRỊ HỆ THỐNG (ADMIN)](#6-hướng-dẫn-cho-quản-trị-hệ-thống-admin)
7. [Dùng trên điện thoại](#7-dùng-trên-điện-thoại)
8. [Thông báo lỗi thường gặp và cách xử lý](#8-thông-báo-lỗi-thường-gặp-và-cách-xử-lý)
9. [Câu hỏi thường gặp](#9-câu-hỏi-thường-gặp)

---

## 1. Trước khi bắt đầu

### Ai làm được việc gì

| Việc | Nhân viên kho | Quản lý kho | Quản trị hệ thống |
|---|:---:|:---:|:---:|
| Xem tồn kho, thẻ kho | ✅ | ✅ | ✅ |
| Lập phiếu nhập / xuất | ✅ | ✅ | ✅ |
| **Duyệt** phiếu | ❌ | ✅ | ✅ |
| Hủy phiếu đã hoàn tất | ❌ | ✅ | ✅ |
| **Xem giá vốn, giá trị tồn** | ❌ | ✅ | ✅ |
| Quản lý sản phẩm, danh mục | ❌ | ✅ | ✅ |
| Xem báo cáo, gợi ý nhập hàng | ❌ | ✅ | ✅ |
| Kiểm kê: đếm hàng | ✅ | ✅ | ✅ |
| Kiểm kê: duyệt kết quả | ❌ | ✅ | ✅ |
| Quản lý người dùng, kho | ❌ | ❌ | ✅ |
| Xem nhật ký hoạt động | ❌ | ❌ | ✅ |
| Cấu hình hệ thống | ❌ | ❌ | ✅ |

Ngoài vai trò, mỗi người còn được **gán kho**. Một quản lý chỉ phụ trách kho Hà Nội thì không
xem được dữ liệu kho TP. Hồ Chí Minh, dù vai trò là quản lý.

### Hai khái niệm cần hiểu trước

**Phiếu phải được DUYỆT thì tồn kho mới thay đổi.** Lập phiếu xong chưa có gì xảy ra với kho.
Chỉ khi quản lý bấm Duyệt thì số tồn mới cộng vào (phiếu nhập) hoặc trừ ra (phiếu xuất).

**Phiếu đã hoàn tất không sửa được.** Nếu phát hiện sai, phải **hủy kèm lý do**. Hệ thống tự
ghi một giao dịch ngược lại để trả tồn kho về như cũ, nhưng vẫn giữ nguyên phiếu sai và lý do
hủy để sau này truy lại được. Đây là nguyên tắc kế toán kho, không phải hạn chế của phần mềm.

---

## 2. Đăng nhập và tài khoản

![Màn hình đăng nhập](screenshots/img/01-dang-nhap.png)

Nhập tên đăng nhập và mật khẩu do quản trị viên cấp.

**Lần đầu đăng nhập**, hệ thống buộc đổi mật khẩu. Mật khẩu mới phải có:
ít nhất 8 ký tự, có chữ thường, chữ in hoa và chữ số.

### Quên mật khẩu

1. Bấm **Quên mật khẩu?** ở màn hình đăng nhập.
2. Nhập email đã đăng ký, bấm Gửi.
3. Mở hộp thư, bấm đường dẫn trong email (có hiệu lực 30 phút, dùng được một lần).
4. Đặt mật khẩu mới.

Nếu không nhận được email: kiểm tra thư rác, hoặc liên hệ quản trị viên để đặt lại trực tiếp.

### Đổi mật khẩu khi đang dùng

Bấm tên mình ở góc trên phải → **Đổi mật khẩu**.

![Hồ sơ cá nhân](screenshots/img/24-ho-so-ca-nhan.png)

Ở trang Hồ sơ cá nhân có thể sửa họ tên, số điện thoại và ảnh đại diện. **Không tự đổi được
vai trò và kho được gán** — việc đó thuộc quản trị viên.

### Hệ thống tự đăng xuất khi nào

Phiên làm việc tự gia hạn trong lúc đang dùng. Nếu để máy không thao tác quá lâu hoặc đăng nhập
ở máy khác, hệ thống sẽ đưa về màn hình đăng nhập. Đây là biện pháp an toàn, không phải lỗi.

---

## 3. Màn hình chung của mọi vai trò

### Thanh trên cùng

| Thành phần | Công dụng |
|---|---|
| Nút ba gạch | Thu gọn / mở rộng menu bên trái, lấy thêm chỗ cho bảng dữ liệu |
| **Bộ chọn kho** | Chọn kho đang làm việc. Chọn "Tất cả kho" để xem số liệu gộp. Mọi trang đều bám theo lựa chọn này |
| Biểu tượng mặt trăng / mặt trời | Chuyển giao diện sáng ↔ tối |
| Chuông | Thông báo. Số đỏ là số thông báo chưa đọc, **tự nhảy không cần tải lại trang** |
| Tên người dùng | Hồ sơ cá nhân, đổi mật khẩu, đăng xuất |

### Tổng quan (Dashboard)

![Màn hình Tổng quan](screenshots/img/02-dashboard.png)

Bốn ô số liệu ở trên: tổng số mặt hàng, tổng giá trị tồn, số phiếu trong tháng, số phiếu chờ
duyệt. Dải màu vàng cảnh báo số mặt hàng đang ở mức tồn thấp, bấm vào là tới ngay danh sách đó.

Hai biểu đồ: xu hướng nhập – xuất 30 ngày gần nhất, và top 10 sản phẩm xuất nhiều nhất.

> Nhân viên kho thấy màn hình này **không có** các số liệu tiền (tổng giá trị tồn).

### Tồn kho

![Tra cứu tồn kho](screenshots/img/03-ton-kho.png)

- Ô tìm kiếm nhận **mã SKU, tên sản phẩm hoặc mã vạch**. Có thể dùng máy quét mã vạch USB: đặt
  con trỏ vào ô này rồi quét.
- Bộ lọc tình trạng: Tất cả / Còn hàng / Sắp hết / Hết hàng.
- Cột **Tồn kho** hiển thị số tồn và mức tối thiểu ngay dưới.
- Biểu tượng ở cột cuối mở **thẻ kho** của sản phẩm đó.

Lọc "Sắp hết" để biết cần nhập gì:

![Lọc hàng sắp hết](screenshots/img/04-ton-kho-sap-het.png)

### Thẻ kho — xem lịch sử một mặt hàng

![Thẻ kho](screenshots/img/05-the-kho.png)

Chọn sản phẩm, kho và khoảng thời gian. Bảng hiện từng lần tồn thay đổi: ngày, loại giao dịch,
mã phiếu, số lượng tăng/giảm và **tồn sau giao dịch**.

Đây là nơi trả lời câu hỏi "vì sao tồn mặt hàng này lại là con số đó". Mỗi dòng đều có mã phiếu,
bấm vào xem được phiếu gốc.

> Số tồn cuối kỳ luôn bằng tồn đầu kỳ cộng tổng phát sinh. Nếu thấy lệch, đó là lỗi cần báo
> ngay cho quản trị viên.

---

## 4. Hướng dẫn cho NHÂN VIÊN KHO (STAFF)

Nhân viên kho làm ba việc chính: **lập phiếu nhập**, **lập phiếu xuất**, **đếm hàng khi kiểm kê**.

![Giao diện của nhân viên kho](screenshots/img/staff-ton-kho-khong-co-gia-von.png)

So với ảnh ở mục 3, menu của nhân viên kho ngắn hơn và bảng tồn kho **không có cột Giá vốn**.
Đây là thiết kế có chủ ý: giá vốn là thông tin nhạy cảm.

### 4.1. Lập phiếu nhập kho

Vào **Phiếu nhập kho** → bấm **Lập phiếu nhập**.

![Lập phiếu nhập](screenshots/img/11-phieu-nhap-lap-moi.png)

**Bước 1 — Thông tin chung**

| Trường | Ghi chú |
|---|---|
| Kho | Mặc định theo kho đang chọn ở thanh trên |
| Loại phiếu | **Nhập mua** (bắt buộc chọn nhà cung cấp) / **Khách trả lại** (bắt buộc chọn khách hàng) / **Nhập khác** (bắt buộc ghi lý do) |
| Ngày chứng từ | Mặc định hôm nay |
| Nhà cung cấp / Khách hàng | Theo loại phiếu |
| Ghi chú | Tùy chọn |

**Bước 2 — Thêm dòng hàng**

Ba cách thêm:

1. Gõ vào ô chọn sản phẩm (tìm theo mã SKU hoặc tên).
2. Bấm nút **quét mã** để dùng camera điện thoại.
3. Đặt con trỏ vào ô sản phẩm rồi dùng máy quét mã vạch USB.

Mỗi dòng nhập **số lượng** và **đơn giá**. Hệ thống tự tính thành tiền và tổng cộng.

**Bước 3 — Lưu**

| Nút | Kết quả |
|---|---|
| **Lưu nháp** | Lưu lại để sửa tiếp sau. Chưa ai nhận được thông báo |
| **Lưu và gửi duyệt** | Chuyển sang Chờ duyệt, quản lý nhận thông báo ngay |

Hệ thống tự sinh mã phiếu dạng `PN-20261101-001`. Không tự nhập mã.

### 4.2. Lập phiếu xuất kho

Vào **Phiếu xuất kho** → **Lập phiếu xuất**.

![Lập phiếu xuất](screenshots/img/14-phieu-xuat-lap-moi.png)

Khác phiếu nhập ở hai điểm:

- **Không nhập đơn giá.** Hệ thống tự dùng giá vốn bình quân tại thời điểm duyệt.
- Khi chọn sản phẩm, hệ thống **hiện ngay số tồn khả dụng** bên cạnh để biết có đủ hàng không.

Loại phiếu xuất: Xuất bán (chọn khách hàng) / Trả nhà cung cấp (chọn NCC) / Xuất dùng nội bộ /
Xuất hủy (hai loại sau bắt buộc ghi lý do).

> **Lưu nháp thì vượt tồn vẫn lưu được**, vì phiếu nháp chưa đụng tới kho. Nhưng khi bấm
> **Gửi duyệt**, nếu không đủ hàng hệ thống sẽ chặn và liệt kê rõ: mặt hàng nào, cần bao nhiêu,
> còn bao nhiêu.

### 4.3. Theo dõi phiếu của mình

![Danh sách phiếu nhập](screenshots/img/10-phieu-nhap-danh-sach.png)

Màu của trạng thái cho biết phải làm gì:

| Trạng thái | Nghĩa là | Việc cần làm |
|---|---|---|
| **Nháp** | Mới lưu, chưa ai duyệt | Sửa tiếp hoặc gửi duyệt |
| **Chờ duyệt** | Đã gửi, đang đợi quản lý | Chờ. Không sửa được |
| **Hoàn tất** | Đã duyệt, tồn kho đã thay đổi | Xong. Có thể in phiếu |
| **Bị từ chối** | Quản lý trả lại | Mở phiếu xem lý do, sửa rồi gửi lại |
| **Đã hủy** | Đã hủy sau khi hoàn tất | Lập phiếu mới nếu cần |

Mở một phiếu để xem chi tiết:

![Chi tiết phiếu nhập](screenshots/img/12-phieu-nhap-chi-tiet.png)

Trang chi tiết hiển thị đầy đủ dòng hàng, trạng thái, người lập, người duyệt và thời điểm
duyệt. Nút **In phiếu** xuất ra PDF có số tiền bằng chữ và chỗ ký của ba bên.

### 4.4. Đếm hàng khi kiểm kê

Quản lý tạo đợt kiểm kê, nhân viên vào đếm.

Vào **Kiểm kê kho** → mở đợt đang mở → nhập số **thực tế đếm được** cho từng mặt hàng.

- Có thể **quét mã vạch** để nhảy thẳng tới đúng dòng, không phải cuộn tìm.
- Hệ thống tự tính chênh lệch = thực tế − hệ thống, hiện ngay bên cạnh.
- Bấm **Lưu số đếm** nhiều lần được. Đếm tới đâu lưu tới đó, không sợ mất.
- Chỉ bấm **Gửi duyệt** khi đã đếm **đủ mọi mặt hàng**. Hệ thống chặn nếu còn bỏ trống, vì ô
  trống sẽ bị hiểu là 0 và điều chỉnh sai cả kho.

---

## 5. Hướng dẫn cho QUẢN LÝ KHO (MANAGER)

Quản lý làm mọi việc của nhân viên, cộng thêm: **duyệt phiếu**, **quản lý danh mục**, **xem báo
cáo và giá vốn**.

### 5.1. Duyệt phiếu — việc quan trọng nhất

Khi có phiếu chờ duyệt, chuông thông báo nhảy số và có email gửi tới.

1. Bấm chuông hoặc vào **Phiếu nhập kho** / **Phiếu xuất kho**, lọc trạng thái **Chờ duyệt**.
2. Mở phiếu, kiểm tra: đúng kho chưa, đúng đối tác chưa, số lượng và đơn giá có hợp lý không.
3. Bấm **Duyệt** hoặc **Từ chối**.

**Khi bấm Duyệt**, trong cùng một thao tác hệ thống:
- Cập nhật tồn kho và giá vốn bình quân;
- Ghi một dòng vào sổ giao dịch;
- Chuyển phiếu sang Hoàn tất và lưu tên người duyệt;
- Gửi thông báo cho người lập.

Nếu có bất kỳ lỗi nào, **toàn bộ bị hủy bỏ** — không có chuyện tồn kho thay đổi một nửa.

**Khi Từ chối**, bắt buộc ghi lý do. Nhân viên thấy lý do này và sửa phiếu gửi lại.

### 5.2. Hủy phiếu đã hoàn tất

Dùng khi phát hiện sai sau lúc duyệt. Mở phiếu → **Hủy phiếu** → ghi lý do.

Hệ thống ghi một giao dịch ngược lại để trả tồn về như trước, nhưng **giữ nguyên phiếu cũ và
giao dịch cũ**. Vào thẻ kho sẽ thấy cả hai dòng. Đây là cách làm đúng của kế toán kho: không
xóa dấu vết, chỉ ghi thêm bút toán điều chỉnh.

### 5.3. Quản lý sản phẩm và danh mục

![Danh sách sản phẩm](screenshots/img/06-san-pham.png)

**Thêm sản phẩm mới:**

![Form thêm sản phẩm](screenshots/img/07-san-pham-them-moi.png)

| Trường | Lưu ý |
|---|---|
| Mã SKU | Duy nhất, không đổi được sau khi tạo |
| Mã vạch | 8–14 chữ số, để trống cũng được |
| Loại hàng, ĐVT | Phải tạo trước ở menu Danh mục |
| Giá nhập, giá bán | Chỉ là giá tham khảo. **Giá vốn thật do hệ thống tự tính** từ các phiếu nhập |
| **Mức tồn tối thiểu** | Dưới mức này hệ thống cảnh báo. Đặt số hợp lý thì cảnh báo mới có ích |
| Ảnh | Tùy chọn |

Khi ngừng kinh doanh một mặt hàng: đổi trạng thái sang **Ngừng kinh doanh** thay vì xóa. Mặt
hàng đó không chọn được khi lập phiếu mới nhưng vẫn giữ nguyên tồn kho và lịch sử.

Các danh mục khác (loại hàng, đơn vị tính, nhà cung cấp, khách hàng) làm tương tự:

![Loại hàng](screenshots/img/08-loai-hang.png)

![Nhà cung cấp](screenshots/img/09-nha-cung-cap.png)

### 5.4. Tạo và duyệt đợt kiểm kê

**Tạo đợt:** vào **Kiểm kê kho** → **Tạo đợt kiểm kê** → chọn kho, ngày, và phạm vi (toàn bộ
kho hoặc chỉ một loại hàng).

![Danh sách đợt kiểm kê](screenshots/img/15-kiem-ke-danh-sach.png)

Hệ thống chụp lại số tồn hiện tại của từng mặt hàng làm mốc so sánh.

> Mỗi kho chỉ được có **một** đợt kiểm kê chưa hoàn tất tại một thời điểm.

**Duyệt đợt:** sau khi nhân viên đếm xong và gửi duyệt, mở đợt để xem danh sách chênh lệch và
tổng giá trị chênh lệch. Kiểm tra các dòng lệch nhiều trước khi duyệt.

Khi duyệt, hệ thống đặt tồn kho bằng đúng số thực tế đếm được và ghi giao dịch điều chỉnh cho
phần lệch. **Giá vốn không đổi** — hàng vẫn là hàng cũ, chỉ số lượng được sửa cho khớp thực tế.

### 5.5. Gợi ý nhập hàng

![Gợi ý nhập hàng](screenshots/img/16-goi-y-nhap-hang.png)

Trang này trả lời câu hỏi "tuần này nên nhập gì, bao nhiêu". Công thức ghi ngay trên màn hình:

```
SL nên nhập = xuất BQ/ngày × (số ngày chờ hàng + số ngày dự trữ) + tồn tối thiểu − tồn hiện tại
```

Trong đó *xuất BQ/ngày* = tổng lượng xuất trong 30 ngày gần nhất chia cho 30.

Cột **Số ngày còn đủ** cho biết với tốc độ bán hiện tại thì còn bán được bao nhiêu ngày nữa.
Danh sách sắp xếp theo cột này tăng dần, nên **mặt hàng nguy cấp nhất nằm trên cùng**.

Hai tham số (số ngày chờ hàng, số ngày dự trữ) sửa được ở **Quản trị → Cấu hình hệ thống**.

Chọn các dòng muốn nhập rồi bấm **Tạo phiếu nhập từ gợi ý** để chuyển thẳng sang màn hình lập
phiếu với các dòng hàng đã điền sẵn. Biểu tượng biểu đồ ở cột cuối xem xu hướng nhập–xuất của
riêng mặt hàng đó.

### 5.6. Báo cáo

![Trang báo cáo](screenshots/img/17-bao-cao.png)

| Báo cáo | Dùng để |
|---|---|
| **Nhập – xuất – tồn** | Báo cáo chuẩn theo kỳ: tồn đầu kỳ, nhập trong kỳ, xuất trong kỳ, tồn cuối kỳ |
| **Hàng chậm luân chuyển** | Tìm hàng tồn lâu không bán được, đang chiếm vốn và chỗ chứa |

Mỗi báo cáo đều có nút **Xuất Excel** và **Xuất PDF**. File xuất ra hiển thị đúng tiếng Việt có
dấu, dùng nộp trực tiếp được.

### 5.7. In tem mã vạch

![In tem mã vạch](screenshots/img/18-in-ma-vach.png)

Chọn các sản phẩm, chọn khổ tem và số lượng tem mỗi sản phẩm, rồi in. Tem gồm mã vạch, mã SKU
và tên sản phẩm — dán lên kệ hoặc lên thùng hàng để quét nhanh khi nhập/xuất/kiểm kê.

---

## 6. Hướng dẫn cho QUẢN TRỊ HỆ THỐNG (ADMIN)

Quản trị viên làm mọi việc của quản lý, trên **tất cả các kho**, cộng thêm bốn nhóm việc sau.

### 6.1. Quản lý người dùng

![Quản lý người dùng](screenshots/img/19-nguoi-dung.png)

**Tạo tài khoản mới:** nhập tên đăng nhập, email, họ tên, chọn **vai trò** và **các kho được
gán**, đặt mật khẩu ban đầu. Nên bật "Buộc đổi mật khẩu khi đăng nhập lần đầu" để quản trị viên
không cần biết mật khẩu lâu dài của người khác.

> **Gán kho là việc quan trọng nhất ở đây.** Người dùng chỉ thấy dữ liệu của kho được gán.
> Quên gán kho thì họ đăng nhập được nhưng không thấy gì.

**Khi một người nghỉ việc:** bấm **Khóa tài khoản**, không có chức năng xóa. Lý do: các phiếu
người đó đã lập vẫn phải biết ai lập. Tài khoản bị khóa không đăng nhập được nữa.

**Khi ai đó quên mật khẩu và không vào được email:** bấm **Đặt lại mật khẩu** để cấp mật khẩu
mới trực tiếp.

### 6.2. Quản lý kho / chi nhánh

![Kho và chi nhánh](screenshots/img/20-kho-chi-nhanh.png)

Thêm kho mới khi mở chi nhánh. Mỗi kho có mã, tên, địa chỉ, điện thoại và người phụ trách.

Kho đã phát sinh giao dịch thì không xóa được — chỉ **ngừng hoạt động**. Kho ngừng hoạt động
không chọn được khi lập phiếu mới nhưng vẫn tra cứu được dữ liệu lịch sử.

### 6.3. Nhật ký hoạt động

![Nhật ký hoạt động](screenshots/img/21-nhat-ky-hoat-dong.png)

Ghi lại các thao tác quan trọng: ai đăng nhập, ai tạo/sửa/duyệt/hủy phiếu, ai sửa danh mục, ai
thay đổi người dùng — kèm thời điểm và địa chỉ IP.

Dùng khi cần trả lời "ai đã làm việc này" hoặc "tại sao số liệu thay đổi". Lọc được theo người
dùng, loại thao tác và khoảng thời gian.

### 6.4. Cấu hình hệ thống

![Cấu hình hệ thống](screenshots/img/22-cau-hinh.png)

| Nhóm cấu hình | Ảnh hưởng tới |
|---|---|
| Thông tin đơn vị (tên, địa chỉ, mã số thuế) | Phần đầu của phiếu in và file xuất ra |
| Số ngày chờ hàng, số ngày dự trữ an toàn | Kết quả ở trang **Gợi ý nhập hàng** |
| Email cảnh báo tồn thấp | Bật/tắt email tự động gửi lúc 07:00 hằng ngày |

Sau khi sửa, kết quả có hiệu lực ngay, không cần khởi động lại.

---

## 7. Dùng trên điện thoại

![Giao diện trên điện thoại](screenshots/img/25-dien-thoai-ton-kho.png)

Toàn bộ phần mềm dùng được trên trình duyệt điện thoại. Menu thu vào nút ba gạch, các bảng
cuộn ngang được.

Hai việc thực sự tiện khi làm trên điện thoại:

- **Đếm kiểm kê:** cầm điện thoại đi theo kệ, quét mã vạch trên bao bì, nhập số đếm ngay tại
  chỗ. Không phải ghi giấy rồi về nhập lại.
- **Tra cứu nhanh:** khách hỏi còn hàng không, quét mã là biết ngay.

Lần đầu dùng camera, trình duyệt sẽ hỏi quyền truy cập camera — chọn **Cho phép**. Camera chỉ
dùng để đọc mã vạch, ảnh không được lưu và không gửi đi đâu.

> Camera chỉ hoạt động trên kết nối **HTTPS** (hoặc `localhost`). Đây là quy định của trình
> duyệt, không phải hạn chế của phần mềm.

### Thông báo trực tiếp

![Thông báo](screenshots/img/23-thong-bao.png)

Chuông thông báo **tự nhảy số** khi có phiếu mới cần duyệt hoặc phiếu của mình được duyệt,
không cần tải lại trang. Trang Thông báo xem lại toàn bộ lịch sử và đánh dấu đã đọc.

---

## 8. Thông báo lỗi thường gặp và cách xử lý

| Thông báo | Nguyên nhân | Cách xử lý |
|---|---|---|
| "Không đủ tồn kho để xuất: ... cần X nhưng chỉ còn Y" | Số lượng xuất vượt tồn thực tế | Giảm số lượng, hoặc nhập thêm hàng rồi duyệt lại. Đây là bảo vệ đúng, không phải lỗi |
| "Phiếu đã hoàn tất không sửa được" | Đang cố sửa phiếu đã duyệt | Hủy phiếu kèm lý do rồi lập phiếu mới |
| "Chỉ duyệt được phiếu đang ở trạng thái Chờ duyệt" | Phiếu đang ở Nháp hoặc đã xử lý rồi | Kiểm tra lại trạng thái. Nếu đang Nháp thì gửi duyệt trước |
| "Bạn không có quyền truy cập kho này" | Kho chưa được gán cho tài khoản | Nhờ quản trị viên gán kho |
| "Còn N mặt hàng chưa nhập số thực tế" | Gửi duyệt kiểm kê khi chưa đếm hết | Đếm nốt. Ô trống bị hiểu là 0 nên hệ thống không cho bỏ qua |
| "Kho này đang có một đợt kiểm kê chưa hoàn tất" | Còn đợt cũ đang mở | Hoàn tất hoặc hủy đợt cũ trước |
| "Mã ... đã tồn tại" | Trùng mã SKU / mã kho / mã danh mục | Đổi sang mã khác |
| "Phiên đã hết hạn, vui lòng đăng nhập lại" | Không thao tác quá lâu | Đăng nhập lại. Dữ liệu đang nhập dở có thể mất, nên lưu nháp thường xuyên |
| "Loại hàng đang có sản phẩm, không xóa được" | Ràng buộc dữ liệu | Chuyển sản phẩm sang loại khác trước, hoặc giữ nguyên |

---

## 9. Câu hỏi thường gặp

**Tôi lập phiếu nhập rồi mà sao tồn kho chưa tăng?**
Phiếu phải được **duyệt** thì tồn mới thay đổi. Kiểm tra trạng thái phiếu: nếu đang "Chờ duyệt"
thì phải đợi quản lý.

**Tôi sửa giá nhập của sản phẩm rồi mà giá vốn không đổi?**
Đúng như thiết kế. "Giá nhập" trong danh mục chỉ là giá tham khảo khi lập phiếu. **Giá vốn thật
do hệ thống tự tính** theo bình quân gia quyền từ các phiếu nhập đã duyệt. Nó chỉ thay đổi khi
có phiếu nhập mới được duyệt.

**Hai người cùng duyệt hai phiếu xuất cùng một mặt hàng thì sao?**
Hệ thống xử lý lần lượt. Người duyệt sau đọc được số tồn đã cập nhật, nên nếu không còn đủ hàng
sẽ bị chặn. Tồn kho **không bao giờ bị âm**.

**Vì sao tôi không thấy cột giá vốn?**
Vì tài khoản của bạn là vai trò Nhân viên kho. Đây là chủ ý, không phải lỗi hiển thị.

**Số liệu trên báo cáo có khớp với thẻ kho không?**
Có. Cả hai cùng lấy từ một nguồn duy nhất là sổ giao dịch kho, nên luôn khớp nhau.

**Tôi lỡ duyệt nhầm một phiếu, làm sao sửa?**
Mở phiếu → **Hủy phiếu** → ghi lý do. Tồn kho được trả về như trước. Phiếu sai và lý do hủy vẫn
được lưu để truy vết, đó là điều bình thường và đúng nguyên tắc.

**Phần mềm có chạy được khi mất mạng không?**
Không. Đây là ứng dụng web, cần kết nối tới máy chủ. Khi đếm kiểm kê ở khu vực sóng yếu, nên
bấm **Lưu số đếm** thường xuyên thay vì đếm hết rồi mới lưu một lần.

---

## Liên kết khác

- Kịch bản demo 8 bước: [KICH_BAN_DEMO.md](KICH_BAN_DEMO.md)
- Đặc tả use case: [DAC_TA_USE_CASE.md](DAC_TA_USE_CASE.md)
- Danh sách test case: [TEST_CASES.md](TEST_CASES.md)
- Cài đặt và triển khai: [../README.md](../README.md)
