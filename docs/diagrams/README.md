# Sơ đồ hệ thống SmartStock

Mỗi sơ đồ có **hai bản** với nội dung tương đương:

| Sơ đồ | PlantUML | Mermaid |
|---|---|---|
| Use case tổng quát | [use-case-tong-quat.puml](use-case-tong-quat.puml) | [mermaid/use-case-tong-quat.mmd](mermaid/use-case-tong-quat.mmd) |
| Use case chi tiết - nhập kho | [use-case-chi-tiet-nhap-kho.puml](use-case-chi-tiet-nhap-kho.puml) | [mermaid/use-case-chi-tiet-nhap-kho.mmd](mermaid/use-case-chi-tiet-nhap-kho.mmd) |
| Use case chi tiết - xuất kho | [use-case-chi-tiet-xuat-kho.puml](use-case-chi-tiet-xuat-kho.puml) | [mermaid/use-case-chi-tiet-xuat-kho.mmd](mermaid/use-case-chi-tiet-xuat-kho.mmd) |
| Hoạt động - nhập kho | [activity-nhap-kho.puml](activity-nhap-kho.puml) | [mermaid/activity-nhap-kho.mmd](mermaid/activity-nhap-kho.mmd) |
| Hoạt động - xuất kho | [activity-xuat-kho.puml](activity-xuat-kho.puml) | [mermaid/activity-xuat-kho.mmd](mermaid/activity-xuat-kho.mmd) |
| Hoạt động - kiểm kê | [activity-kiem-ke.puml](activity-kiem-ke.puml) | [mermaid/activity-kiem-ke.mmd](mermaid/activity-kiem-ke.mmd) |
| Sequence - lập và duyệt phiếu nhập | [sequence-lap-va-duyet-phieu-nhap.puml](sequence-lap-va-duyet-phieu-nhap.puml) | [mermaid/sequence-lap-va-duyet-phieu-nhap.mmd](mermaid/sequence-lap-va-duyet-phieu-nhap.mmd) |
| Sequence - xuất kho và kiểm tra tồn | [sequence-xuat-kho-kiem-tra-ton.puml](sequence-xuat-kho-kiem-tra-ton.puml) | [mermaid/sequence-xuat-kho-kiem-tra-ton.mmd](mermaid/sequence-xuat-kho-kiem-tra-ton.mmd) |
| Thực thể - quan hệ (ERD) | [erd.puml](erd.puml) | [mermaid/erd.mmd](mermaid/erd.mmd) |
| Kiến trúc hệ thống | [kien-truc-he-thong.puml](kien-truc-he-thong.puml) | [mermaid/kien-truc-he-thong.mmd](mermaid/kien-truc-he-thong.mmd) |

Nên dán sơ đồ nào vào báo cáo: xem gợi ý ở cuối file này.

---

## 1. Xuất PNG từ bản Mermaid (cách đơn giản nhất)

### 1.1. Không cài gì - dùng trình soạn trực tuyến

1. Mở <https://mermaid.live>
2. Mở file `.mmd`, copy toàn bộ nội dung, dán vào ô bên trái.
3. Bấm **Actions → PNG** (hoặc SVG nếu cần ảnh nét khi in khổ lớn).

### 1.2. Xuất bằng dòng lệnh (PowerShell)

```powershell
# Cài một lần (cần Node.js 20+; gói này tự tải Chromium khoảng 150 MB)
npm install -g @mermaid-js/mermaid-cli

cd docs\diagrams\mermaid

# Xuất một sơ đồ
mmdc -i erd.mmd -o erd.png -b white -s 2

# Xuất toàn bộ sơ đồ trong thư mục
Get-ChildItem *.mmd | ForEach-Object {
  mmdc -i $_.Name -o ($_.BaseName + ".png") -b white -s 2
}
```

Giải thích tham số:

| Tham số | Ý nghĩa |
|---|---|
| `-b white` | nền trắng, tránh nền trong suốt khi dán vào Word |
| `-s 2` | phóng 2 lần cho chữ không bị rỗ khi in |
| `-o ten.svg` | đổi đuôi thành `.svg` nếu muốn ảnh vector |

### 1.3. Xem trực tiếp trong VS Code

Cài extension **Markdown Preview Mermaid Support** hoặc **Mermaid Editor**, mở file `.mmd` rồi bấm xem trước. Extension Mermaid Editor có nút xuất PNG/SVG.

---

