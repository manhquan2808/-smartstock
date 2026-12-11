# Tài liệu nguồn cho báo cáo thực tập

Đây **không phải** bản báo cáo hoàn chỉnh. Đây là nguyên liệu: số liệu, lập luận, bảng biểu và
các đoạn viết sẵn để trích vào từng chương của báo cáo.

Tổ chức theo đúng năm chương thường gặp: Mở đầu – Cơ sở lý thuyết – Phân tích thiết kế hệ thống
– Cài đặt và kiểm thử – Kết luận.

**Cách dùng:** mỗi mục dưới đây ứng với một mục trong báo cáo. Chỗ nào ghi "Hình cần chèn" thì
lấy ảnh ở [`screenshots/img/`](screenshots/img/) hoặc xuất từ sơ đồ ở [`diagrams/`](diagrams/).
Số liệu đều lấy từ hệ thống thật, đã kiểm chứng — không ước lượng.

---

## Số liệu tổng hợp (dùng ở nhiều chương)

| Chỉ số | Giá trị |
|---|---|
| Thời gian thực hiện | 6–8 tuần, một người |
| Số bảng trong cơ sở dữ liệu | 22 bảng nghiệp vụ (+1 bảng lịch sử của Flyway) |
| File migration Flyway | 7 (V1–V7) |
| File Java (mã nguồn chính) | 137 file, khoảng 16.600 dòng |
| File TypeScript/React | 59 file, khoảng 12.300 dòng |
| Màn hình giao diện | 32 trang + 13 component dùng chung |
| Test tự động backend | 76 test, chạy được trên cả H2 và MySQL thật |
| Test case viết tay | 56 (TC01–TC56) |
| Request trong bộ sưu tập Postman | 86 request, 84 assertion |
| Sơ đồ UML | 10 sơ đồ, mỗi sơ đồ có bản PlantUML và bản Mermaid |
| Ảnh chụp màn hình | 27, sinh tự động bằng script Playwright |
| Dữ liệu demo | 150 sản phẩm, 3 kho, khoảng 330 phiếu, khoảng 1.790 dòng giao dịch kho (số lượng dao động nhẹ vì seeder có yếu tố ngẫu nhiên) |

---

# Chương 1 — Mở đầu

## 1.1. Lý do chọn đề tài

Có thể triển khai theo ba ý sau:

**Bài toán có thật và phổ biến.** Doanh nghiệp bán lẻ hoặc phân phối quy mô vừa thường quản lý
kho bằng Excel. Cách này hỏng ở ba điểm cụ thể: nhiều người sửa cùng lúc thì file xung đột; khi
số liệu sai không truy được sai từ đâu và từ lúc nào; và không phân quyền được — mở file ra là
thấy toàn bộ giá vốn.

**Phần lõi của bài toán khó hơn vẻ ngoài.** Một hệ thống kho đúng đắn phải bảo đảm tồn kho
không bao giờ âm kể cả khi nhiều người thao tác đồng thời, mọi thay đổi tồn đều truy vết được,
và giá vốn tính đúng theo chuẩn mực kế toán. Đây là những yêu cầu về **tính đúng đắn của dữ
liệu**, không giải quyết được bằng cách viết thêm giao diện.

**Phù hợp với mục tiêu học tập của kỳ thực tập.** Đề tài buộc phải đụng tới giao dịch cơ sở dữ
liệu, khóa dòng, xử lý đồng thời, phân quyền nhiều tầng và triển khai thật — là những kỹ năng
khó học qua bài tập nhỏ.

## 1.2. Mục tiêu đề tài

| Mục tiêu | Tiêu chí đo được |
|---|---|
| Xây dựng hệ thống quản lý kho đa chi nhánh chạy được thật | Triển khai công khai, ba tài khoản demo đăng nhập được |
| Bảo đảm tính đúng đắn của số liệu kho | Tồn kho luôn bằng tổng sổ giao dịch; có test tự động chứng minh |
| Phân quyền ba vai trò, kiểm tra ở backend | Nhân viên gọi API trực tiếp cũng không lấy được giá vốn |
| Hỗ trợ quyết định nhập hàng | Màn hình gợi ý nhập hàng với công thức minh bạch |
| Bảo đảm chất lượng | 76 test tự động, 56 test case, bộ sưu tập Postman chạy bằng dòng lệnh |

## 1.3. Phạm vi đề tài

**Trong phạm vi:** quản lý danh mục; phiếu nhập/xuất kho có luồng duyệt; kiểm kê; tra cứu tồn
kho và thẻ kho; báo cáo và xuất Excel/PDF; gợi ý nhập hàng; thông báo trong web và qua email;
phân quyền ba vai trò; nhật ký hoạt động.

**Ngoài phạm vi (ghi rõ để hội đồng không hỏi nhầm):** bán hàng và hóa đơn (POS); kế toán tổng
hợp; quản lý theo lô và hạn sử dụng; mã vạch theo từng đơn vị hàng (serial); tích hợp sàn
thương mại điện tử; ứng dụng di động riêng.

