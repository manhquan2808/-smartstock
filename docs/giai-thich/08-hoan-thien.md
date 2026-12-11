# Giai đoạn 8 — Hoàn thiện, đóng gói và triển khai

---

## 1. Mục tiêu của giai đoạn

Chuyển từ "chạy được trên máy mình" sang "ai cũng chạy được, và chạy được trên Internet":

- Dockerfile cho backend và frontend, profile `full` chạy toàn bộ bằng container.
- Cấu hình triển khai: Netlify (frontend) + Render (backend) + Aiven MySQL.
- Bộ sưu tập Postman, danh sách test case, sơ đồ, hướng dẫn sử dụng, README đầy đủ.
- Rà soát lại bảo mật và hiệu năng.

Tiêu chí hoàn thành: toàn bộ mục kiểm tra cuối (mục 12 của đặc tả) đạt.

---

## 2. Các file chính và vai trò

| File | Vai trò |
|---|---|
| `backend/Dockerfile` | Build nhiều tầng: tầng Maven biên dịch, tầng JRE chỉ chứa file JAR |
| `backend/mvnw`, `backend/.mvn/` | Maven Wrapper: build được mà không cần cài Maven |
| `frontend/Dockerfile` | Tầng Node build, tầng Nginx phục vụ file tĩnh |
| `frontend/nginx.conf` | Luật `try_files` để React Router xử lý đường dẫn |
| `netlify.toml` (gốc repo) | Lệnh build và luật chuyển hướng SPA cho Netlify |
| `frontend/public/_redirects` | Bản sao luật SPA, dùng khi kéo-thả `dist` thủ công |
| `render.yaml` | Khai báo dịch vụ và biến môi trường cho Render |
| `docker-compose.yml` | Hai profile: `dev` (chỉ hạ tầng) và `full` (toàn bộ) |
| `.env.example` | Danh sách biến môi trường cần điền |
| `README.md` | Giới thiệu, công nghệ, cài đặt trên Windows, chạy local, biến môi trường, tài khoản demo, triển khai |
| `docs/` | Toàn bộ tài liệu: sơ đồ, use case, test case, kịch bản demo, hướng dẫn sử dụng, giả định |

---

## 3. Dockerfile nhiều tầng — và vì sao cần

```dockerfile
# Tầng 1: biên dịch
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline     # <-- tầng này được cache
COPY src ./src
RUN mvn clean package -DskipTests

# Tầng 2: chạy
FROM eclipse-temurin:21-jre
RUN apt-get update && apt-get install -y fontconfig && rm -rf /var/lib/apt/lists/*
COPY --from=build /app/target/*.jar app.jar
ENTRYPOINT ["java", "-jar", "/app/app.jar"]
```

Ba điểm đáng chú ý:

**Vì sao hai tầng?** Ảnh Maven nặng khoảng 800 MB vì chứa cả JDK và Maven. Ảnh chỉ có JRE
khoảng 250 MB. Tầng 1 biên dịch rồi bị bỏ đi, tầng 2 chỉ lấy file JAR. Ảnh cuối nhẹ hơn ba lần
và không chứa mã nguồn.

**Vì sao copy `pom.xml` trước rồi mới copy `src`?** Docker cache theo từng lệnh. Sửa mã nguồn
không làm đổi `pom.xml`, nên bước tải thư viện được dùng lại từ cache — build lần hai nhanh hơn
rất nhiều.

**Vì sao cài `fontconfig`?** Ảnh JRE gọn không có font nào. Apache POI và OpenPDF cần hệ thống
font để xử lý chữ. Thiếu gói này, API xuất Excel trả 500 với lỗi `UnsatisfiedLinkError: no
freetype` — lỗi đã thật sự xảy ra trong quá trình làm và mất khá lâu để tìm ra nguyên nhân.

---

## 4. Vì sao frontend cần `try_files` và luật chuyển hướng

React Router xử lý đường dẫn **ở phía trình duyệt**. Chỉ có một file `index.html` thật.

```
Người dùng gõ thẳng https://smartstock.netlify.app/products/5 vào thanh địa chỉ
   |
   v  Máy chủ tìm file /products/5 trên ổ đĩa -> KHÔNG CÓ -> 404
```

Cách xử lý là bảo máy chủ: đường dẫn nào không khớp file thật thì cứ trả `index.html`, để React
Router tự đọc đường dẫn và hiện đúng trang.

