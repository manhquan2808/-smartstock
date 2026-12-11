# Giai đoạn 3 — Xác thực và phân quyền

---

## 1. Mục tiêu của giai đoạn

Làm xong phần "ai là ai và được làm gì", vì mọi chức năng sau đó đều dựa vào nó:

- Đăng nhập, làm mới phiên, đăng xuất.
- Quên mật khẩu / đặt lại qua email, đổi mật khẩu.
- Quản lý người dùng, gán kho, khóa / mở khóa tài khoản, hồ sơ cá nhân.
- Phân quyền **hai tầng**: theo vai trò và theo kho được gán.

Tiêu chí hoàn thành: test phân quyền pass, và email đặt lại mật khẩu hiện ra trong Mailpit.

---

## 2. Các file chính và vai trò

| File | Vai trò |
|---|---|
| `security/SecurityConfig.java` | Cấu hình Spring Security: đường dẫn nào công khai, đường dẫn nào cần đăng nhập, cách trả lỗi 401/403 bằng JSON tiếng Việt |
| `security/JwtService.java` | Tạo và kiểm tra JWT. Giữ hạn token: access 15 phút, refresh 7 ngày |
| `security/JwtAuthenticationFilter.java` | Chạy trước mọi request: đọc header `Authorization`, xác thực token, đặt thông tin người dùng vào ngữ cảnh bảo mật |
| `security/AppUserDetails.java` | Thông tin người đăng nhập mà Spring Security giữ trong suốt request: id, vai trò, **danh sách kho được gán** |
| `security/AppUserDetailsService.java` | Nạp người dùng từ cơ sở dữ liệu theo tên đăng nhập |
| `security/WarehouseAccessGuard.java` | **Kiểm tra quyền theo kho.** Gọi ở mọi service có tham số `warehouseId` |
| `security/SecurityUtils.java` | Lấy nhanh người dùng hiện tại ở bất cứ đâu trong tầng service |
| `auth/AuthController.java` + `AuthService.java` | Các API đăng nhập, refresh, logout, quên/đặt lại/đổi mật khẩu |
| `auth/RefreshToken.java` + `RefreshTokenRepository.java` | Lưu refresh token đã **băm SHA-256** trong cơ sở dữ liệu |
| `auth/PasswordResetToken.java` | Mã đặt lại mật khẩu, hạn 30 phút, dùng một lần |
| `user/UserService.java`, `UserController.java` | Quản lý người dùng, gán kho, khóa / mở khóa |
| `user/ProfileController.java` | Hồ sơ cá nhân (không đổi được vai trò và kho của chính mình) |
| `mail/MailService.java` | Gửi email bất đồng bộ |

Phía frontend:

| File | Vai trò |
|---|---|
| `contexts/AuthContext.tsx` | Giữ thông tin người đăng nhập, cung cấp hàm `login` / `logout` cho toàn ứng dụng |
| `api/client.ts` | Gắn token vào mọi request; khi gặp 401 thì **tự gọi refresh một lần rồi thử lại** |
| `components/ProtectedRoute.tsx` | Chặn vào trang khi chưa đăng nhập hoặc không đủ vai trò |

---

## 3. Luồng xử lý: đăng nhập rồi gọi một API

### 3.1. Đăng nhập

```
Người dùng nhập tên và mật khẩu, bấm Đăng nhập
   |
   v
POST /api/auth/login  { username, password }
   |
   v  AuthService.login()
1. Tìm người dùng theo username
2. So mật khẩu bằng BCrypt (passwordEncoder.matches)
3. Sai  -> tăng failed_login_attempts, trả 401 với thông điệp CHUNG CHUNG
   Đúng -> đặt lại bộ đếm về 0, ghi last_login_at
4. Tạo ACCESS token  (JWT, 15 phút, chứa id + vai trò + danh sách kho)
5. Tạo REFRESH token (chuỗi ngẫu nhiên, 7 ngày)
   - Băm SHA-256 rồi mới lưu vào bảng refresh_tokens
   - Chuỗi gốc đặt vào cookie HttpOnly
   |
   v
Phản hồi:
   Body   : { accessToken, expiresInSeconds, user: { ... } }
   Cookie : refresh_token=<chuỗi gốc>; HttpOnly; SameSite; Secure
```

Frontend giữ access token **trong bộ nhớ JavaScript** (biến trong React context), **không** lưu
vào `localStorage`.

### 3.2. Gọi một API bất kỳ sau đó

```
GET /api/inventory      Header: Authorization: Bearer <access token>
   |
   v  JwtAuthenticationFilter
1. Đọc token từ header
2. Kiểm tra chữ ký và hạn dùng
3. Dựng AppUserDetails (id, vai trò, danh sách kho) đặt vào SecurityContext
   |
   v  Controller: @PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
   |              -> không đủ vai trò thì dừng tại đây với 403
   v  Service: warehouseAccessGuard.requireAccess(warehouseId)
   |              -> không được gán kho này thì dừng với 403
   v  Repository -> MySQL
```