Lý do loại trừ ghi trong [GIA_DINH.md](GIA_DINH.md). Điểm cần nhấn: **phạm vi hẹp nhưng làm
sâu** — phần lõi kho được làm đến mức có test đồng thời chứng minh tính đúng đắn, thay vì làm
rộng mà chỗ nào cũng nông.

## 1.4. Phương pháp thực hiện

Chia tám giai đoạn, mỗi giai đoạn chỉ chuyển sang giai đoạn sau khi đã: build thành công cả
backend và frontend, chạy hết test, và viết tài liệu giải thích. Tám tài liệu đó nằm ở
[`giai-thich/`](giai-thich/).

Thứ tự ưu tiên có chủ ý: dựng khung → cơ sở dữ liệu → xác thực phân quyền → danh mục →
**lõi kho** → báo cáo → mở rộng → hoàn thiện. Phần lõi kho được đặt ở giữa, sau khi nền móng đã
chắc và trước khi còn đủ thời gian sửa nếu thiết kế sai.

## 1.5. Bố cục báo cáo

Nêu ngắn gọn nội dung năm chương.

---

# Chương 2 — Cơ sở lý thuyết

## 2.1. Kiến trúc phân lớp

Hệ thống theo kiến trúc ba lớp ở backend:

```
Controller  — nhận request, kiểm tra dữ liệu đầu vào, trả JSON. KHÔNG chứa nghiệp vụ
    |
Service     — toàn bộ nghiệp vụ, quản lý giao dịch, kiểm tra phân quyền theo kho
    |
Repository  — truy cập cơ sở dữ liệu qua Spring Data JPA
```

Lý do tách lớp: nghiệp vụ nằm một chỗ nên viết test được mà không cần khởi động máy chủ web; và
khi đổi giao diện hoặc thêm kênh truy cập mới thì phần nghiệp vụ không phải sửa.

**Hình cần chèn:** [`diagrams/kien-truc-he-thong.puml`](diagrams/kien-truc-he-thong.puml)

## 2.2. Giao dịch cơ sở dữ liệu và tính chất ACID

Phần này là cơ sở lý thuyết cho toàn bộ chương 3 và 4.

| Tính chất | Nghĩa | Thể hiện trong đề tài |
|---|---|---|
| **A**tomicity (nguyên tử) | Hoặc tất cả cùng xảy ra, hoặc không gì cả | Duyệt phiếu: cập nhật tồn, ghi sổ giao dịch, đổi trạng thái phiếu — ba việc trong một giao dịch |
| **C**onsistency (nhất quán) | Dữ liệu luôn thỏa các ràng buộc | Bất biến tồn = tổng giao dịch; ràng buộc `CHECK quantity >= 0` |
| **I**solation (cô lập) | Giao dịch đồng thời không nhìn thấy trạng thái dở dang của nhau | Khóa dòng `SELECT ... FOR UPDATE` khi duyệt phiếu |
| **D**urability (bền vững) | Đã commit là không mất | Do MySQL/InnoDB bảo đảm |

## 2.3. Vấn đề đồng thời và hai loại khóa

**Lost update (mất cập nhật):** hai giao dịch cùng đọc một giá trị, cùng tính toán, cùng ghi —
kết quả của người ghi trước bị người ghi sau đè mất.

| Loại khóa | Cách hoạt động | Dùng khi | Trong đề tài |
|---|---|---|---|
| **Bi quan** (pessimistic) | Khóa dòng ngay khi đọc, người sau phải chờ | Xung đột xảy ra thường xuyên | `@Lock(PESSIMISTIC_WRITE)` khi duyệt phiếu |
| **Lạc quan** (optimistic) | Không khóa, nhưng kiểm tra phiên bản lúc ghi | Xung đột hiếm | Cột `@Version` trên bảng `inventories` |

Đề tài dùng **cả hai**: khóa bi quan để ngăn xung đột xảy ra trên đường đi chính, khóa lạc quan
làm lưới an toàn nếu có mã nào đó sau này quên khóa.

**Deadlock** xảy ra khi hai giao dịch giữ khóa của nhau và cùng chờ. Cách phòng chuẩn trong lý
thuyết hệ quản trị cơ sở dữ liệu là **áp đặt một thứ tự khóa toàn cục**; đề tài hiện thực điều
này bằng cách luôn sắp dòng hàng theo `product_id` tăng dần trước khi khóa.

## 2.4. Sổ ghi chỉ thêm (append-only ledger)

Mô hình dữ liệu của đề tài mượn từ kế toán: **không sửa, không xóa bản ghi lịch sử, chỉ ghi
thêm bút toán điều chỉnh**.

- `stock_transactions` là sổ, chỉ ghi thêm.
- `inventories` là bản tổng hợp để đọc nhanh.
- Bất biến `inventories.quantity = SUM(stock_transactions.quantity_change)` ràng buộc hai bên.

Ưu điểm: mọi con số tồn kho đều truy ngược được tới phiếu gốc; sai sót được ghi nhận chứ không
bị che giấu. Nhược điểm: dữ liệu phình nhanh hơn, và phải tự bảo đảm bất biến bằng kỷ luật mã
nguồn (chỉ một lớp được sửa tồn).

