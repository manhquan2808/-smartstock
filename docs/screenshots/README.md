# Ảnh chụp màn hình

Thư mục này chứa script tự chụp toàn bộ màn hình của SmartStock từ dữ liệu demo,
để ảnh trong báo cáo và trong [HUONG_DAN_SU_DUNG.md](../HUONG_DAN_SU_DUNG.md)
luôn khớp với phiên bản mã hiện tại.

| File | Vai trò |
|---|---|
| `capture.ts` | Script Playwright: đăng nhập, mở từng trang, chụp ảnh |
| `package.json` | Thư viện riêng cho script, **không dính vào** dependencies của frontend |
| `img/` | Ảnh sinh ra, **có commit** để tài liệu hướng dẫn không bị vỡ ảnh |

## 1. Chuẩn bị

Cần backend + frontend đang chạy với **dữ liệu demo**, vì script dựa vào các
tài khoản `admin` / `nhanvien` và vào việc danh sách phiếu không rỗng.

```powershell
# Cửa sổ 1: hạ tầng
docker compose --profile dev up -d

# Cửa sổ 2: backend kèm dữ liệu demo
cd backend
.\mvnw spring-boot:run -D"spring-boot.run.profiles=demo"

# Cửa sổ 3: frontend
cd frontend
npm run dev
```

## 2. Cài thư viện cho script (chỉ lần đầu)

```powershell
cd docs\screenshots
npm install
```

Lệnh `npm install` tự chạy `playwright install chromium` để tải trình duyệt
(khoảng 150 MB, chỉ tải một lần cho cả máy).

## 3. Chụp ảnh

```powershell
cd docs\screenshots
npm run capture
```

Ảnh được lưu vào `docs/screenshots/img/`.

Script in ra từng ảnh đã chụp và kết thúc bằng dòng tổng kết. Nếu có ảnh lỗi,
script thoát với mã khác 0 và in rõ màn hình nào lỗi, để không vô tình dán ảnh
cũ vào báo cáo.

## 4. Khi frontend chạy ở cổng khác

Vite nhảy sang cổng 5174 nếu 5173 đã bị chiếm. Truyền địa chỉ thật qua biến
môi trường:

```powershell
$env:SMARTSTOCK_URL = "http://localhost:5174"
npm run capture
```

Đổi nơi lưu ảnh:

```powershell
$env:SMARTSTOCK_OUT = "D:\bao-cao\hinh-anh"
npm run capture
```

## 5. Danh sách ảnh

Chụp bằng tài khoản `admin` (thấy đầy đủ chức năng):

| File | Màn hình |
|---|---|
| `01-dang-nhap.png` | Đăng nhập |
| `02-dashboard.png` | Tổng quan (chụp trọn trang, có biểu đồ) |
| `03-ton-kho.png` | Tồn kho |
| `04-ton-kho-sap-het.png` | Tồn kho, đã lọc hàng sắp hết |
| `05-the-kho.png` | Thẻ kho |
| `06-san-pham.png` | Danh sách sản phẩm |
| `07-san-pham-them-moi.png` | Form thêm sản phẩm |
| `08-loai-hang.png` | Loại hàng |
| `09-nha-cung-cap.png` | Nhà cung cấp |
| `10-phieu-nhap-danh-sach.png` | Danh sách phiếu nhập |
| `11-phieu-nhap-lap-moi.png` | Lập phiếu nhập |
| `12-phieu-nhap-chi-tiet.png` | Chi tiết phiếu nhập (chụp trọn trang) |
| `13-phieu-xuat-danh-sach.png` | Danh sách phiếu xuất |
| `14-phieu-xuat-lap-moi.png` | Lập phiếu xuất |
| `15-kiem-ke-danh-sach.png` | Danh sách đợt kiểm kê |
| `16-goi-y-nhap-hang.png` | Gợi ý nhập hàng |
| `17-bao-cao.png` | Báo cáo (chụp trọn trang) |
| `18-in-ma-vach.png` | In nhãn mã vạch |
| `19-nguoi-dung.png` | Quản lý người dùng |
| `20-kho-chi-nhanh.png` | Kho / chi nhánh |
| `21-nhat-ky-hoat-dong.png` | Nhật ký hoạt động |
| `22-cau-hinh.png` | Cấu hình hệ thống |
| `23-thong-bao.png` | Thông báo |
| `24-ho-so-ca-nhan.png` | Hồ sơ cá nhân |
| `25-dien-thoai-ton-kho.png` | Tồn kho ở khổ điện thoại 390x844 |

Chụp bằng tài khoản `nhanvien` (bằng chứng cho phần phân quyền):

| File | Ý nghĩa |
|---|---|
| `staff-ton-kho-khong-co-gia-von.png` | Cùng trang tồn kho nhưng **không có** cột giá vốn và giá trị tồn |
| `staff-menu-bi-an-bot.png` | Menu thiếu các mục Người dùng, Nhật ký, Cấu hình |

Hai ảnh `staff-*` nên đặt cạnh ảnh `03-ton-kho.png` trong báo cáo: đó là cách
chứng minh phân quyền trực quan nhất mà không cần giải thích dài.

## 6. Khi thêm màn hình mới

Mở `capture.ts`, thêm một phần tử vào `ADMIN_SHOTS`:

```ts
{ name: '27-man-hinh-moi', path: '/duong-dan', waitFor: 'Chữ xuất hiện trên trang' },
```

`waitFor` là bắt buộc trên mọi trang có bảng hoặc biểu đồ, nếu không ảnh sẽ
chụp lúc dữ liệu chưa về và chỉ thấy khung xương.
