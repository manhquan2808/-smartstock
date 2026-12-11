 # Hướng dẫn triển khai SmartStock lên Internet

Tài liệu này hướng dẫn đưa hệ thống lên mạng bằng **ba dịch vụ miễn phí**:
Aiven (cơ sở dữ liệu), Render (backend), Netlify (frontend).

Thời gian làm lần đầu: khoảng **30–45 phút**, trong đó phần lớn là chờ build.

---

## 1. Vì sao phải dùng ba dịch vụ?

Đây là điều hay gây hiểu nhầm nhất. **Netlify không chạy được cả hệ thống.**
Netlify chỉ phục vụ file tĩnh (HTML, CSS, JavaScript đã build sẵn). Nó không chạy
Java, không chạy Spring Boot, và không có cơ sở dữ liệu.

```
Trình duyệt người dùng
        │
        │  (1) tải giao diện
        ▼
┌───────────────────────┐
│       NETLIFY         │   React đã build thành file tĩnh
│  smartstock-01        │   -> chỉ là HTML/CSS/JS
│  .netlify.app         │
└───────────────────────┘
        │
        │  (2) gọi API: /api/auth/login, /api/products...
        ▼
┌───────────────────────┐
│       RENDER          │   Spring Boot chạy trong Docker
│  <ten>.onrender.com   │   -> toàn bộ nghiệp vụ, phân quyền, tính tồn kho
└───────────────────────┘
        │
        │  (3) truy vấn SQL qua JDBC + SSL
        ▼
┌───────────────────────┐
│        AIVEN          │   MySQL 8
│  <host>.aivencloud    │   -> 22 bảng do Flyway tạo
│  .com:<port>          │
└───────────────────────┘
```

| Mảnh | Dịch vụ | Nếu thiếu thì sao |
|---|---|---|
| Frontend React | Netlify | Không có giao diện |
| Backend Spring Boot | Render | Giao diện hiện ra nhưng **đăng nhập báo 404** |
| MySQL | Aiven | Backend không khởi động được |

MySQL chạy bằng Docker trên máy cá nhân **không dùng được** cho bản trực tuyến:
máy đó không có địa chỉ công khai trên Internet nên Render không kết nối tới được.

---

## 2. Chuẩn bị

- Mã nguồn đã được push lên GitHub (nhánh `main`).
- File [netlify.toml](../netlify.toml) nằm ở **thư mục gốc** repo, không phải trong `frontend/`.
- File [render.yaml](../render.yaml) và [backend/Dockerfile](../backend/Dockerfile) đã có sẵn trong repo.

Thứ tự bắt buộc: **database → backend → frontend**. Mỗi bước cần địa chỉ của bước trước.

---

## 3. Bước 1 — Tạo MySQL trên Aiven

1. Vào <https://aiven.io>, đăng ký bằng Google hoặc GitHub.
2. Chọn **Create service → MySQL**, chọn gói **Free**.
   Gói free chỉ cho chọn một số vùng nhất định, cứ chọn vùng nào được phép.
3. Chờ trạng thái chuyển từ `REBUILDING` sang **`RUNNING`** (khoảng 2–5 phút).
4. Mở tab **Overview → Connection information**, ghi lại năm giá trị:

| Mục | Giá trị điển hình |
|---|---|
| Host | `mysql-xxxxx-yyyyy.l.aivencloud.com` |
| Port | **không phải 3306** — số 5 chữ số ngẫu nhiên, ví dụ `28174` |
| User | `avnadmin` |
| Password | chuỗi dài Aiven sinh sẵn |
| Database | `defaultdb` |

5. Tự ghép chuỗi JDBC theo mẫu dưới đây, thay `HOST` và `PORT` bằng giá trị thật:

```
jdbc:mysql://HOST:PORT/defaultdb?useUnicode=true&characterEncoding=utf8&serverTimezone=Asia/Ho_Chi_Minh&sslMode=REQUIRED
```

> **Hai lỗi chết người ở bước này**
>
> - Quên `sslMode=REQUIRED`: Aiven bắt buộc dùng SSL, thiếu tham số này backend
>   sẽ báo `Communications link failure` và không khởi động được.
> - Dùng cổng 3306: Aiven cấp cổng riêng, không phải cổng mặc định của MySQL.