### 3.3. Khi access token hết hạn (sau 15 phút)

```
Request bất kỳ -> 401
   |
   v  Interceptor trong api/client.ts
1. Gọi POST /api/auth/refresh (không cần body, cookie tự được gửi kèm)
2. Server đọc cookie, băm SHA-256, tra bảng refresh_tokens
3. Hợp lệ -> thu hồi token cũ, cấp token mới (xoay vòng), trả access token mới
4. Interceptor gửi lại request ban đầu với token mới
   |
   v  Người dùng không hề biết chuyện gì vừa xảy ra
```

Nếu refresh cũng thất bại (hết hạn 7 ngày, hoặc đã đăng xuất), frontend đưa về màn hình đăng
nhập.

Điểm kỹ thuật đáng chú ý: khi token hết hạn, thường có **nhiều** request cùng lúc nhận 401.
`api/client.ts` dùng một hàng đợi để chỉ gọi refresh **một lần duy nhất**, các request còn lại
chờ kết quả đó rồi thử lại. Nếu không, 5 request song song sẽ gọi refresh 5 lần, và do cơ chế
xoay vòng token, 4 trong số đó sẽ thất bại và đá người dùng ra ngoài.

---

## 4. Ba quyết định bảo mật và lý do

### 4.1. Access token trong bộ nhớ, refresh token trong cookie HttpOnly

| Nơi lưu | Rủi ro |
|---|---|
| `localStorage` | JavaScript đọc được → một lỗ hổng XSS là mất token |
| Biến trong bộ nhớ | Mất khi tải lại trang, nhưng XSS khó lấy hơn nhiều |
| Cookie HttpOnly | **JavaScript không đọc được**, kể cả mã độc chèn vào trang |

Cách dùng ở đây kết hợp cả hai: token ngắn hạn (15 phút) nằm trong bộ nhớ và biến mất khi tải
lại trang; token dài hạn (7 ngày) nằm trong cookie HttpOnly để tự đăng nhập lại.

### 4.2. Refresh token được băm trước khi lưu

Bảng `refresh_tokens` chỉ lưu `SHA-256(token)`. Nếu cơ sở dữ liệu bị lộ, kẻ tấn công không dùng
được các token trong đó — giống hệt lý do không lưu mật khẩu dạng rõ.

Mỗi lần refresh, token cũ bị thu hồi và cấp token mới (**rotation**). Nhờ vậy nếu một token bị
đánh cắp và dùng lại sau khi chủ nhân đã refresh, nó đã không còn giá trị.

### 4.3. Mật khẩu băm bằng BCrypt

BCrypt tự sinh "muối" cho từng mật khẩu và cố tình chạy chậm, khiến việc dò bằng từ điển trở
nên quá tốn kém. Không bao giờ dùng MD5 hay SHA-1 cho mật khẩu: chúng được thiết kế để chạy
**nhanh**, đúng thứ kẻ tấn công cần.

---

## 5. Phân quyền hai tầng

Chỉ kiểm tra vai trò là không đủ. Một quản lý kho Hà Nội và một quản lý kho TP.HCM có **cùng**
vai trò `MANAGER` nhưng không được xem dữ liệu của nhau.

```java
// Tầng 1 - vai trò, kiểm tra ở controller
@PreAuthorize("hasAnyRole('ADMIN','MANAGER')")
public DocumentDetailResponse approve(@PathVariable Long id) { ... }

// Tầng 2 - kho được gán, kiểm tra ở service
warehouseAccessGuard.requireAccess(receipt.getWarehouse().getId());
```

Vì sao tầng 2 phải nằm ở **service** chứ không phải controller? Vì nhiều khi id kho không có
trong tham số request: ví dụ API duyệt phiếu chỉ nhận `id` của phiếu, phải tra cơ sở dữ liệu
mới biết phiếu đó thuộc kho nào.

### Tầng thứ ba, ít ai nghĩ tới: lọc dữ liệu trả về

Nhân viên kho vẫn xem được trang tồn kho, nhưng **không được thấy giá vốn**. Việc này làm ở
service lúc dựng DTO:

```java
// Trong service, khi dựng dữ liệu trả về
BigDecimal avgCost = canViewAmount() ? inventory.getAvgCost() : null;
```

Giao diện cũng ẩn cột đó, nhưng ẩn ở giao diện chỉ là cho gọn mắt. Người dùng vẫn có thể mở
Swagger hoặc dùng `curl` gọi thẳng API. Vì dữ liệu bị cắt ngay từ backend nên họ cũng không lấy
được gì. Có 17 test trong `PermissionIntegrationTest` khóa lại hành vi này.

---

## 6. Khái niệm mới, đối chiếu với PHP/Laravel