## 2. Xuất PNG từ bản PlantUML

### 2.1. Không cài gì - dùng trình soạn trực tuyến

Mở <https://www.plantuml.com/plantuml/uml/> hoặc <https://plantuml-editor.kkeisuke.com>, dán nội dung file `.puml`, bấm tải PNG.

### 2.2. Xuất bằng dòng lệnh (PowerShell)

Cần **Java 17+** (dự án đã dùng Java 21 nên có sẵn) và file `plantuml.jar`.

```powershell
# Tải plantuml.jar một lần vào thư mục tools\ ở gốc dự án
New-Item -ItemType Directory -Force tools
Invoke-WebRequest `
  -Uri "https://github.com/plantuml/plantuml/releases/latest/download/plantuml.jar" `
  -OutFile "tools\plantuml.jar"

cd docs\diagrams

# Xuất một sơ đồ
java -jar ..\..\tools\plantuml.jar -charset UTF-8 -tpng erd.puml

# Xuất toàn bộ sơ đồ ra thư mục png\
java -jar ..\..\tools\plantuml.jar -charset UTF-8 -tpng -o png *.puml

# Xuất SVG (nét khi in khổ lớn, dùng cho sơ đồ ERD nhiều bảng)
java -jar ..\..\tools\plantuml.jar -charset UTF-8 -tsvg -o svg *.puml
```

**Lưu ý tiếng Việt:** luôn truyền `-charset UTF-8`, nếu không dấu tiếng Việt
trong sơ đồ sẽ bị lỗi thành dấu hỏi.

**Nếu máy không có Graphviz:** các sơ đồ sequence và activity ở đây vẽ bằng bộ
dựng nội bộ của PlantUML nên vẫn chạy được. Riêng use case và ERD cần Graphviz:

```powershell
winget install Graphviz.Graphviz
# Mở lại PowerShell rồi kiểm tra:
java -jar tools\plantuml.jar -testdot
```

### 2.3. Xem trực tiếp trong VS Code

Cài extension **PlantUML** (jebbs). Mở file `.puml`, bấm `Alt+D` để xem trước,
`Ctrl+Shift+P → PlantUML: Export Current Diagram` để xuất PNG.
Extension này dùng server công khai nếu máy chưa có Java, nên dùng được ngay.

---

## 3. Dán sơ đồ vào Word

1. Xuất PNG với `-s 2` (Mermaid) hoặc xuất SVG (PlantUML) cho sơ đồ to.
2. Trong Word: **Insert → Pictures → This Device**.
3. Đặt chú thích bằng **References → Insert Caption** để Word tự đánh số
   ("Hình 3.2. Sơ đồ hoạt động nhập kho") và tự cập nhật mục lục hình.
4. Sơ đồ ERD rất rộng: nên để trang ngang (**Layout → Orientation → Landscape**)
   hoặc cắt thành hai phần: nhóm bảng danh mục và nhóm bảng nghiệp vụ.

---

## 4. Gợi ý dùng sơ đồ nào cho chương nào của báo cáo

| Chương báo cáo | Sơ đồ nên dùng |
|---|---|
| Phân tích yêu cầu | Use case tổng quát, hai use case chi tiết |
| Thiết kế hệ thống | Kiến trúc hệ thống, ERD |
| Thiết kế xử lý | Ba sơ đồ hoạt động (nhập, xuất, kiểm kê) |
| Cài đặt - phần lõi kho | Hai sơ đồ sequence (đặc biệt sơ đồ chặn xuất vượt tồn) |

---

## 5. Khi sửa mã nguồn thì phải sửa sơ đồ nào

Sơ đồ chỉ có giá trị khi còn khớp với mã. Bảng sau cho biết sửa ở đâu thì
phải xem lại sơ đồ nào:

| Sửa gì | Xem lại sơ đồ |
|---|---|
| Thêm/sửa file migration Flyway | `erd` |
| Sửa `InventoryService` | `sequence-xuat-kho-kiem-tra-ton`, `activity-nhap-kho`, `activity-xuat-kho` |
| Sửa luồng trạng thái phiếu | `activity-nhap-kho`, `activity-xuat-kho`, `activity-kiem-ke` |
| Sửa bảng phân quyền | `use-case-tong-quat` |
| Đổi nơi triển khai hoặc dịch vụ ngoài | `kien-truc-he-thong` |

Nhớ sửa **cả hai bản** (`.puml` và `.mmd`) để không bị lệch nội dung.