**Không cần tự tạo bảng.** Flyway chạy 7 migration tạo đủ 22 bảng ở lần backend
khởi động đầu tiên, nhờ cấu hình `baseline-on-migrate: true`.

---

Host
mysql-39cd6bc8-smartstock-01.b.aivencloud.com

Port
13215

## 4. Bước 2 — Deploy backend lên Render

1. Vào <https://render.com>, chọn **Sign up with GitHub**, cấp quyền đọc repo.
2. Chọn **New + → Blueprint**, trỏ tới repository. Render đọc `render.yaml` và
   dựng sẵn dịch vụ tên `smartstock-backend-ne2r`.

   > Nếu Blueprint báo không tìm thấy Dockerfile, làm tay thay thế:
   > **New + → Web Service → Docker**, với
   > **Root Directory** = `backend`,
   > **Dockerfile Path** = `backend/Dockerfile`,
   > **Health Check Path** = `/actuator/health`,
   > **Instance Type** = Free.

3. Render hỏi giá trị cho các biến khai `sync: false` trong `render.yaml`. Điền:

| Biến | Giá trị |
|---|---|
| `SPRING_DATASOURCE_URL` | chuỗi JDBC ghép ở bước 1 |
| `SPRING_DATASOURCE_USERNAME` | `avnadmin` |
| `SPRING_DATASOURCE_PASSWORD` | mật khẩu Aiven |
| `APP_FRONTEND_URL` | `https://<ten-site>.netlify.app` |
| `APP_CORS_ALLOWED_ORIGINS` | `https://<ten-site>.netlify.app` |
| `MAIL_USERNAME`, `MAIL_PASSWORD`, `MAIL_FROM` | để trống |
| `CLOUDINARY_URL` | để trống |

   `JWT_SECRET` **không cần điền**: `render.yaml` khai `generateValue: true` nên
   Render tự sinh khóa ngẫu nhiên an toàn.

4. **Thêm một biến không có sẵn trong `render.yaml`:**

```
APP_MAIL_ENABLED = false
```

   `MailService` kiểm tra cờ này và thoát sớm, nhờ vậy bỏ qua được toàn bộ phần
   cấu hình Gmail App Password. Đánh đổi: chức năng *Quên mật khẩu* không gửi được
   mail. Khi nào cần thì đặt lại `true` và điền nhóm biến `MAIL_*`.

5. Bấm **Create**. Lần build đầu mất **5–8 phút** vì Dockerfile chạy Maven biên
   dịch mã nguồn bên trong ảnh.

6. Build xong, mở `https://<ten-dich-vu>.onrender.com/actuator/health`.
   Phải thấy đúng dòng này:

```json
{"status":"UP"}
```

   Nếu thấy `DOWN` hoặc lỗi 502, mở tab **Logs** đọc dòng lỗi thật. Phần lớn
   trường hợp là sai chuỗi JDBC.

> **Ổ đĩa của Render gói free là tạm.** Ảnh sản phẩm tải lên sẽ **mất** mỗi lần
> dịch vụ khởi động lại. Muốn giữ ảnh, tạo tài khoản Cloudinary miễn phí rồi đặt
> `CLOUDINARY_URL` dạng `cloudinary://<api_key>:<api_secret>@<cloud_name>`.

---

## 5. Bước 3 — Sinh dữ liệu demo

Bước này không bắt buộc về kỹ thuật, nhưng **nên làm trước khi bảo vệ**.

Nếu để `SPRING_PROFILES_ACTIVE = prod` (không kèm `demo`), cơ sở dữ liệu sẽ trống trơn. Chỉ có duy
nhất tài khoản `admin / Admin@123` do migration `V7__insert_baseline_data.sql`
tạo ra. Không có sản phẩm, không có kho, không có phiếu — màn hình demo sẽ trắng.

Để có 150 sản phẩm, 3 kho và hơn 300 phiếu giống bản chạy trên máy:

