# Giai đoạn 7 — Các chức năng mở rộng

---

## 1. Mục tiêu của giai đoạn

Những chức năng không thuộc nhóm bắt buộc nhưng làm phần mềm thật sự dùng được trong kho:

- Kiểm kê kho.
- Quét mã vạch bằng camera điện thoại và bằng máy quét USB.
- In tem mã vạch.
- Gợi ý nhập hàng (giao diện; công thức đã làm ở giai đoạn 6).
- Giao diện tối.
- Rà soát hiển thị trên màn hình nhỏ.

Tiêu chí hoàn thành: chạy trọn kịch bản demo trên khung nhìn điện thoại giả lập.

---

## 2. Các file chính và vai trò

| File | Vai trò |
|---|---|
| `stocktake/Stocktake.java`, `StocktakeItem.java` | Đợt kiểm kê và từng dòng đếm |
| `stocktake/StocktakeService.java` | Tạo đợt, lưu số đếm, gửi duyệt, duyệt |
| `stocktake/StocktakeController.java` | API kiểm kê |
| `report/ReplenishmentService.java` | Công thức gợi ý nhập hàng |
| `components/BarcodeScanner.tsx` | Quét mã: hai tab — camera và máy quét USB |
| `pages/StocktakeDetailPage.tsx` | Màn hình đếm hàng |
| `pages/BarcodeLabelPage.tsx` | In tem mã vạch |
| `pages/ReplenishmentPage.tsx` | Trang gợi ý nhập hàng |
| `contexts/ThemeContext.tsx` | Chuyển giao diện sáng / tối |

---

## 3. Kiểm kê — khác gì phiếu nhập/xuất

Kiểm kê giống phiếu nhập/xuất ở chỗ có luồng duyệt, nhưng khác ở bản chất: nó **không nói tồn
tăng hay giảm bao nhiêu**, mà nói **tồn thực tế là bao nhiêu**. Hệ thống tự tính phần lệch.

### Luồng xử lý

```
Quản lý tạo đợt kiểm kê (chọn kho, ngày, phạm vi)
   |
   v  StocktakeService.create()
1. Kiểm tra kho chưa có đợt nào đang dở
2. CHỤP LẠI tồn hệ thống và giá vốn của từng sản phẩm tại thời điểm này
3. Tạo một dòng cho mỗi sản phẩm, actual_quantity để TRỐNG
   |
   v  Nhân viên đi đếm (có thể nhiều lượt, nhiều ngày)
4. PUT /api/stocktakes/{id}/count  — lưu số đếm, gọi được nhiều lần
   |
   v  Gửi duyệt
5. CHẶN nếu còn mặt hàng chưa nhập số thực tế
   |
   v  Quản lý duyệt
6. Trong MỘT giao dịch:
   - Lọc các dòng CÓ chênh lệch (dòng khớp thì bỏ qua, không ghi gì)
   - Khóa dòng tồn theo product_id tăng dần
   - Đặt tồn = số thực tế
   - Ghi giao dịch ADJUSTMENT với lượng bằng đúng phần lệch
   - Đợt -> COMPLETED
```

### Bốn quyết định thiết kế và lý do

**Chụp lại tồn lúc tạo đợt, không đọc lại lúc duyệt.**
Nếu đọc lại lúc duyệt, phần chênh lệch sẽ lẫn cả các phiếu nhập/xuất phát sinh trong lúc đang
đếm — không còn phản ánh đúng việc kiểm kê. Chụp lại giữ đúng mốc so sánh. Bù lại, nếu có phiếu
hoàn tất sau thời điểm tạo đợt, hệ thống **cảnh báo kèm mã phiếu** để người duyệt tự quyết.

**Bắt buộc đếm đủ mọi mặt hàng mới cho gửi duyệt.**
Ô trống và số 0 là hai chuyện khác nhau: "chưa đếm" và "đếm được 0". Nếu cho gửi duyệt khi còn
trống, hệ thống buộc phải chọn một trong hai cách hiểu, và cách nào cũng có lúc sai nghiêm
trọng — hiểu là 0 thì điều chỉnh mất sạch hàng chưa đếm.

**Chỉ ghi giao dịch cho dòng CÓ chênh lệch.**
Một đợt kiểm kê 150 mặt hàng thường chỉ lệch vài mặt hàng. Ghi cả 150 dòng giao dịch với lượng
bằng 0 sẽ làm thẻ kho ngập dòng vô nghĩa, che mất các biến động thật.

