# Giai đoạn 4 — Danh mục

---

## 1. Mục tiêu của giai đoạn

Làm xong các màn hình quản lý dữ liệu nền: kho, loại hàng, đơn vị tính, sản phẩm, nhà cung cấp,
khách hàng. Chưa có nghiệp vụ kho, nhưng không có dữ liệu này thì không lập được phiếu nào.

Tiêu chí hoàn thành: thêm / sửa / xóa / tìm kiếm / lọc / phân trang đầy đủ trên giao diện, và
dữ liệu được kiểm tra ở **cả hai phía** (trình duyệt và máy chủ).

---

## 2. Các file chính và vai trò

### Backend

| File | Vai trò |
|---|---|
| `catalog/CatalogDtos.java` | Gom toàn bộ DTO của phân hệ danh mục vào một lớp vỏ, mỗi DTO là một `record` |
| `catalog/CatalogController.java` | Các API của loại hàng, đơn vị tính, nhà cung cấp, khách hàng |
| `catalog/CategoryService.java`, `UnitRepository.java` | Loại hàng, đơn vị tính (dạng đơn giản: mã + tên + mô tả) |
| `catalog/PartnerService.java` | **Dùng chung** cho nhà cung cấp và khách hàng — hai bảng khác nhau nhưng cùng một bộ trường |
| `catalog/ProductController.java`, `ProductService.java` | Sản phẩm: nhiều trường hơn, có ảnh và mã vạch |
| `catalog/RecordStatus.java` | `ACTIVE` (đang kinh doanh) / `DISCONTINUED` (ngừng kinh doanh) |
| `warehouse/WarehouseService.java` | Kho / chi nhánh |
| `storage/FileStorageService.java` | Giao diện lưu ảnh |
| `storage/LocalFileStorageService.java` | Lưu vào thư mục `uploads/` khi chạy trên máy cá nhân |
| `storage/CloudinaryFileStorageService.java` | Lưu lên Cloudinary khi chạy trên hosting miễn phí |
| `storage/StorageConfig.java` | Chọn một trong hai cách lưu ở trên, tùy có biến `CLOUDINARY_URL` hay không |
| `common/PageResponse.java` | Khuôn dạng phân trang thống nhất cho mọi danh sách |

### Frontend

| File | Vai trò |
|---|---|
| `components/SimpleCatalogPage.tsx` | **Một component dùng cho cả loại hàng và đơn vị tính** — hai trang này giống nhau tới 95% |
| `components/PartnerCatalogPage.tsx` | Tương tự, dùng chung cho nhà cung cấp và khách hàng |
| `pages/ProductListPage.tsx`, `ProductFormPage.tsx`, `ProductDetailPage.tsx` | Sản phẩm (phức tạp hơn nên có trang riêng) |
| `pages/WarehousePage.tsx` | Kho / chi nhánh |
| `hooks/useUrlFilters.ts` | Lưu bộ lọc và số trang **lên URL** thay vì vào state |
| `utils/form.ts` | Hàm `applyServerFieldErrors` gắn lỗi từ backend vào đúng ô nhập liệu |

---

## 3. Luồng xử lý: tạo một sản phẩm mới

```
Người dùng điền form, bấm Lưu
   |
   v  ProductFormPage.tsx
1. Ant Design Form kiểm tra sơ bộ (bắt buộc, kiểu số, độ dài)
   -> Sai thì hiện lỗi ngay, CHƯA gửi request nào
   |
   v  useMutation của TanStack Query
2. POST /api/products  { sku, barcode, name, categoryId, unitId, ... }
   |
   v  ProductController
3. @Valid kích hoạt Bean Validation trên record SaveProductRequest
   -> Sai thì ném MethodArgumentNotValidException
   -> GlobalExceptionHandler đổi thành JSON:
      { code: "VALIDATION_ERROR", fieldErrors: { sku: "...", name: "..." } }
   |
   v  ProductService
4. Kiểm tra các quy tắc cần tra cơ sở dữ liệu:
   - Mã SKU đã tồn tại chưa?
   - Mã vạch đã có sản phẩm khác dùng chưa?
   - Loại hàng và đơn vị tính có thật không?
   -> Vi phạm thì ném BusinessException kèm thông điệp tiếng Việt
   |
   v  ProductRepository.save()
5. Hibernate sinh INSERT, lấy id tự tăng
   |
   v  Dựng ProductResponse từ entity và trả về
   |
   v  Frontend
6. useMutation thành công:
   - Hiện thông báo "Đã tạo sản phẩm"
   - queryClient.invalidateQueries(['products']) -> danh sách tự tải lại
   - Chuyển về trang danh sách
   Thất bại:
   - applyServerFieldErrors() gắn từng lỗi vào đúng ô nhập liệu
```