## 2.5. Phương pháp tính giá vốn hàng tồn kho

| Phương pháp | Cách tính | Ưu / nhược |
|---|---|---|
| **Bình quân gia quyền** *(chọn)* | Mỗi lần nhập tính lại giá bình quân | Đơn giản, không cần theo dõi lô; san bằng biến động giá |
| FIFO | Xuất theo thứ tự nhập trước | Sát thực tế hàng có hạn dùng; phải quản lý từng lô |
| LIFO | Xuất theo thứ tự nhập sau | **Không được chuẩn mực kế toán Việt Nam cho phép** |
| Đích danh | Theo dõi từng đơn vị hàng | Chỉ hợp với hàng giá trị cao, số lượng ít |

Công thức bình quân gia quyền di động dùng trong đề tài:

```
giá vốn mới = (tồn cũ × giá vốn cũ + SL nhập × đơn giá nhập) / (tồn cũ + SL nhập)
```

Cả bình quân gia quyền và FIFO đều được Chuẩn mực kế toán Việt Nam VAS 02 chấp nhận.

## 2.6. Xác thực không trạng thái bằng JWT

| | Session | JWT |
|---|---|---|
| Nơi lưu trạng thái | Máy chủ | Không có — token tự mang thông tin |
| Mở rộng nhiều máy chủ | Cần chia sẻ phiên | Không cần |
| Thu hồi ngay | Được | **Không** — phải chờ token hết hạn |
| Qua nhiều tên miền | Vướng quy định cookie bên thứ ba | Dễ, gửi qua header |

Đề tài chọn JWT vì frontend và backend nằm trên hai tên miền khác nhau. Để bù nhược điểm không
thu hồi ngay được: access token chỉ sống 15 phút, còn refresh token (7 ngày) lưu trong cơ sở dữ
liệu dưới dạng băm và thu hồi được tức thì.

## 2.7. Công nghệ sử dụng

| Lớp | Công nghệ | Vì sao chọn |
|---|---|---|
| Ngôn ngữ backend | Java 21 LTS | Bản hỗ trợ dài hạn, kiểu tĩnh giúp bắt lỗi sớm |
| Khung backend | Spring Boot 3.3 | Hệ sinh thái đầy đủ, quản lý giao dịch khai báo bằng chú thích |
| Cơ sở dữ liệu | MySQL 8 | Phổ biến, miễn phí, InnoDB hỗ trợ giao dịch và khóa dòng |
| Quản lý lược đồ | Flyway | Lược đồ nằm trong mã nguồn, có phiên bản, lặp lại được |
| Frontend | React 18 + TypeScript + Vite | TypeScript bắt lỗi kiểu lúc biên dịch; Vite khởi động nhanh |
| Thư viện giao diện | Ant Design 5 | Nhiều component cho ứng dụng quản trị, có sẵn tiếng Việt |
| Dữ liệu phía client | TanStack Query | Lo cache, tải lại, trạng thái loading/error |
| Xác thực | JWT + BCrypt | Lý do ở mục 2.6 |
| Xuất file | Apache POI, OpenPDF | Thư viện Java mã nguồn mở cho Excel và PDF |
| Kiểm thử | JUnit 5, Mockito, Spring Boot Test, Postman/Newman, Playwright | Phủ từ đơn vị tới giao diện |
| Triển khai | Docker, Netlify, Render, Aiven | Đều có gói miễn phí |

Toàn bộ là mã nguồn mở, miễn phí, bản ổn định.

---

# Chương 3 — Phân tích và thiết kế hệ thống

## 3.1. Khảo sát quy trình nghiệp vụ

Mô tả quy trình kho của doanh nghiệp vừa:

1. Hàng về kho → nhân viên lập phiếu nhập, ghi số lượng và đơn giá.
2. Quản lý đối chiếu với hóa đơn/hợp đồng → duyệt hoặc trả lại.
3. Phiếu được duyệt → tồn kho tăng, giá vốn được tính lại.
4. Có đơn hàng → nhân viên lập phiếu xuất.
5. Quản lý kiểm tra còn đủ hàng → duyệt.
6. Định kỳ kiểm kê, đối chiếu tồn thực tế với sổ sách.

**Ba vấn đề của cách làm bằng Excel** — nên đưa vào báo cáo vì đây là lý do tồn tại của đề tài:

| Vấn đề | Hệ quả |
|---|---|
| Nhiều người sửa cùng lúc | Xung đột file, mất dữ liệu của người lưu trước |
| Không có dấu vết thay đổi | Số liệu sai không biết sai từ đâu, từ bao giờ, do ai |
| Không phân quyền được | Nhân viên mở file là thấy toàn bộ giá vốn |

## 3.2. Yêu cầu chức năng

Lấy từ [SPEC.md](SPEC.md) mục 5. Nhóm theo phân hệ: xác thực và người dùng; danh mục; nhập kho;
xuất kho; kiểm kê; tra cứu và báo cáo; quản trị hệ thống.

## 3.3. Yêu cầu phi chức năng

