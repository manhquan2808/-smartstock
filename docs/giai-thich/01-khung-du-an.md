# Giai đoạn 1 — Dựng khung dự án

> Tài liệu này viết cho người đã quen PHP (Laravel) và đang chuyển sang Java (Spring Boot) + React.
> Mỗi khái niệm mới đều có một dòng đối chiếu với thứ tương đương bên PHP.

---

## 1. Mục tiêu của giai đoạn

Chưa viết nghiệp vụ nào. Mục tiêu duy nhất là có một bộ khung **chạy được** để các giai đoạn
sau chỉ việc thêm chức năng vào:

- Một thư mục `backend/` chạy được bằng một lệnh, mở được Swagger.
- Một thư mục `frontend/` chạy được bằng một lệnh, hiện được layout có menu bên trái.
- MySQL và một hộp thư ảo chạy bằng Docker, không phải cài thủ công vào máy.
- `CLAUDE.md` và `docs/SPEC.md` để quy ước và yêu cầu không nằm trong đầu một người.

Tiêu chí hoàn thành: `docker compose --profile dev up -d` + backend + frontend đều chạy,
Swagger mở được ở <http://localhost:8080/swagger-ui.html>.

---

## 2. Các file chính và vai trò

### Gốc dự án

| File | Vai trò |
|---|---|
| `docker-compose.yml` | Khai báo MySQL 8.4 và Mailpit. Có hai profile: `dev` (chỉ hạ tầng) và `full` (chạy cả backend + frontend trong container) |
| `.env.example` | Danh sách biến môi trường cần có. Copy thành `.env` rồi điền. **`.env` không bao giờ commit** |
| `.gitignore` | Loại `target/`, `node_modules/`, `.env`, ảnh upload |
| `CLAUDE.md` | Quy ước dự án: lệnh thường dùng, cấu trúc thư mục, các quy tắc nghiệp vụ bắt buộc |
| `docs/SPEC.md` | Bản đặc tả yêu cầu, giữ nguyên để sau này đối chiếu "đã làm đúng yêu cầu chưa" |

### Backend

| File | Vai trò |
|---|---|
| `backend/pom.xml` | Khai báo thư viện (tương đương `composer.json`) |
| `backend/mvnw`, `backend/mvnw.cmd`, `backend/.mvn/` | Maven Wrapper: cho phép build mà **không cần cài Maven** vào máy, và bảo đảm mọi người dùng đúng một phiên bản Maven |
| `src/main/resources/application.yml` | Cấu hình chung (tương đương `config/*.php` của Laravel) |
| `src/main/resources/application-dev.yml` | Cấu hình riêng khi chạy dev |
| `config/OpenApiConfig.java` | Khai báo thông tin cho Swagger UI |
| `config/WebConfig.java` | CORS và nơi phục vụ file ảnh đã upload |
| `config/AppProperties.java` | Gom các thiết lập riêng của ứng dụng (JWT, cookie, mail, kho ảnh) thành một đối tượng có kiểu |
| `common/BaseEntity.java`, `common/AuditableEntity.java` | Lớp cha cho entity: `id`, `createdAt`, `updatedAt`, `createdBy`, `updatedBy` |
| `common/GlobalExceptionHandler.java` | Bắt mọi ngoại lệ, đổi thành JSON lỗi thống nhất với **thông điệp tiếng Việt** |
| `common/PageResponse.java` | Khuôn dạng phân trang trả về frontend |

### Frontend

| File | Vai trò |
|---|---|
| `frontend/package.json` | Thư viện và script (`npm run dev`, `npm run build`...) |
| `frontend/vite.config.ts` | Cấu hình Vite: alias `@` trỏ vào `src/`, và proxy `/api` sang backend |
| `frontend/src/main.tsx` | Điểm khởi động: bọc app bằng các provider |
| `frontend/src/App.tsx` | Khai báo toàn bộ đường dẫn (routing) |
| `frontend/src/components/AppLayout.tsx` | Layout chính: menu bên trái, thanh trên, vùng nội dung |
| `frontend/src/api/client.ts` | Một instance axios dùng chung cho mọi lời gọi API |
| `frontend/src/utils/format.ts` | Định dạng số, tiền, ngày theo kiểu Việt Nam |