1. Render → tab **Environment** → sửa `SPRING_PROFILES_ACTIVE` thành `prod,demo` (KHÔNG chỉ `demo`: logging WARN và cookie `same-site=none`/`secure` nằm trong `application-prod.yml`, còn `application-demo.yml` chỉ bật bộ sinh dữ liệu).
2. Chọn **Manual Deploy → Deploy latest commit**.
3. Mở tab **Logs**, chờ dòng `=== Bắt đầu sinh dữ liệu demo ===`, rồi chờ tiếp
   vài phút tới khi báo hoàn tất.

**Có phải đổi lại về `prod` không?** Không bắt buộc. `DemoDataSeeder` kiểm tra:
nếu đã có từ 150 sản phẩm trở lên thì bỏ qua hẳn bước sinh dữ liệu. Nên những lần
khởi động sau sẽ không nhân đôi dữ liệu, và cũng không xóa mất dữ liệu bạn nhập
thêm trong lúc demo. Để nguyên `prod,demo` là an toàn.

Ba tài khoản dùng để trình bày phân quyền:

| Tài khoản | Mật khẩu | Vai trò |
|---|---|---|
| `admin` | `Admin@123` | Toàn quyền |
| `quanly` | `Quanly@123` | Quản lý kho Hà Nội, Đà Nẵng |
| `nhanvien` | `Nhanvien@123` | Nhân viên kho Hà Nội, **không thấy giá vốn** |

Hai tài khoản sau chỉ tồn tại khi đã chạy profile `demo`.

---

## 6. Bước 4 — Nối Netlify vào backend

1. Netlify → chọn site → **Site configuration → Environment variables →
   Add a variable**:

```
VITE_API_BASE_URL = https://<ten-dich-vu>.onrender.com
```

   **Không có dấu `/` ở cuối.**

2. Vào **Deploys → Trigger deploy → Clear cache and deploy site**.

   > Phải đúng mục này. Vite nhúng biến môi trường vào mã **lúc build**, không đọc
   > lúc chạy. Bấm "Retry deploy" sẽ dùng lại bản build cũ không có biến, và bạn
   > vẫn gặp lỗi 404 y như trước.

3. Chờ build xong, mở `https://<ten-site>.netlify.app/login` và đăng nhập.

---

## 7. Trước buổi demo

Render gói free cho dịch vụ **ngủ sau 15 phút** không có request. Lần đánh thức
đầu tiên mất 30–60 giây. Aiven cũng tắt service nếu để không dùng quá lâu.

Mở `https://<ten-dich-vu>.onrender.com/actuator/health` trước **2–3 phút**, thấy
`{"status":"UP"}` rồi hãy bắt đầu trình bày. Nếu bỏ qua bước này, người chấm sẽ
thấy màn hình đăng nhập treo gần một phút.

---

## 8. Bảng chẩn đoán lỗi

| Hiện tượng | Nguyên nhân | Cách sửa |
|---|---|---|
| `Request failed with status code 404` khi đăng nhập | Chưa đặt `VITE_API_BASE_URL`, hoặc đã đặt nhưng chưa Clear cache | Làm lại mục 6, đúng mục "Clear cache and deploy site" |
| Trang "Page not found" của Netlify ở **mọi** đường dẫn | `netlify.toml` không nằm ở gốc repo, Netlify publish nhầm thư mục | Kiểm tra `netlify.toml` ở gốc, có `base = "frontend"` và `publish = "dist"` |
| Trang chủ mở được nhưng bấm F5 ở `/products` ra 404 | Thiếu luật chuyển hướng SPA | Đã có sẵn trong `netlify.toml` và `frontend/public/_redirects`, cần build lại |
| Lỗi CORS trong Console trình duyệt | `APP_CORS_ALLOWED_ORIGINS` sai domain | Phải khớp tuyệt đối `https://<ten-site>.netlify.app`, không dấu `/` cuối |
| Đăng nhập được nhưng vài phút sau tự đăng xuất | Cookie refresh token không gửi được giữa hai domain | Kiểm tra `APP_COOKIE_SAME_SITE=none` và `APP_COOKIE_SECURE=true` |
| Render Logs: `Communications link failure` | Chuỗi JDBC sai, thường do thiếu `sslMode=REQUIRED` hoặc sai cổng | Ghép lại chuỗi theo mục 3 |
| Render Logs: `Schema-validation: missing table` | Flyway chưa chạy xong, hoặc kết nối nhầm database | Kiểm tra tên database đúng là `defaultdb` |
| Health check `UP` nhưng giao diện không có dữ liệu | Đang chạy profile `prod`, chưa seed | Làm mục 5 |
| Ảnh sản phẩm biến mất sau một thời gian | Render free không có ổ đĩa lâu dài | Đặt `CLOUDINARY_URL` |
| Lần gọi đầu mất gần một phút | Render free ngủ sau 15 phút | Đánh thức trước theo mục 7 |