| Nhóm | Yêu cầu |
|---|---|
| Tính đúng đắn | Tồn kho không bao giờ âm; luôn bằng tổng sổ giao dịch |
| Bảo mật | Mật khẩu băm BCrypt; phân quyền kiểm tra ở backend; không lộ bí mật trong mã nguồn |
| Hiệu năng | Danh sách có phân trang; tránh truy vấn N+1; có chỉ mục trên cột lọc |
| Khả dụng | Giao diện tiếng Việt; dùng được trên điện thoại; thông điệp lỗi hiểu được |
| Bảo trì | Phân lớp rõ; 76 test tự động; tài liệu đầy đủ |

## 3.4. Biểu đồ use case

- Tổng quát: [`diagrams/use-case-tong-quat.puml`](diagrams/use-case-tong-quat.puml) — 15 use
  case, 3 tác nhân.
- Chi tiết nhập kho: [`diagrams/use-case-chi-tiet-nhap-kho.puml`](diagrams/use-case-chi-tiet-nhap-kho.puml)
- Chi tiết xuất kho: [`diagrams/use-case-chi-tiet-xuat-kho.puml`](diagrams/use-case-chi-tiet-xuat-kho.puml)

Đặc tả dạng bảng đầy đủ (tên, tác nhân, tiền điều kiện, luồng chính, luồng thay thế, hậu điều
kiện) cho 15 use case: [DAC_TA_USE_CASE.md](DAC_TA_USE_CASE.md). **Trích nguyên 3–5 use case
quan trọng nhất vào báo cáo**, phần còn lại để ở phụ lục.

## 3.5. Phân quyền

Ba vai trò: ADMIN (quản trị hệ thống), MANAGER (quản lý kho), STAFF (nhân viên kho).

Phân quyền **hai chiều**, đây là điểm nên nhấn mạnh trong báo cáo:

- **Theo vai trò:** được làm những thao tác gì.
- **Theo kho được gán:** được xem dữ liệu của kho nào.

Hai quản lý cùng vai trò `MANAGER` nhưng phụ trách hai kho khác nhau thì không xem được dữ liệu
của nhau.

Còn một tầng thứ ba ít gặp trong các đề tài tương tự: **lọc trường dữ liệu trong kết quả trả
về**. Nhân viên kho xem được trang tồn kho nhưng các trường giá vốn và giá trị tồn được gán
`null` ngay tại backend.

**Hình cần chèn (một cặp, đặt cạnh nhau):**
- `screenshots/img/03-ton-kho.png` — vai trò quản trị, **có** cột Giá vốn
- `screenshots/img/staff-ton-kho-khong-co-gia-von.png` — vai trò nhân viên, **không có**

Bảng phân quyền đầy đủ ở [HUONG_DAN_SU_DUNG.md](HUONG_DAN_SU_DUNG.md) mục 1.

## 3.6. Thiết kế cơ sở dữ liệu

**Hình cần chèn:** [`diagrams/erd.puml`](diagrams/erd.puml) — 22 bảng. Sơ đồ rất rộng, nên để
trang ngang hoặc tách thành hai phần: nhóm bảng danh mục và nhóm bảng nghiệp vụ.

### Quyết định thiết kế quan trọng nhất

Tách **tồn kho hiện tại** (`inventories`) khỏi **sổ giao dịch** (`stock_transactions`):

| Bảng | Vai trò | Thao tác cho phép |
|---|---|---|
| `stock_transactions` | Nguồn sự thật, ghi mọi lần tồn thay đổi | Chỉ INSERT |
| `inventories` | Bản tổng hợp để đọc nhanh | UPDATE, nhưng **chỉ bởi `InventoryService`** |

Ràng buộc liên kết hai bảng:

```sql
inventories.quantity == SUM(stock_transactions.quantity_change)
```

cho mỗi cặp (sản phẩm, kho). Truy vấn kiểm tra ở [TRUY_VAN_KIEM_TRA.sql](TRUY_VAN_KIEM_TRA.sql).

### Quy ước kiểu dữ liệu

| Loại | Kiểu | Lý do |
|---|---|---|
| Tiền | `DECIMAL(18,2)` | Không dùng `double`: sai số nhị phân cộng dồn làm lệch sổ sách |
| Số lượng | `DECIMAL(18,3)` | Ba chữ số thập phân cho đơn vị kg, lít |
| Trạng thái | `VARCHAR` lưu tên enum | Chèn thêm giá trị vào giữa enum không làm hỏng dữ liệu cũ |
| Xóa danh mục | `deleted_at` (xóa mềm) | Giữ tham chiếu của phiếu lịch sử |

## 3.7. Biểu đồ hoạt động

Ba sơ đồ, đều ở [`diagrams/`](diagrams/):

| Sơ đồ | Điểm đáng chú ý khi thuyết minh |
|---|---|
| [`activity-nhap-kho.puml`](diagrams/activity-nhap-kho.puml) | Khối "trong một giao dịch": tính giá vốn, cộng tồn, ghi sổ, đổi trạng thái |
| [`activity-xuat-kho.puml`](diagrams/activity-xuat-kho.puml) | Hai lượt: khóa và thu thập toàn bộ mặt hàng thiếu, rồi mới trừ tồn |
| [`activity-kiem-ke.puml`](diagrams/activity-kiem-ke.puml) | Chặn gửi duyệt khi chưa đếm đủ; chỉ ghi giao dịch cho dòng có chênh lệch |