```nginx
# nginx.conf
location / {
    try_files $uri $uri/ /index.html;
}
```

```toml
# netlify.toml
[[redirects]]
  from = "/*"
  to = "/index.html"
  status = 200
```

Triệu chứng khi quên bước này rất dễ gây hiểu nhầm: bấm chuyển trang trong ứng dụng thì bình
thường, nhưng **tải lại trang (F5) là 404**.

---

## 5. Ba vấn đề khi frontend và backend khác tên miền

Chạy trên máy cá nhân, Vite proxy che hết. Khi lên thật, frontend ở `*.netlify.app` còn backend
ở `*.onrender.com` — là hai tên miền khác nhau, và ba thứ sau phải cấu hình đúng.

### 5.1. CORS

Trình duyệt chặn gọi API sang tên miền khác trừ khi máy chủ đó cho phép.

```
APP_CORS_ALLOWED_ORIGINS=https://smartstock.netlify.app
```

Phải là địa chỉ **chính xác**, kể cả `https://`, và không có dấu `/` ở cuối.

### 5.2. Cookie refresh token

Cookie mặc định không được gửi kèm sang tên miền khác.

```
APP_COOKIE_SAME_SITE=none
APP_COOKIE_SECURE=true
```

Hai thiết lập này đi **cùng nhau**: trình duyệt chỉ chấp nhận `SameSite=None` khi có kèm
`Secure=true` (tức là chỉ gửi qua HTTPS). Đặt một mà quên cái kia thì trình duyệt lặng lẽ bỏ
cookie — chức năng tự gia hạn phiên hỏng mà không có thông báo lỗi nào.

### 5.3. Gói free của Render "ngủ"

Không có request nào trong 15 phút thì container bị dừng. Request tiếp theo phải chờ 30–60 giây
để khởi động lại.

Đây là hạn chế của gói miễn phí, không phải lỗi phần mềm. Khi demo trước hội đồng, **mở trang
trước 2–3 phút** để đánh thức máy chủ. Ghi chú này nằm ở cả `README.md` và
[../KICH_BAN_DEMO.md](../KICH_BAN_DEMO.md).

---

## 6. Lưu ảnh trên hosting có ổ đĩa tạm

Render dùng ổ đĩa tạm: mỗi lần triển khai lại hoặc khởi động lại là mọi file ghi thêm biến mất.
Ảnh sản phẩm lưu vào `uploads/` sẽ mất sạch.

Cách xử lý là tách phần lưu ảnh ra sau một giao diện:

```java
public interface FileStorageService {
    String store(MultipartFile file);
    void delete(String url);
}
```

`StorageConfig` chọn một trong hai cài đặt:

| Điều kiện | Cài đặt được dùng |
|---|---|
| Có biến `CLOUDINARY_URL` | `CloudinaryFileStorageService` |
| Không có | `LocalFileStorageService` (ghi vào `uploads/`) |

Phần còn lại của mã nguồn không biết và không cần biết đang dùng cách nào.

> Một lỗi đã mắc phải ở đây: ban đầu dùng `@ConditionalOnProperty` để chọn bean. Nhưng vì
> `application.yml` khai báo `cloudinary-url: ${CLOUDINARY_URL:}` nên thuộc tính đó **luôn tồn
> tại** (chỉ là rỗng), khiến bean Cloudinary luôn được tạo và ứng dụng chết lúc khởi động với
> URL rỗng. Cách sửa là viết hẳn một `@Bean` factory kiểm tra chuỗi có rỗng hay không. Bài học:
> `@ConditionalOnProperty` kiểm tra **sự tồn tại** của thuộc tính, không kiểm tra giá trị.

---

## 7. Rà soát bảo mật cuối cùng

| Hạng mục | Cách xử lý trong dự án |
|---|---|
| Bí mật trong mã nguồn | Không có. Toàn bộ qua biến môi trường. `.env` nằm trong `.gitignore` |
| `JWT_SECRET` | Giá trị mặc định chỉ dùng cho phát triển, README ghi rõ phải đổi khi triển khai |
| Mật khẩu | BCrypt, không bao giờ trả về trong bất kỳ API nào |
| SQL injection | Toàn bộ truy vấn tham số hóa (`:param`), không nối chuỗi |
| XSS | React tự thoát chuỗi khi render; không dùng `dangerouslySetInnerHTML` ở đâu |
| Thông điệp lỗi | Không lộ stack trace hay chi tiết kỹ thuật ra ngoài; chi tiết chỉ ghi vào log máy chủ |
| Phân quyền | Kiểm tra ở backend, có 17 test tự động và một thư mục Postman chứng minh |
| Tải file lên | Giới hạn kiểu file và kích thước (2 MB) |
| Đường dẫn không tồn tại | Trả 404 kèm thông điệp tiếng Việt (xem mục 8) |