### Vì sao phải kiểm tra ở cả hai phía?

| Phía | Mục đích | Có đủ không |
|---|---|---|
| Trình duyệt | Phản hồi tức thì, người dùng không phải chờ vòng mạng | **Không.** Ai cũng sửa được mã JavaScript hoặc gọi thẳng API |
| Máy chủ | Lớp bảo vệ thật sự | Đủ về an toàn, nhưng một mình thì trải nghiệm chậm |

Dự án làm cả hai: trình duyệt lo trải nghiệm, máy chủ lo đúng đắn. Và vì thông điệp lỗi của
backend đã là tiếng Việt đọc được, frontend chỉ việc hiển thị nguyên văn, không phải dịch lại.

---

## 4. Ba quyết định thiết kế đáng nói

### 4.1. Xóa mềm, không xóa thật

```sql
-- Không làm thế này
DELETE FROM products WHERE id = 5;

-- Mà làm thế này
UPDATE products SET deleted_at = NOW() WHERE id = 5;
```

Lý do: sản phẩm số 5 có thể đang được tham chiếu bởi hàng trăm dòng phiếu nhập/xuất và hàng
nghìn dòng giao dịch kho. Xóa thật thì hoặc là cơ sở dữ liệu từ chối (vì ràng buộc khóa ngoại),
hoặc các phiếu cũ mất tham chiếu và báo cáo lịch sử sai.

Mọi truy vấn danh sách đều thêm điều kiện `deleted_at IS NULL`, nên bản ghi đã xóa biến mất
khỏi giao diện nhưng dữ liệu lịch sử vẫn nguyên vẹn.

### 4.2. Hai mức "ngừng dùng" cho sản phẩm

| Cách | Kết quả |
|---|---|
| Đổi trạng thái sang `DISCONTINUED` | Không chọn được khi lập phiếu mới, **nhưng vẫn còn tồn kho và vẫn tra cứu được**. Dùng khi ngừng kinh doanh mặt hàng nhưng còn hàng trong kho |
| Xóa (mềm) | Ẩn hoàn toàn khỏi mọi danh sách |

Phân biệt này cần thiết vì "ngừng bán" và "nhập nhầm nên bỏ đi" là hai tình huống khác hẳn nhau.

### 4.3. Một component dùng cho nhiều trang

Loại hàng và đơn vị tính có cùng bộ trường (mã, tên, mô tả), cùng kiểu bảng, cùng kiểu form.
Viết hai trang riêng thì mỗi lần sửa phải sửa hai chỗ và chắc chắn sẽ lệch nhau dần.

```tsx
// pages/CategoryPage.tsx — gần như chỉ có cấu hình
<SimpleCatalogPage
  title="Loại hàng"
  endpoints={endpoints.categories}
  queryKey="categories"
/>
```

Tương tự, `PartnerCatalogPage` dùng cho cả nhà cung cấp và khách hàng.

Ngược lại, sản phẩm có ảnh, mã vạch, giá, mức tồn tối thiểu và quan hệ tới hai bảng khác — khác
đủ nhiều nên để riêng. Gộp luôn vào component chung sẽ tạo ra một component đầy tham số điều
kiện, khó đọc hơn hẳn hai file riêng.

---

## 5. Hai kỹ thuật frontend đáng chú ý

### 5.1. Bộ lọc nằm trên URL

```
/products?page=2&size=20&keyword=sua&categoryId=3
```

Hook `useUrlFilters` đọc và ghi các tham số này. Lợi ích rất cụ thể:

- **Chia sẻ được**: copy đường dẫn gửi cho đồng nghiệp, họ thấy đúng kết quả đang xem.
- **Nút Back hoạt động đúng**: quay lại trang trước giữ nguyên bộ lọc, không bị về mặc định.
- **Tải lại trang không mất bộ lọc**: điều người dùng luôn mong đợi nhưng ứng dụng web hay làm
  sai.

### 5.2. TanStack Query thay cho `useEffect` + `fetch`

```tsx
// Cách tự viết: dài và thiếu nhiều thứ
const [data, setData] = useState(null);
const [loading, setLoading] = useState(false);
const [error, setError] = useState(null);
useEffect(() => { /* fetch, setLoading, setError, dọn dẹp khi unmount... */ }, [deps]);

// Cách dùng trong dự án
const { data, isLoading, error } = useQuery({
  queryKey: ['products', filters],
  queryFn: () => endpoints.products.list(filters),
});
```

TanStack Query lo sẵn: cache theo `queryKey`, chống gọi trùng, tự tải lại khi quay lại tab, hủy
request cũ khi bộ lọc đổi nhanh, và trạng thái loading/error. Sau khi thêm/sửa/xóa, chỉ cần
`invalidateQueries(['products'])` là mọi nơi đang hiển thị danh sách đó tự tải lại.