## 3.8. Biểu đồ tuần tự

| Sơ đồ | Dùng để thuyết minh điều gì |
|---|---|
| [`sequence-lap-va-duyet-phieu-nhap.puml`](diagrams/sequence-lap-va-duyet-phieu-nhap.puml) | Đường đi của request qua các lớp; sinh mã phiếu ở giao dịch riêng; gửi email bất đồng bộ |
| [`sequence-xuat-kho-kiem-tra-ton.puml`](diagrams/sequence-xuat-kho-kiem-tra-ton.puml) | **Hai người duyệt cùng lúc**: luồng B chờ khóa, đọc số đã cập nhật, bị chặn |

Sơ đồ thứ hai nên được dành một mục riêng trong báo cáo — đây là phần thể hiện rõ nhất giá trị
kỹ thuật của đề tài.

## 3.9. Thiết kế giao diện

Bố cục: menu dọc bên trái, thanh trên có bộ chọn kho và chuông thông báo, vùng nội dung ở giữa.

Ba nguyên tắc nhất quán toàn hệ thống:

1. **Bộ lọc và số trang nằm trên URL** — chia sẻ được đường dẫn, nút Back hoạt động đúng, tải
   lại trang không mất bộ lọc.
2. **Bộ chọn kho ở thanh trên áp dụng cho mọi màn hình** — không phải chọn lại ở từng trang.
3. **Thông báo lỗi lấy nguyên văn từ backend** — người dùng và lập trình viên nhìn cùng một
   thông điệp, không có hai nguồn mô tả lỗi lệch nhau.

**Hình cần chèn:** `screenshots/img/02-dashboard.png`, `11-phieu-nhap-lap-moi.png`,
`16-goi-y-nhap-hang.png`

---

# Chương 4 — Cài đặt và kiểm thử

## 4.1. Môi trường phát triển

| Thành phần | Phiên bản |
|---|---|
| Hệ điều hành | Windows 11 |
| JDK | 21 LTS |
| Maven | 3.9 (qua Maven Wrapper, không cần cài) |
| Node.js | 20 LTS |
| MySQL | 8 (chạy bằng Docker) |
| Máy chủ mail thử nghiệm | Mailpit (Docker) |

Lệnh chạy đầy đủ ở [../README.md](../README.md).

## 4.2. Cấu trúc mã nguồn

Backend tổ chức **theo phân hệ nghiệp vụ**, không theo loại file:

```
com.smartstock
├── common/      ├── security/   ├── auth/      ├── user/
├── warehouse/   ├── catalog/    ├── inventory/ ├── document/
├── receipt/     ├── issue/      ├── stocktake/ ├── notification/
├── mail/        ├── report/     ├── audit/     ├── setting/
├── storage/     └── seed/
```

Mỗi gói chứa đủ entity, repository, service, controller, DTO của phân hệ đó. Lý do: sửa một
chức năng thì mọi file liên quan nằm cùng một chỗ, thay vì rải ở bốn thư mục `entities/`,
`repositories/`, `services/`, `controllers/`.

## 4.3. Cài đặt phần lõi: `InventoryService`

Đây là phần nên trình bày kỹ nhất trong chương 4. Bốn kỹ thuật, trích mã nguồn thật từ
[`InventoryService.java`](../backend/src/main/java/com/smartstock/inventory/InventoryService.java):

### a. Khóa dòng bi quan

```java
@Lock(LockModeType.PESSIMISTIC_WRITE)   // sinh SELECT ... FOR UPDATE
Optional<Inventory> findForUpdate(Long productId, Long warehouseId);
```

### b. Chống deadlock bằng thứ tự khóa cố định

```java
private List<StockMovement> sortByProductId(List<StockMovement> movements) {
    return movements.stream()
            .sorted(Comparator.comparing(StockMovement::productId))
            .toList();
}
```

### c. Hai lượt khi xuất kho

Lượt một khóa toàn bộ dòng và thu thập **tất cả** mặt hàng thiếu; lượt hai mới trừ tồn, và chỉ
chạy khi mọi dòng đều đủ. Nhờ vậy người dùng được báo một lần đủ danh sách thiếu, thay vì phải
sửa và gửi lại nhiều lần.

### d. Giá vốn bình quân gia quyền

```java
// giá vốn mới = (tồn cũ × giá vốn cũ + SL nhập × đơn giá) / (tồn cũ + SL nhập)
```

### Ràng buộc kiến trúc

```java
@Transactional(propagation = Propagation.MANDATORY)
public List<StockTransaction> applyIssue(List<StockMovement> movements) { ... }
```

`MANDATORY` bắt buộc đã phải có giao dịch sẵn, nếu không thì ném lỗi. Đây là cách **dùng trình
biên dịch và khung làm việc để ép đúng kiến trúc**, thay vì chỉ ghi quy ước trong tài liệu rồi
hy vọng mọi người tuân thủ.