| Java / Spring Security | Tương đương Laravel | Khác biệt |
|---|---|---|
| JWT (không trạng thái) | Session + cookie (có trạng thái) | Server không lưu phiên. Token tự mang đủ thông tin, server chỉ kiểm tra chữ ký |
| `SecurityFilterChain` | Middleware `auth` | Chuỗi filter chạy trước controller |
| `@PreAuthorize` | `->middleware('role:admin')` hoặc Gate/Policy | Chú thích ngay trên phương thức |
| `SecurityContextHolder` | `auth()->user()` | Lưu trong `ThreadLocal`, chỉ sống trong một request |
| `PasswordEncoder` (BCrypt) | `Hash::make()` / `Hash::check()` | Cùng thuật toán BCrypt |
| `UserDetailsService` | `Auth` provider | Spring gọi để nạp người dùng khi cần |
| `@Async` cho gửi mail | Queue job | `@Async` chạy ở luồng khác trong **cùng** tiến trình; Laravel queue cần worker riêng |

### Vì sao chọn JWT mà không dùng session?

Vì frontend (Netlify) và backend (Render) nằm trên **hai tên miền khác nhau**. Cookie session
giữa hai tên miền khác nhau vướng nhiều quy định của trình duyệt về bên thứ ba. JWT gửi qua
header `Authorization` không gặp vấn đề đó.

Đổi lại, JWT có một nhược điểm thật: **không thu hồi ngay được**. Khóa một tài khoản thì access
token của họ vẫn dùng được tới khi hết 15 phút. Dự án chấp nhận điều này, và bù lại bằng cách
để hạn access token ngắn, đồng thời thu hồi refresh token ngay lập tức nên sau 15 phút là hết
đường vào.

---

## 7. Câu hỏi hội đồng có thể hỏi

**1. Vì sao không lưu token vào localStorage cho tiện?**

Vì JavaScript đọc được `localStorage`. Nếu trang web dính lỗ hổng XSS, mã độc lấy token và mạo
danh người dùng. Ở đây access token chỉ nằm trong bộ nhớ của React (mất khi tải lại trang), còn
refresh token nằm trong cookie `HttpOnly` mà JavaScript không đọc được. Tải lại trang thì mất
access token, nhưng ứng dụng tự gọi refresh để lấy token mới, nên người dùng không thấy phiền.

**2. Hệ thống chống dò mật khẩu bằng cách nào?**

Ba lớp. Thứ nhất, thông điệp lỗi đăng nhập luôn chung chung, không nói rõ "sai mật khẩu" hay
"không có tài khoản này", để kẻ tấn công không dò được danh sách tên đăng nhập. Thứ hai, hệ
thống đếm số lần đăng nhập sai liên tiếp (`failed_login_attempts`) và khóa tài khoản khi vượt
ngưỡng cấu hình. Thứ ba, BCrypt cố tình chậm nên mỗi lần thử đều tốn thời gian đáng kể, dò hàng
loạt là không khả thi.

**3. Nếu giao diện ẩn nút Duyệt rồi thì cần kiểm tra ở backend nữa không?**

Cần, và đó mới là lớp bảo vệ thật. Giao diện chạy trên máy người dùng, ai cũng mở được công cụ
nhà phát triển, sửa mã JavaScript hoặc gọi thẳng API bằng Postman. Ẩn nút chỉ để màn hình gọn
gàng. Trong dự án này, mỗi API duyệt phiếu đều có `@PreAuthorize` kiểm tra vai trò và
`warehouseAccessGuard` kiểm tra kho. Bộ sưu tập Postman có hẳn một thư mục chứng minh: đăng
nhập bằng tài khoản nhân viên rồi gọi thẳng API duyệt phiếu, kết quả là 403.

**4. Làm sao bảo đảm nhân viên kho không xem được giá vốn?**

Việc che giá vốn làm ở **backend**, trong tầng service, ngay lúc dựng DTO trả về: nếu vai trò là
STAFF thì các trường `avgCost`, `stockValue`, `totalStockValue` được gán `null`. Giao diện chỉ
ẩn cột cho gọn. Nghĩa là dù nhân viên gọi API trực tiếp qua Swagger hay curl, dữ liệu nhận được
cũng không có giá vốn. Có 17 test tự động trong `PermissionIntegrationTest` kiểm tra điều này
ở mức service, và một thư mục Postman kiểm tra ở mức HTTP.

**5. Vì sao refresh token phải xoay vòng mỗi lần dùng?**

Để giới hạn thiệt hại nếu token bị đánh cắp. Khi chủ nhân dùng refresh token, hệ thống thu hồi
nó và cấp cái mới. Token cũ trong tay kẻ tấn công lập tức vô giá trị. Nếu kẻ tấn công dùng
trước, chủ nhân sẽ bị đăng xuất bất thường — một dấu hiệu bất thường có thể phát hiện được, tốt
hơn là cả hai cùng dùng một token mãi mà không ai biết.

---

## 8. Liên kết

- Giai đoạn trước: [02-co-so-du-lieu.md](02-co-so-du-lieu.md)
- Giai đoạn tiếp theo: [04-danh-muc.md](04-danh-muc.md)
- Bảng phân quyền chi tiết: [../SPEC.md](../SPEC.md)