**Giá vốn không đổi khi điều chỉnh.**
Kiểm kê chỉ sửa số lượng cho khớp thực tế. Hàng vẫn là hàng cũ, đã mua với giá cũ, nên giá vốn
giữ nguyên. Đây cũng là lý do `applyStocktakeAdjustment` tách riêng khỏi `applyReceipt` — nếu
dùng chung, công thức bình quân gia quyền sẽ làm đổi giá vốn một cách vô lý.

---

## 4. Quét mã vạch — hai cách cho hai tình huống

Component `BarcodeScanner.tsx` có hai tab, vì thực tế trong kho có hai hoàn cảnh khác nhau:

### Tab 1 — Camera điện thoại (thư viện `html5-qrcode`)

Dùng khi nhân viên đi lại trong kho, cầm điện thoại.

```
Bấm nút quét -> trình duyệt xin quyền camera -> mở luồng video
   -> html5-qrcode đọc từng khung hình, giải mã mã vạch
   -> có kết quả: gọi GET /api/products/by-barcode?code=...
   -> tìm thấy: thêm dòng hàng (hoặc nhảy tới đúng dòng khi kiểm kê)
   -> không thấy: báo "Không tìm thấy sản phẩm với mã này"
```

Ba điểm phải xử lý:

| Vấn đề | Cách xử lý |
|---|---|
| Camera **chỉ chạy trên HTTPS** hoặc `localhost` | Quy định của trình duyệt. Tài liệu ghi rõ, và trang hiện thông báo thay vì lỗi im lặng |
| Người dùng từ chối quyền camera | Hiện hướng dẫn bật lại, và gợi ý dùng tab thứ hai |
| Luồng camera không tự tắt | Dừng luồng trong hàm dọn dẹp của `useEffect`. Nếu không, đèn camera vẫn sáng sau khi đóng hộp thoại — người dùng sẽ thấy rất khó chịu và nghi ngờ |

### Tab 2 — Máy quét USB

Dùng khi nhân viên đứng tại bàn nhập liệu.

Máy quét mã vạch USB thực chất là một **bàn phím**: nó "gõ" rất nhanh dãy số rồi gửi phím
Enter. Vì vậy không cần thư viện gì — chỉ cần một ô nhập liệu đang được chọn.

Cách phân biệt người gõ tay với máy quét: máy quét gõ nhanh hơn nhiều (toàn bộ mã trong vài
chục mili giây). Component đo khoảng thời gian giữa các ký tự để biết đây là máy quét hay người
gõ, và chỉ tự động tìm kiếm trong trường hợp đầu.

---

## 5. In tem mã vạch

Dùng `JsBarcode` vẽ mã vạch trực tiếp trong trình duyệt, không cần gọi máy chủ.

- Chọn nhiều sản phẩm, chọn khổ tem và số tem mỗi sản phẩm.
- Trang in có CSS riêng cho `@media print`: ẩn menu, ẩn nút, chỉ in phần tem.
- Mỗi tem gồm mã vạch, mã SKU và tên sản phẩm.

Mã vạch trong dữ liệu demo tuân theo chuẩn **EAN-13 có chữ số kiểm tra hợp lệ**, nên tem in ra
quét được bằng máy quét thật — không phải hình ảnh trang trí.

---

## 6. Giao diện tối

```tsx
<ConfigProvider
  theme={{ algorithm: isDark ? theme.darkAlgorithm : theme.defaultAlgorithm }}
  locale={viVN}
>
```

Ant Design 5 dùng cơ chế "thuật toán chủ đề": chỉ đổi một tham số là toàn bộ component đổi màu
theo. Không phải viết lại CSS.

Lựa chọn được lưu vào `localStorage` nên giữ nguyên qua các lần mở. Lần đầu vào, hệ thống đọc
`prefers-color-scheme` của hệ điều hành để chọn giúp.

`locale={viVN}` làm bộ chọn ngày, phân trang và các thông báo sẵn có của Ant Design hiện tiếng
Việt — không phải dịch thủ công từng chỗ.

---

## 7. Hiển thị trên màn hình nhỏ

Không viết lại giao diện riêng cho điện thoại. Chỉ điều chỉnh những chỗ thật sự vỡ:

| Chỗ | Cách xử lý |
|---|---|
| Menu bên trái | Tự thu vào nút ba gạch dưới 992px |
| Bảng nhiều cột | `scroll={{ x: 'max-content' }}` để cuộn ngang thay vì bóp chữ |
| Form hai cột | Xuống một cột, dùng hệ lưới `Col` của Ant Design |
| Nút thao tác | Gom vào menu ba chấm thay vì xếp hàng ngang tràn ra ngoài |
| Trang đếm kiểm kê | Ưu tiên ô nhập số lớn, dễ bấm bằng ngón tay |