---

## 8. Một lỗi tìm ra ở giai đoạn này

Trong lúc chạy bộ sưu tập Postman, phát hiện **mọi đường dẫn gõ sai đều trả 500** thay vì 404:

```
GET /api/khong-ton-tai     ->  500 Internal Server Error
DELETE /api/products/      ->  500 Internal Server Error
```

Nguyên nhân: từ Spring 6, khi không controller nào khớp đường dẫn, request rơi xuống bộ xử lý
tài nguyên tĩnh và bộ này ném `NoResourceFoundException` — **không phải** `NoHandlerFoundException`
như các phiên bản trước. `GlobalExceptionHandler` chỉ bắt loại thứ hai, nên loại thứ nhất rơi
vào lưới an toàn cuối cùng và thành 500.

Hậu quả nếu không sửa: người dùng gõ sai địa chỉ thì tưởng hệ thống sập, và log máy chủ đầy
dòng ERROR vô nghĩa khiến lỗi thật bị lẫn vào.

Cách sửa: bắt cả hai loại ngoại lệ, và thêm `ErrorResponseIntegrationTest` với 5 test khóa lại
hành vi đúng của tầng web (404 cho đường dẫn sai, 400 cho tham số sai kiểu, 401 khi chưa đăng
nhập).

Bài học rút ra: bộ sưu tập Postman có một assertion đặt ở **mức collection** —
"không request nào được trả 5xx" — và chính nó phát hiện ra lỗi này. Một kiểm tra chung đơn
giản áp dụng cho mọi request lại tìm ra thứ mà các test chi tiết bỏ sót.

---

## 9. Tài liệu được tạo ở giai đoạn này

| Tài liệu | Dùng cho |
|---|---|
| `docs/diagrams/` | 10 sơ đồ, mỗi sơ đồ có **hai bản**: PlantUML và Mermaid, kèm hướng dẫn xuất PNG |
| `docs/DAC_TA_USE_CASE.md` | 15 use case dạng bảng: tác nhân, tiền điều kiện, luồng chính, luồng thay thế, hậu điều kiện |
| `docs/HUONG_DAN_SU_DUNG.md` | Hướng dẫn cho người dùng cuối, theo từng vai trò, kèm ảnh chụp màn hình |
| `docs/screenshots/capture.ts` | Script Playwright tự chụp 27 màn hình từ dữ liệu demo |
| `docs/TEST_CASES.md` | 56 test case, đánh dấu cái nào đã tự động hóa |
| `docs/postman/` | 86 request có assertion, chạy được bằng Newman |
| `docs/KICH_BAN_DEMO.md` | Kịch bản demo 8 bước kèm lời dẫn và câu hỏi dự kiến |
| `docs/GIA_DINH.md` | Các giả định đã đưa ra và lý do |
| `docs/TRUY_VAN_KIEM_TRA.sql` | Truy vấn kiểm chứng tính nhất quán dữ liệu |
| `docs/BAO_CAO_THUC_TAP.md` | Tài liệu nguồn cho các chương của báo cáo thực tập |

Script chụp màn hình đáng nói riêng: ảnh trong tài liệu hướng dẫn **sinh tự động từ ứng dụng
đang chạy**. Giao diện đổi thì chạy lại một lệnh là ảnh cập nhật, không có chuyện tài liệu mô
tả một màn hình đã không còn tồn tại.

---

## 10. Khái niệm mới, đối chiếu với PHP/Laravel

| Công nghệ | Tương đương bên PHP | Ghi chú |
|---|---|---|
| Dockerfile nhiều tầng | — | PHP không cần biên dịch nên ít dùng |
| Biến môi trường ở hosting | `.env` trên server | Cùng ý tưởng, chỉ khác nơi khai báo |
| Nginx `try_files` | `.htaccess` của Laravel | Cùng mục đích: dồn mọi đường dẫn về một điểm vào |
| `SPRING_PROFILES_ACTIVE` | `APP_ENV` | Chọn bộ cấu hình theo môi trường |
| Newman (Postman CLI) | — | Chạy bộ test API bằng dòng lệnh |
| Playwright | Laravel Dusk | Điều khiển trình duyệt thật |