---

## 9. Phụ lục — Toàn bộ biến môi trường của backend

| Biến | Bắt buộc | Mặc định | Ghi chú |
|---|---|---|---|
| `SPRING_PROFILES_ACTIVE` | Có | — | `prod` hoặc `prod,demo` (có dữ liệu mẫu) |
| `SPRING_DATASOURCE_URL` | Có | localhost:3306 | Chuỗi JDBC Aiven |
| `SPRING_DATASOURCE_USERNAME` | Có | `smartstock` | `avnadmin` |
| `SPRING_DATASOURCE_PASSWORD` | Có | — | Mật khẩu Aiven |
| `JWT_SECRET` | Có | chuỗi dev | Tối thiểu 32 ký tự, Render tự sinh |
| `APP_CORS_ALLOWED_ORIGINS` | Có | localhost:5173 | Domain Netlify |
| `APP_FRONTEND_URL` | Có | localhost:5173 | Domain Netlify, dùng trong link email |
| `APP_COOKIE_SAME_SITE` | Có | `lax` | Phải là `none` khi khác domain |
| `APP_COOKIE_SECURE` | Có | `false` | Phải là `true` khi khác domain |
| `APP_MAIL_ENABLED` | Không | `true` | Đặt `false` để bỏ qua cấu hình Gmail |
| `MAIL_HOST`, `MAIL_PORT` | Không | localhost:1025 | `smtp.gmail.com` : `587` |
| `MAIL_USERNAME`, `MAIL_PASSWORD` | Không | trống | App Password 16 ký tự, không dùng mật khẩu Gmail thật |
| `MAIL_FROM` | Không | `no-reply@smartstock.local` | Email người gửi |
| `CLOUDINARY_URL` | Không | trống | Bỏ trống thì ảnh mất khi khởi động lại |
| `PORT` | Không | `8080` | Render tự đặt, không cần khai |

Hai profile `prod` và `demo` đã đặt sẵn `app.cookie.same-site` và `secure` nên
hai biến cookie ở trên chỉ là lớp bảo đảm thêm.

---

## 10. Bảng kiểm trước khi nộp

- [ ] Aiven service trạng thái `RUNNING`
- [ ] `https://<ten-dich-vu>.onrender.com/actuator/health` trả `{"status":"UP"}`
- [ ] Đã chạy profile `demo` ít nhất một lần, Logs báo sinh dữ liệu xong
- [ ] `VITE_API_BASE_URL` đã đặt trên Netlify và đã **Clear cache and deploy**
- [ ] Đăng nhập được bằng cả ba tài khoản `admin`, `quanly`, `nhanvien`
- [ ] Tài khoản `nhanvien` **không** nhìn thấy cột giá vốn và giá trị tồn
- [ ] Bấm F5 ở một trang con bất kỳ không ra lỗi 404
- [ ] Console trình duyệt không có lỗi đỏ
- [ ] Đã đổi mật khẩu `admin` nếu định để link công khai

---

## 11. Tài liệu liên quan

| File | Nội dung |
|---|---|
| [../README.md](../README.md) | Mục 8 có bản rút gọn của hướng dẫn này |
| [KICH_BAN_DEMO.md](KICH_BAN_DEMO.md) | Kịch bản demo 8 bước, có câu dẫn cho người trình bày |
| [GIA_DINH.md](GIA_DINH.md) | Các giả định và giới hạn đã biết của hệ thống |
| [../render.yaml](../render.yaml) | Khai báo dịch vụ Render, có chú thích từng biến |
| [../netlify.toml](../netlify.toml) | Cấu hình build và chuyển hướng SPA của Netlify |