---

## 3. Luồng xử lý một request tiêu biểu

Giai đoạn này chưa có nghiệp vụ, nên lấy ví dụ đơn giản nhất: trình duyệt gọi một API kiểm tra
sức khỏe hệ thống.

```
Trình duyệt (http://localhost:5173)
   |
   |  fetch("/api/...")  — địa chỉ TƯƠNG ĐỐI, cùng gốc với trang web
   v
Vite dev server (cổng 5173)
   |  thấy đường dẫn bắt đầu bằng /api -> chuyển tiếp sang backend
   v
Spring Boot (cổng 8080)
   |
   v  DispatcherServlet: tìm controller nào khớp đường dẫn
Controller  --->  Service  --->  Repository  --->  MySQL
   |
   v  trả về đối tượng Java
Jackson: đổi đối tượng Java thành JSON
   |
   v
Trình duyệt nhận JSON
```

**Vì sao cần proxy ở Vite?** Nếu frontend gọi thẳng `http://localhost:8080`, trình duyệt coi đó
là tên miền khác (khác cổng cũng là khác) và bắt backend phải khai báo CORS cho phép. Khi
dùng proxy, trình duyệt chỉ thấy một địa chỉ duy nhất là `localhost:5173` nên không vướng CORS.
Cách này cũng giống hệt lúc triển khai thật, khi frontend và backend đứng sau cùng một tên miền.

Trong `vite.config.ts` có một chi tiết dễ bỏ sót: proxy **xóa header `origin`** trước khi
chuyển tiếp. Lý do: nếu 5173 đã bị chiếm, Vite tự nhảy sang 5174, lúc đó proxy gửi kèm
`Origin: http://localhost:5174` và danh sách CORS của backend (chỉ cho phép 5173) sẽ từ chối.
Xóa header này giúp backend coi đó là request cùng gốc.

---

## 4. Khái niệm mới, đối chiếu với PHP/Laravel

| Java / Spring Boot | Tương đương bên PHP/Laravel | Giải thích ngắn |
|---|---|---|
| Maven + `pom.xml` | Composer + `composer.json` | Quản lý thư viện. Maven thêm việc **biên dịch** vì Java là ngôn ngữ biên dịch |
| `./mvnw` (Maven Wrapper) | — (PHP không cần) | Script nhỏ tự tải đúng phiên bản Maven. Nhờ nó, máy mới chỉ cần có Java là build được |
| `target/` | `vendor/` + file biên dịch | Thư mục kết quả build, không commit |
| `@RestController` | Controller trong Laravel | Lớp nhận request HTTP |
| `@Service` | Service class | Nơi chứa nghiệp vụ |
| `@Repository` + Spring Data JPA | Eloquent Model | Truy cập cơ sở dữ liệu |
| Dependency Injection qua constructor | Service Container của Laravel | Spring tự tạo và "tiêm" đối tượng cần thiết vào constructor |
| `application.yml` | `config/*.php` + `.env` | Cấu hình. Spring đọc biến môi trường ngay trong file yml bằng cú pháp `${TEN_BIEN:gia_tri_mac_dinh}` |
| `@RestControllerAdvice` | `App\Exceptions\Handler` | Nơi bắt lỗi tập trung cho toàn ứng dụng |
| Swagger / springdoc-openapi | Scribe, L5-Swagger | Tự sinh tài liệu API từ mã nguồn |
| Vite | Laravel Mix / Vite của Laravel | Đóng gói frontend. Vite khởi động nhanh vì không bundle lúc dev |
| TanStack Query | — (gần nhất là Inertia + cache tự viết) | Lớp quản lý dữ liệu lấy từ server: tự cache, tự tải lại, tự xử lý trạng thái loading/error |

### Một điểm khác biệt về tư duy đáng chú ý