Màn hình được chăm nhất cho điện thoại là **đếm kiểm kê**, vì đó là việc duy nhất thật sự diễn
ra khi đang đi trong kho.

---

## 8. Khái niệm mới, đối chiếu với PHP/Laravel

| React / Web API | Tương đương bên PHP | Ghi chú |
|---|---|---|
| `useEffect` có hàm dọn dẹp | — | Hàm trả về chạy khi component bị gỡ; dùng để tắt camera, hủy timer |
| `navigator.mediaDevices.getUserMedia` | — | API trình duyệt, chỉ chạy trên HTTPS |
| `@media print` trong CSS | Giống hệt | Quy tắc chỉ áp dụng khi in |
| `localStorage` | Cookie / session | Lưu ở máy người dùng; **không** lưu dữ liệu nhạy cảm |
| `ConfigProvider` của Ant Design | — | Cấu hình chủ đề và ngôn ngữ cho toàn bộ cây component |
| `prefers-color-scheme` | — | Đọc thiết lập sáng/tối của hệ điều hành |

---

## 9. Câu hỏi hội đồng có thể hỏi

**1. Kiểm kê khác phiếu nhập/xuất ở chỗ nào?**

Phiếu nhập/xuất nói tồn **thay đổi bao nhiêu**: nhập 50 thì cộng 50. Kiểm kê nói tồn **thực tế
là bao nhiêu**: đếm được 48 thì đặt tồn bằng 48, và hệ thống tự ghi giao dịch điều chỉnh cho
phần lệch 2 đơn vị. Khác biệt thứ hai là giá vốn: phiếu nhập làm đổi giá vốn theo bình quân gia
quyền, còn kiểm kê thì không — hàng vẫn là hàng cũ, chỉ số lượng được sửa cho khớp thực tế.

**2. Nếu trong lúc đang đếm kiểm kê mà có người duyệt phiếu xuất thì sao?**

Số tồn hệ thống đã được chụp lại từ lúc tạo đợt nên phần chênh lệch vẫn tính theo mốc đó, không
bị lẫn. Ngoài ra, khi gửi duyệt hệ thống rà xem có phiếu nào hoàn tất sau thời điểm tạo đợt
không, và nếu có thì **cảnh báo kèm mã các phiếu đó** để người duyệt biết mà cân nhắc. Về mặt
quy trình, cách làm đúng là tạm ngừng nhập xuất trong lúc kiểm kê; phần mềm hỗ trợ bằng cảnh
báo chứ không khóa cứng, vì khóa cứng sẽ làm tê liệt kho trong nhiều giờ.

**3. Vì sao bắt buộc đếm đủ mọi mặt hàng mới cho gửi duyệt?**

Vì ô trống và số 0 là hai chuyện khác nhau. Nếu cho phép gửi duyệt khi còn bỏ trống, hệ thống
phải chọn cách hiểu cho ô trống: hiểu là 0 thì sẽ điều chỉnh mất sạch hàng chưa đếm; hiểu là
"giữ nguyên" thì đợt kiểm kê mất ý nghĩa vì không ai biết dòng nào đã thật sự kiểm. Bắt đếm đủ
là cách duy nhất không mơ hồ.

**4. Quét mã vạch có cần phần cứng đặc biệt không?**

Không bắt buộc. Có hai cách. Thứ nhất là camera điện thoại qua thư viện `html5-qrcode`, chỉ cần
trình duyệt và kết nối HTTPS. Thứ hai là máy quét mã vạch USB — loại này thực chất là một bàn
phím, nó "gõ" dãy số rồi gửi Enter, nên chỉ cần đặt con trỏ vào ô nhập liệu là dùng được, không
cần cài driver hay thư viện gì. Giao diện phân biệt hai trường hợp bằng tốc độ gõ, vì máy quét
nhanh hơn người gõ rất nhiều.

**5. Giao diện tối có phải viết lại CSS không?**

Không. Ant Design 5 dùng cơ chế thuật toán chủ đề: truyền `theme.darkAlgorithm` vào
`ConfigProvider` là toàn bộ component tự tính lại màu nền, màu chữ và độ tương phản. Phần tự
viết chỉ là lưu lựa chọn vào `localStorage` và lần đầu thì đọc thiết lập sáng/tối của hệ điều
hành qua `prefers-color-scheme`.

---

## 10. Liên kết

- Giai đoạn trước: [06-bao-cao-dashboard.md](06-bao-cao-dashboard.md)
- Giai đoạn tiếp theo: [08-hoan-thien.md](08-hoan-thien.md)
- Sơ đồ hoạt động kiểm kê: [../diagrams/activity-kiem-ke.puml](../diagrams/activity-kiem-ke.puml)