---

## 6. Khái niệm mới, đối chiếu với PHP/Laravel

| Java / React | Tương đương Laravel | Ghi chú |
|---|---|---|
| `record` làm DTO | Form Request + API Resource | `record` là lớp bất biến, trình biên dịch tự sinh constructor và getter |
| `@Valid` + `@NotBlank`, `@Size`, `@Pattern` | Form Request `rules()` | Khai báo ngay trên trường, không tách ra file riêng |
| `Pageable` + `Page<T>` | `paginate()` | Spring Data tự sinh `LIMIT`/`OFFSET` và đếm tổng |
| `@EntityGraph` | `with()` | Tránh N+1 query |
| `deleted_at IS NULL` thủ công | `SoftDeletes` trait | Laravel tự thêm điều kiện; ở đây phải viết trong truy vấn |
| TanStack Query | — | Gần nhất là tự viết cache; Laravel thường render phía server nên không cần |
| `useUrlFilters` | Query string của Laravel pagination | Cùng ý tưởng: trạng thái nằm trên URL |

---

## 7. Câu hỏi hội đồng có thể hỏi

**1. Vì sao không cho xóa hẳn sản phẩm?**

Vì sản phẩm được tham chiếu bởi các phiếu nhập, phiếu xuất và sổ giao dịch kho. Xóa thật sẽ làm
hỏng dữ liệu lịch sử: báo cáo của tháng trước sẽ thiếu mặt hàng, hoặc lỗi vì không tìm thấy
tham chiếu. Hệ thống dùng xóa mềm — đánh dấu `deleted_at` — nên bản ghi biến mất khỏi giao diện
nhưng lịch sử vẫn đầy đủ. Ngoài ra còn một mức nhẹ hơn là chuyển trạng thái sang "Ngừng kinh
doanh": không chọn được khi lập phiếu mới nhưng vẫn giữ tồn kho và tra cứu được.

**2. Giá nhập trong danh mục sản phẩm và giá vốn khác nhau thế nào?**

"Giá nhập" trong danh mục chỉ là giá tham khảo, dùng để điền sẵn khi lập phiếu cho nhanh.
"Giá vốn" là giá thật của hàng đang nằm trong kho, do hệ thống tự tính theo phương pháp bình
quân gia quyền mỗi lần có phiếu nhập được duyệt, và lưu ở bảng `inventories` theo từng kho. Sửa
giá nhập trong danh mục **không** làm đổi giá vốn — điều này đúng, vì hàng đang trong kho đã
được mua với giá cũ rồi.

**3. Ảnh sản phẩm lưu ở đâu?**

Tùy môi trường, và việc chọn nằm ở `StorageConfig`. Trên máy cá nhân, ảnh lưu vào thư mục
`uploads/`. Trên hosting miễn phí như Render, ổ đĩa là tạm — mỗi lần ứng dụng khởi động lại là
mất hết — nên nếu có biến môi trường `CLOUDINARY_URL` thì hệ thống chuyển sang lưu trên
Cloudinary. Phần còn lại của mã nguồn chỉ làm việc với giao diện `FileStorageService` nên không
cần biết đang dùng cách nào.

**4. Vì sao bộ lọc lại lưu trên URL mà không để trong state của React?**

Vì ba lý do thực tế: copy đường dẫn gửi cho người khác thì họ thấy đúng kết quả mình đang xem;
bấm nút Back của trình duyệt quay về đúng bộ lọc trước đó thay vì về mặc định; và tải lại trang
không mất bộ lọc. Nếu để trong state, cả ba việc đó đều hỏng, mà đó lại là những việc người
dùng làm thường xuyên.

**5. Dữ liệu được kiểm tra ở đâu, trình duyệt hay máy chủ?**

Cả hai, với hai mục đích khác nhau. Trình duyệt kiểm tra để báo lỗi ngay, người dùng không phải
chờ một vòng gọi mạng. Máy chủ kiểm tra vì đó mới là lớp bảo vệ thật: ai cũng có thể sửa mã
JavaScript hoặc gọi thẳng API bằng Postman. Ở backend có hai tầng: Bean Validation (`@NotBlank`,
`@Size`, `@Pattern`) lo định dạng, còn service lo các quy tắc cần tra cơ sở dữ liệu như "mã SKU
đã tồn tại chưa". Bộ sưu tập Postman có một request cố tình gửi dữ liệu thiếu để chứng minh
backend tự chặn.

---

## 8. Liên kết

- Giai đoạn trước: [03-xac-thuc-phan-quyen.md](03-xac-thuc-phan-quyen.md)
- Giai đoạn tiếp theo: [05-loi-kho.md](05-loi-kho.md)