## 4.4. Kiểm thử

### Chiến lược bốn lớp

| Lớp | Công cụ | Số lượng | Kiểm tra điều gì |
|---|---|---|---|
| Đơn vị | JUnit 5 | 11 | Công thức giá vốn bình quân gia quyền |
| Tích hợp | Spring Boot Test | 63 | Lõi kho (16), thẻ kho (4), luồng duyệt phiếu (21), phân quyền (17), xử lý lỗi tầng web (5) |
| Đồng thời | Spring Boot Test đa luồng | 2 | Hai phiếu xuất vượt tồn cùng lúc |
| API | Postman / Newman | 86 request, 84 assertion | Hành vi ở mức HTTP, kể cả 401/403 |
| Giao diện | Playwright | 27 ảnh | Mọi màn hình hiện đúng với dữ liệu thật |

**Tổng 76 test tự động ở backend, tất cả đều pass.**

### Ba test quan trọng nhất — nên trình bày riêng trong báo cáo

| Test | Chứng minh điều gì |
|---|---|
| `InventoryServiceIntegrationTest.batBien_tonBangTongGiaoDich` | Bất biến tồn = tổng giao dịch luôn đúng sau mọi thao tác |
| `ConcurrentIssueIntegrationTest.haiPhieuXuatVuotTon_chiMotThanhCong` | Tồn 100, hai phiếu xuất 60 duyệt cùng lúc → đúng một phiếu thành công, tồn cuối 40, không bao giờ âm |
| `PermissionIntegrationTest` (17 test) | Nhân viên kho nhận `null` ở mọi trường giá vốn, ở mọi API |

### Chạy test trên MySQL thật

Mặc định test chạy trên H2 (chế độ tương thích MySQL) nên không cần cài gì. Nhưng H2 mô phỏng
`SELECT ... FOR UPDATE` không hoàn toàn giống MySQL, nên **cùng một bộ test** chạy được lại
trên MySQL thật:

```powershell
.\mvnw test -D"testDb=mysql"
```

> **Một lỗi về tính trung thực của kiểm thử, đáng đưa vào báo cáo.** Ban đầu các lớp test dùng
> `@ActiveProfiles("test")` viết cứng. Annotation này **ghi đè** tham số dòng lệnh, nên lệnh
> chạy trên MySQL thật ở trên vẫn âm thầm chạy trên H2 — bộ test "xanh" nhưng không kiểm tra
> đúng thứ mình tưởng. Dấu hiệu phát hiện: thời gian chạy hai lần giống hệt nhau, trong khi
> MySQL qua mạng phải chậm hơn rõ rệt. Cách sửa: dùng `ActiveProfilesResolver` đọc tham số lúc
> chạy. Bài học: **một bộ test xanh chỉ có giá trị nếu nó thật sự kiểm tra điều mình nghĩ.**

### Lỗi tìm được nhờ bộ sưu tập Postman

Bộ sưu tập có một assertion đặt ở mức chung, áp dụng cho mọi request: *không request nào được
trả 5xx*. Chính assertion đơn giản này phát hiện ra **mọi đường dẫn gõ sai đều trả 500 thay vì
404**.

Nguyên nhân: từ Spring 6, request không khớp controller nào sẽ ném `NoResourceFoundException`
chứ không phải `NoHandlerFoundException`; bộ xử lý lỗi tập trung chỉ bắt loại thứ hai. Đã sửa
và bổ sung `ErrorResponseIntegrationTest` với 5 test khóa lại hành vi đúng.

### Lỗi nghiêm trọng nhất tìm được: thẻ kho báo sai tồn cuối kỳ

Đây là ví dụ đáng đưa vào báo cáo nhất, vì nó cho thấy một lỗi có thể **âm thầm** tới mức nào.

**Hiện tượng:** sản phẩm SP0042 tại kho Hà Nội có tồn thật là **10**, nhưng màn hình Thẻ kho
báo tồn cuối kỳ là **176**. Cột "Tồn sau giao dịch" đọc dọc xuống cũng không cộng trừ khớp nhau.

**Nguyên nhân:** cột `balance_after` trong bảng `stock_transactions` là số dư lũy kế theo thứ tự
**GHI** (id tăng dần). Nhưng thẻ kho sắp xếp theo **NGÀY CHỨNG TỪ**. Hai thứ tự này trùng nhau
trong phần lớn trường hợp, nên lỗi không lộ ra — cho tới khi gặp một trong hai tình huống:

- Một phiếu được lập **lùi ngày**;
- Một phiếu cũ **bị hủy**, sinh giao dịch đảo ngược mang ngày hôm nay, trong khi các phiếu cũ
  hơn lại được ghi sau nó.

Khi đó, lấy `balance_after` của dòng cuối cùng *theo ngày* làm tồn cuối kỳ cho ra một con số
không liên quan.

**Cách sửa:**