Trong Laravel, `php artisan serve` chạy và mỗi request là một tiến trình mới: biến toàn cục
không giữ lại giữa các request. Spring Boot thì ngược lại: ứng dụng là **một tiến trình sống
lâu**, các `@Service` được tạo **một lần** và dùng lại cho mọi request (singleton).

Hệ quả thực tế: **không bao giờ lưu dữ liệu của một request vào thuộc tính (field) của
service**, vì request khác sẽ nhìn thấy dữ liệu đó. Dữ liệu theo request phải truyền qua tham
số của phương thức.

---

## 5. Câu hỏi hội đồng có thể hỏi

**1. Vì sao chọn Spring Boot mà không dùng tiếp PHP/Laravel?**

Yêu cầu của đề tài là hệ thống quản lý kho nhiều chi nhánh, trong đó việc nhiều người cùng
duyệt phiếu trên cùng một sản phẩm phải được xử lý đúng. Spring Boot cho phép quản lý giao dịch
bằng `@Transactional` và khóa dòng cơ sở dữ liệu một cách rõ ràng ngay trong tầng service, và
Java có hệ thống kiểu tĩnh giúp phát hiện sai sót ngay lúc biên dịch thay vì lúc chạy. Ngoài ra
đây cũng là cơ hội học công nghệ mới trong kỳ thực tập. Laravel vẫn làm được việc này, nhưng
lựa chọn ở đây nghiêng về mục tiêu học tập cộng với sự chặt chẽ về kiểu dữ liệu — rất quan
trọng với dữ liệu tiền và số lượng.

**2. Docker Compose ở đây dùng để làm gì? Có bắt buộc không?**

Dùng để chạy MySQL và hộp thư ảo Mailpit mà không phải cài chúng vào máy. Không bắt buộc: nếu
máy đã có MySQL thì chỉ cần sửa biến `SPRING_DATASOURCE_URL`. Lý do chia hai profile là vì máy
phát triển chỉ có 8 GB RAM: profile `dev` chỉ chạy hạ tầng (~600 MB), còn profile `full` chạy
tất cả trong container, dùng khi cần demo giống môi trường thật.

**3. Mailpit là gì, sao không gửi email thật khi phát triển?**

Mailpit là một SMTP server giả: nó nhận email nhưng không gửi đi đâu, chỉ hiển thị trên giao
diện web ở cổng 8025. Nhờ vậy thử chức năng quên mật khẩu được bao nhiêu lần cũng được mà
không spam hộp thư thật và không cần cấu hình Gmail. Khi triển khai thật mới đổi sang SMTP của
Gmail bằng App Password.

**4. Tại sao phải có `CLAUDE.md` và `docs/SPEC.md` ngay từ giai đoạn 1?**

`SPEC.md` giữ lại yêu cầu gốc để về sau còn đối chiếu "đã làm đúng chưa", tránh việc làm lệch
dần theo trí nhớ. `CLAUDE.md` ghi các quy ước và **quy tắc nghiệp vụ bắt buộc** — ví dụ "chỉ
`InventoryService` được sửa tồn kho". Viết trước thì mọi mã nguồn sau đó đều theo một chuẩn;
viết sau thì phải đi sửa lại rất nhiều chỗ.

**5. Maven Wrapper giải quyết vấn đề gì?**

Nó bảo đảm ai clone về cũng build bằng đúng Maven 3.9.9, và không cần cài Maven thủ công — chỉ
cần có Java. Trước khi có nó, lệnh `.\mvnw` ghi trong README sẽ báo "không tìm thấy file", và
người khác phải tự cài Maven, có thể là phiên bản khác dẫn tới lỗi khó hiểu.

---

## 6. Liên kết

- Giai đoạn tiếp theo: [02-co-so-du-lieu.md](02-co-so-du-lieu.md)
- Quy ước dự án: [../../CLAUDE.md](../../CLAUDE.md)
- Sơ đồ kiến trúc: [../diagrams/kien-truc-he-thong.puml](../diagrams/kien-truc-he-thong.puml)