---

## 11. Câu hỏi hội đồng có thể hỏi

**1. Vì sao chọn Netlify + Render + Aiven mà không dùng một chỗ duy nhất?**

Vì ba dịch vụ này đều có gói miễn phí phù hợp với từng loại công việc, và đây là đồ án sinh
viên không có ngân sách. Netlify mạnh về phục vụ file tĩnh qua CDN — frontend sau khi build chỉ
còn HTML/CSS/JS nên rất hợp. Render chạy được container Docker với Java, là thứ Netlify không
làm. Aiven cho MySQL miễn phí có sao lưu. Đổi lại là ba thứ phải cấu hình liên thông với nhau,
trong đó CORS và cookie là hai chỗ dễ sai nhất, nên README có hẳn một mục hướng dẫn từng bước.

**2. Vì sao phải nhúng biến môi trường thay vì ghi thẳng cấu hình vào mã?**

Vì ba lý do. Thứ nhất là bảo mật: mật khẩu cơ sở dữ liệu và khóa JWT không được nằm trong mã
nguồn, nhất là khi mã nguồn đẩy lên GitHub. Thứ hai là mỗi môi trường cần giá trị khác nhau —
máy cá nhân, máy test, máy thật dùng cơ sở dữ liệu khác nhau. Thứ ba là đổi cấu hình không phải
build lại và triển khai lại. File `.env.example` liệt kê đầy đủ biến cần điền, còn `.env` thật
nằm trong `.gitignore`.

**3. Gói free của Render "ngủ" có ảnh hưởng tới demo không?**

Có, và đã tính trước. Không có request nào trong 15 phút thì container bị dừng, request tiếp
theo phải chờ 30–60 giây. Cách xử lý khi demo là mở trang trước 2–3 phút để đánh thức máy chủ;
điều này ghi rõ ngay ở bước 0 của kịch bản demo. Nếu hội đồng muốn thấy hệ thống chạy mượt
hoàn toàn, có thể demo trên máy cá nhân bằng `docker compose --profile full up -d` thay vì bản
triển khai.

**4. Làm sao biết toàn bộ hệ thống còn chạy đúng sau khi sửa mã?**

Bốn lớp kiểm tra. Thứ nhất là 76 test tự động ở backend, chạy bằng `.\mvnw test`, trong đó có
test bất biến tồn kho, test đồng thời và test phân quyền; bộ test này chạy được cả trên H2 lẫn
MySQL thật. Thứ hai là `npm run typecheck` và `npm run lint` ở frontend. Thứ ba là bộ sưu tập
Postman chạy bằng Newman kiểm tra ở mức HTTP. Thứ tư là file
`docs/TRUY_VAN_KIEM_TRA.sql` để đối chiếu trực tiếp trên dữ liệu. Quy ước trong `CLAUDE.md` ghi
rõ: sửa `InventoryService` thì bắt buộc chạy lại toàn bộ test trước khi commit.

**5. Nếu phải mở rộng hệ thống thì phần nào khó nhất?**

Phần lõi kho. Mọi thứ khác chỉ là giao diện quanh nó. Cụ thể, nếu phải chuyển từ bình quân gia
quyền sang FIFO thì phải thêm bảng lô hàng, sửa logic trừ tồn theo lô, và sửa cách tính giá vốn
xuất — ảnh hưởng tới cả báo cáo lẫn dữ liệu lịch sử. Ngược lại, thêm một báo cáo mới hay một
màn hình danh mục mới thì rất nhanh vì đã có khuôn sẵn. Kiến trúc hiện tại cố ý tập trung toàn
bộ phần khó vào một lớp duy nhất là `InventoryService`, để khi phải sửa thì biết chính xác chỗ
cần sửa và chỗ cần chạy lại test.

---

## 12. Liên kết

- Giai đoạn trước: [07-mo-rong.md](07-mo-rong.md)
- Hướng dẫn triển khai đầy đủ: [../../README.md](../../README.md)
- Kịch bản demo: [../KICH_BAN_DEMO.md](../KICH_BAN_DEMO.md)
- Giả định và hạn chế: [../GIA_DINH.md](../GIA_DINH.md)