- Tồn cuối kỳ tính bằng `tồn đầu kỳ + nhập − xuất`. Công thức này không phụ thuộc thứ tự dòng
  nên luôn khớp với bất biến của hệ thống.
- Cột tồn sau giao dịch được tính lại theo đúng thứ tự hiển thị. Cột `balance_after` vẫn giữ
  nguyên trong cơ sở dữ liệu để truy vết theo thứ tự ghi.

**Bài học cho báo cáo:** bất biến `tồn kho = tổng giao dịch` vẫn **luôn đúng** suốt thời gian
có lỗi này — dữ liệu gốc không hề sai, chỉ có phép tính hiển thị sai. Nghĩa là một bất biến ở
tầng dữ liệu, dù mạnh đến đâu, cũng không tự bảo vệ được các con số dẫn xuất ở tầng trên. Mỗi
phép tính dẫn xuất cần test riêng của nó.

Đã bổ sung `StockCardIntegrationTest` với 4 test dựng lại đúng tình huống gây lỗi. Ba trong
bốn test này đã được kiểm chứng là **thất bại trên mã chưa sửa** (báo 70 thay vì 75, và 185
thay vì 19) — một test chỉ đáng tin khi đã nhìn thấy nó đỏ.

### Bảng test case viết tay

56 test case TC01–TC56 ở [TEST_CASES.md](TEST_CASES.md), đã đánh dấu test case nào đã được tự
động hóa. **Trích 10–15 test case tiêu biểu vào báo cáo**, phần còn lại để phụ lục.

## 4.5. Kết quả kiểm chứng tính nhất quán dữ liệu

Chạy [TRUY_VAN_KIEM_TRA.sql](TRUY_VAN_KIEM_TRA.sql) trên cơ sở dữ liệu demo:

Mỗi truy vấn được viết theo nguyên tắc **"trả về đúng những dòng SAI"**, nên kết quả đúng là
bảng rỗng. Cả tám đều trả 0 dòng:

| # | Truy vấn kiểm tra | Kết quả |
|---|---|---|
| 1 | Tồn kho lệch với tổng sổ giao dịch *(bất biến cốt lõi)* | **0 dòng** |
| 2 | Tồn kho âm | **0 dòng** |
| 3 | Số dư lũy kế trên sổ giao dịch không khớp `balance_after` | **0 dòng** |
| 4 | Mã phiếu trùng | **0 dòng** |
| 5 | Phiếu hoàn tất nhưng không có giao dịch kho | **0 dòng** |
| 6 | Phiếu đã hủy nhưng không có giao dịch đảo ngược | **0 dòng** |
| 7 | Tổng tiền phiếu không khớp tổng các dòng chi tiết | **0 dòng** |
| 8 | Thành tiền từng dòng ≠ số lượng × đơn giá | **0 dòng** |

Kết quả này giữ nguyên sau khi chạy toàn bộ bộ sưu tập Postman (tạo, duyệt và hủy thêm hàng
chục phiếu). **Nên chụp màn hình kết quả truy vấn đưa vào báo cáo** — đây là bằng chứng trực
tiếp và dễ thuyết phục nhất cho yêu cầu về tính đúng đắn.

## 4.6. Triển khai

| Thành phần | Dịch vụ | Gói |
|---|---|---|
| Frontend | Netlify | Miễn phí |
| Backend | Render (Docker) | Miễn phí |
| Cơ sở dữ liệu | Aiven for MySQL | Miễn phí |
| Lưu ảnh | Cloudinary | Miễn phí |
| Email | Gmail SMTP (App Password) | Miễn phí |

Ba điểm phải cấu hình đúng khi frontend và backend khác tên miền — nên ghi vào báo cáo vì đây
là khó khăn thực tế gặp phải:

1. **CORS:** `APP_CORS_ALLOWED_ORIGINS` phải chứa chính xác tên miền frontend.
2. **Cookie:** `SameSite=None` **và** `Secure=true` — thiếu một trong hai thì trình duyệt lặng
   lẽ bỏ cookie, chức năng gia hạn phiên hỏng mà không có thông báo lỗi.
3. **Ổ đĩa tạm:** Render xóa file khi khởi động lại, nên ảnh phải lưu trên Cloudinary.

Hướng dẫn triển khai từng bước: [../README.md](../README.md).

---

# Chương 5 — Kết luận

## 5.1. Kết quả đạt được

| Mục tiêu đặt ra ở chương 1 | Kết quả |
|---|---|
| Hệ thống chạy được thật | Đã triển khai, ba tài khoản demo đăng nhập được |
| Số liệu kho đúng đắn | Bất biến tồn = tổng giao dịch; 0 dòng lệch trên dữ liệu demo; có test đồng thời chứng minh |
| Phân quyền kiểm tra ở backend | 17 test tự động + thư mục Postman riêng chứng minh gọi API trực tiếp cũng bị chặn |
| Hỗ trợ quyết định nhập hàng | Màn hình gợi ý nhập hàng, công thức hiển thị công khai cho người dùng kiểm tra |
| Bảo đảm chất lượng | 76 test tự động, 56 test case, 86 request Postman, 10 sơ đồ, tài liệu đầy đủ |

**Về số lượng:** 137 file Java (~16.600 dòng), 59 file TypeScript (~12.300 dòng), 22 bảng dữ
liệu, 32 màn hình.

## 5.2. Những gì học được

Nên viết thật, không tô vẽ. Gợi ý bốn điểm:

**Từ PHP sang Java là đổi cách nghĩ, không chỉ đổi cú pháp.** Trong PHP mỗi request là một tiến
trình riêng; trong Spring Boot ứng dụng là một tiến trình sống lâu, các service dùng chung cho
mọi request. Hệ quả cụ thể: không bao giờ được lưu dữ liệu của một request vào thuộc tính của
service.

**Tính đúng đắn của dữ liệu khó hơn giao diện rất nhiều.** Viết màn hình tồn kho mất vài giờ.
Bảo đảm tồn kho không bao giờ âm khi hai người duyệt cùng lúc thì phải hiểu giao dịch, mức cô
lập, khóa bi quan, thứ tự khóa chống deadlock — và phải viết được test chứng minh.

**Những cái bẫy chỉ gặp khi làm thật.** `@Transactional` không có tác dụng khi gọi phương thức
của chính đối tượng (self-invocation); `@ConditionalOnProperty` kiểm tra thuộc tính *có tồn
tại* chứ không kiểm tra *có giá trị*; `autoSizeColumn` của Apache POI cần font hệ thống nên
chết trong container. Không tài liệu nhập môn nào nhắc tới những điều này.

**Một bộ test xanh chưa chắc đã kiểm tra đúng thứ mình nghĩ.** Lỗi `@ActiveProfiles` ghi đè
tham số dòng lệnh ở mục 4.4 là ví dụ: bộ test vẫn xanh nhưng chạy sai cơ sở dữ liệu suốt một
thời gian.

## 5.3. Hạn chế

Nêu thẳng, đây là phần hội đồng đánh giá sự trung thực:

| Hạn chế | Ảnh hưởng |
|---|---|
| Giá vốn chỉ bình quân gia quyền, chưa có FIFO | Không dùng được cho hàng có hạn sử dụng cần xuất theo lô |
| Chưa quản lý lô và hạn dùng | Không áp dụng được cho dược phẩm, thực phẩm tươi |
| Chưa có quản lý vị trí trong kho | Kho lớn vẫn phải tự nhớ hàng để ở đâu |
| Chưa có chuyển kho nội bộ bằng một phiếu | Phải lập một phiếu xuất và một phiếu nhập |
| Gói miễn phí của Render "ngủ" sau 15 phút | Lần truy cập đầu phải chờ 30–60 giây |
| Gợi ý nhập hàng dùng trung bình đơn giản | Chưa tính tới mùa vụ và khuyến mãi |
| Chưa có test tự động cho giao diện | Playwright mới dùng để chụp ảnh, chưa viết kịch bản kiểm thử |

## 5.4. Hướng phát triển

Xếp theo thứ tự ưu tiên thực tế, kèm đánh giá công sức:

| Hướng | Công sức | Giá trị |
|---|---|---|
| Chuyển kho nội bộ bằng một phiếu | Thấp | Cao — nhu cầu thường gặp của hệ thống nhiều chi nhánh |
| Quản lý lô và hạn sử dụng | Cao | Cao — mở rộng được sang ngành thực phẩm, dược |
| Test tự động cho giao diện bằng Playwright | Trung bình | Trung bình — bắt lỗi hồi quy sớm hơn |
| Gợi ý nhập hàng có tính mùa vụ | Trung bình | Trung bình — cần dữ liệu lịch sử dài hơn |
| Ứng dụng di động riêng | Cao | Thấp — giao diện web trên điện thoại đã đủ dùng |
| Tích hợp sàn thương mại điện tử | Cao | Tùy doanh nghiệp |

---

## Phụ lục — Danh mục tài liệu đính kèm

| Tài liệu | Nội dung |
|---|---|
| [SPEC.md](SPEC.md) | Đặc tả yêu cầu gốc |
| [DAC_TA_USE_CASE.md](DAC_TA_USE_CASE.md) | 15 use case dạng bảng |
| [TEST_CASES.md](TEST_CASES.md) | 56 test case |
| [HUONG_DAN_SU_DUNG.md](HUONG_DAN_SU_DUNG.md) | Hướng dẫn người dùng theo vai trò |
| [KICH_BAN_DEMO.md](KICH_BAN_DEMO.md) | Kịch bản demo 8 bước |
| [GIA_DINH.md](GIA_DINH.md) | Các giả định và lý do |
| [TRUY_VAN_KIEM_TRA.sql](TRUY_VAN_KIEM_TRA.sql) | Truy vấn kiểm chứng dữ liệu |
| [diagrams/](diagrams/) | 10 sơ đồ, hai định dạng |
| [giai-thich/](giai-thich/) | 8 tài liệu giải thích theo giai đoạn, 41 câu hỏi hội đồng |
| [postman/](postman/) | Bộ sưu tập API |
| [screenshots/](screenshots/) | 27 ảnh + script chụp tự động |
