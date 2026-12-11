-- ======================================================================
-- TRUY VẤN KIỂM TRA TÍNH ĐÚNG ĐẮN CỦA DỮ LIỆU KHO
--
-- Dùng khi cần chứng minh hệ thống không làm sai số liệu, hoặc khi nghi ngờ
-- có sai lệch sau một đợt thao tác lớn.
--
-- Cách chạy:
--   Trong container MySQL:
--     docker compose exec mysql mysql -u smartstock -psmartstock123 smartstock
--   Rồi dán từng truy vấn, hoặc chạy cả file:
--     docker compose exec -T mysql mysql -u smartstock -psmartstock123 smartstock < docs/TRUY_VAN_KIEM_TRA.sql
--
-- KẾT QUẢ MONG ĐỢI: tất cả các truy vấn "KIỂM TRA" đều trả về 0 dòng.
-- ======================================================================

-- ----------------------------------------------------------------------
-- 1. KIỂM TRA BẤT BIẾN CỐT LÕI (quan trọng nhất)
--
--    inventories.quantity = SUM(stock_transactions.quantity_change)
--    cho mỗi cặp (sản phẩm, kho).
--
--    Đây là bất biến quan trọng nhất của hệ thống. Nếu truy vấn này trả về
--    dòng nào, nghĩa là có chỗ nào đó đã sửa tồn kho mà không ghi sổ giao
--    dịch - mọi báo cáo sau đó sẽ sai.
-- ----------------------------------------------------------------------
SELECT
    '1. LECH BAT BIEN (phai rong)' AS kiem_tra,
    p.sku,
    p.name            AS ten_san_pham,
    w.name            AS kho,
    i.quantity        AS ton_trong_bang_inventories,
    COALESCE(t.tong_giao_dich, 0) AS tong_giao_dich,
    i.quantity - COALESCE(t.tong_giao_dich, 0) AS chenh_lech
FROM inventories i
    JOIN products p ON p.id = i.product_id
    JOIN warehouses w ON w.id = i.warehouse_id
    LEFT JOIN (
        SELECT product_id, warehouse_id, SUM(quantity_change) AS tong_giao_dich
        FROM stock_transactions
        GROUP BY product_id, warehouse_id
    ) t ON t.product_id = i.product_id AND t.warehouse_id = i.warehouse_id
WHERE i.quantity <> COALESCE(t.tong_giao_dich, 0);

-- ----------------------------------------------------------------------
-- 2. KIỂM TRA TỒN KHO ÂM
--
--    Tồn kho không bao giờ được âm. Ràng buộc CHECK ở CSDL đã chặn, truy vấn
--    này là lớp kiểm tra thứ hai.
-- ----------------------------------------------------------------------
SELECT
    '2. TON AM (phai rong)' AS kiem_tra,
    p.sku, p.name AS ten_san_pham, w.name AS kho, i.quantity AS ton_kho
FROM inventories i
    JOIN products p ON p.id = i.product_id
    JOIN warehouses w ON w.id = i.warehouse_id
WHERE i.quantity < 0;

-- ----------------------------------------------------------------------
-- 3. KIỂM TRA SỐ DƯ LŨY KẾ TRÊN SỔ GIAO DỊCH
--
--    Cột balance_after của giao dịch cuối cùng phải bằng tồn hiện tại.
--    Nếu lệch, cột tồn lũy kế trên thẻ kho sẽ hiển thị sai.
-- ----------------------------------------------------------------------
SELECT
    '3. LECH SO DU LUY KE (phai rong)' AS kiem_tra,
    p.sku, w.name AS kho,
    i.quantity AS ton_hien_tai,
    last_tx.balance_after AS so_du_giao_dich_cuoi
FROM inventories i
    JOIN products p ON p.id = i.product_id
    JOIN warehouses w ON w.id = i.warehouse_id
    JOIN (
        -- Lấy giao dịch có id lớn nhất của từng cặp (sản phẩm, kho)
        SELECT st.product_id, st.warehouse_id, st.balance_after
        FROM stock_transactions st
            JOIN (
                SELECT product_id, warehouse_id, MAX(id) AS max_id
                FROM stock_transactions
                GROUP BY product_id, warehouse_id
            ) m ON m.max_id = st.id
    ) last_tx ON last_tx.product_id = i.product_id AND last_tx.warehouse_id = i.warehouse_id
WHERE i.quantity <> last_tx.balance_after;

-- ----------------------------------------------------------------------
-- 4. KIỂM TRA MÃ PHIẾU TRÙNG
--
--    Mã phiếu phải duy nhất. Ràng buộc UNIQUE đã chặn; truy vấn này xác nhận
--    bộ sinh mã hoạt động đúng khi nhiều người tạo phiếu cùng lúc.
-- ----------------------------------------------------------------------
SELECT '4. MA PHIEU NHAP TRUNG (phai rong)' AS kiem_tra, code, COUNT(*) AS so_lan
FROM stock_receipts GROUP BY code HAVING COUNT(*) > 1;

SELECT '4b. MA PHIEU XUAT TRUNG (phai rong)' AS kiem_tra, code, COUNT(*) AS so_lan
FROM stock_issues GROUP BY code HAVING COUNT(*) > 1;

-- ----------------------------------------------------------------------
-- 5. KIỂM TRA PHIẾU HOÀN TẤT PHẢI CÓ GIAO DỊCH KHO
--
--    Phiếu ở trạng thái COMPLETED bắt buộc đã sinh giao dịch. Nếu có phiếu
--    hoàn tất mà không có giao dịch, nghĩa là tồn kho chưa được cập nhật.
-- ----------------------------------------------------------------------
SELECT
    '5. PHIEU NHAP HOAN TAT THIEU GIAO DICH (phai rong)' AS kiem_tra,
    r.code, r.status, r.document_date
FROM stock_receipts r
WHERE r.status = 'COMPLETED'
  AND NOT EXISTS (
      SELECT 1 FROM stock_transactions t
      WHERE t.ref_type = 'RECEIPT' AND t.ref_id = r.id AND t.type = 'RECEIPT'
  );

SELECT
    '5b. PHIEU XUAT HOAN TAT THIEU GIAO DICH (phai rong)' AS kiem_tra,
    i.code, i.status, i.document_date
FROM stock_issues i
WHERE i.status = 'COMPLETED'
  AND NOT EXISTS (
      SELECT 1 FROM stock_transactions t
      WHERE t.ref_type = 'ISSUE' AND t.ref_id = i.id AND t.type = 'ISSUE'
  );

-- ----------------------------------------------------------------------
-- 6. KIỂM TRA PHIẾU ĐÃ HỦY PHẢI CÓ GIAO DỊCH ĐẢO NGƯỢC
--
--    Hủy phiếu đã hoàn tất bắt buộc sinh giao dịch REVERSAL, nếu không thì
--    tồn kho vẫn giữ ảnh hưởng của phiếu đã hủy.
-- ----------------------------------------------------------------------
SELECT
    '6. PHIEU HUY THIEU DAO NGUOC (phai rong)' AS kiem_tra,
    r.code, r.cancel_reason
FROM stock_receipts r
WHERE r.status = 'CANCELLED'
  -- Chỉ xét phiếu từng hoàn tất (đã có giao dịch gốc)
  AND EXISTS (
      SELECT 1 FROM stock_transactions t
      WHERE t.ref_type = 'RECEIPT' AND t.ref_id = r.id AND t.type = 'RECEIPT'
  )
  AND NOT EXISTS (
      SELECT 1 FROM stock_transactions t
      WHERE t.ref_type = 'RECEIPT' AND t.ref_id = r.id AND t.type = 'REVERSAL'
  );

-- ----------------------------------------------------------------------
-- 7. KIỂM TRA TỔNG TIỀN PHIẾU KHỚP VỚI CHI TIẾT
-- ----------------------------------------------------------------------
SELECT
    '7. TONG TIEN PHIEU NHAP SAI (phai rong)' AS kiem_tra,
    r.code, r.total_amount AS tong_tien_tren_phieu, SUM(ri.amount) AS tong_cac_dong
FROM stock_receipts r
    JOIN stock_receipt_items ri ON ri.receipt_id = r.id
GROUP BY r.id, r.code, r.total_amount
HAVING ABS(r.total_amount - SUM(ri.amount)) > 0.01;

-- ----------------------------------------------------------------------
-- 8. KIỂM TRA THÀNH TIỀN TỪNG DÒNG = SỐ LƯỢNG x ĐƠN GIÁ
-- ----------------------------------------------------------------------
SELECT
    '8. THANH TIEN DONG SAI (phai rong)' AS kiem_tra,
    r.code, p.sku, ri.quantity, ri.unit_price, ri.amount,
    ROUND(ri.quantity * ri.unit_price, 2) AS gia_tri_dung
FROM stock_receipt_items ri
    JOIN stock_receipts r ON r.id = ri.receipt_id
    JOIN products p ON p.id = ri.product_id
WHERE ABS(ri.amount - ROUND(ri.quantity * ri.unit_price, 2)) > 0.01;

-- ======================================================================
-- CÁC TRUY VẤN THỐNG KÊ (không phải kiểm tra lỗi, dùng để nắm tình hình)
-- ======================================================================

-- 9. Tổng quan quy mô dữ liệu
SELECT 'Tong quan du lieu' AS muc,
    (SELECT COUNT(*) FROM products WHERE deleted_at IS NULL) AS so_san_pham,
    (SELECT COUNT(*) FROM warehouses) AS so_kho,
    (SELECT COUNT(*) FROM inventories) AS so_dong_ton,
    (SELECT COUNT(*) FROM stock_transactions) AS so_giao_dich,
    (SELECT COUNT(*) FROM stock_receipts) AS so_phieu_nhap,
    (SELECT COUNT(*) FROM stock_issues) AS so_phieu_xuat,
    (SELECT COUNT(*) FROM stocktakes) AS so_phieu_kiem_ke;

-- 10. Phân bố trạng thái phiếu
SELECT 'Trang thai phieu nhap' AS loai, status, COUNT(*) AS so_luong
FROM stock_receipts GROUP BY status
UNION ALL
SELECT 'Trang thai phieu xuat', status, COUNT(*)
FROM stock_issues GROUP BY status
ORDER BY loai, status;

-- 11. Giá trị tồn kho theo từng kho
SELECT
    w.name AS kho,
    COUNT(DISTINCT i.product_id) AS so_mat_hang,
    SUM(i.quantity) AS tong_so_luong,
    FORMAT(SUM(i.quantity * i.avg_cost), 0) AS gia_tri_ton
FROM inventories i JOIN warehouses w ON w.id = i.warehouse_id
GROUP BY w.id, w.name
ORDER BY SUM(i.quantity * i.avg_cost) DESC;

-- 12. Danh sách mặt hàng đang dưới mức tồn tối thiểu
SELECT
    p.sku, p.name AS ten_san_pham, w.name AS kho,
    i.quantity AS ton_hien_tai, p.min_stock AS ton_toi_thieu, u.name AS dvt
FROM inventories i
    JOIN products p ON p.id = i.product_id
    JOIN units u ON u.id = p.unit_id
    JOIN warehouses w ON w.id = i.warehouse_id
WHERE p.min_stock > 0 AND i.quantity <= p.min_stock AND p.deleted_at IS NULL
ORDER BY (i.quantity / NULLIF(p.min_stock, 0)) ASC;

-- 13. Đối chiếu thẻ kho của MỘT sản phẩm tại MỘT kho
--     Đổi hai giá trị trong WHERE để kiểm tra sản phẩm khác.
SELECT
    t.transaction_date AS ngay,
    t.ref_code AS ma_chung_tu,
    t.type AS loai,
    CASE WHEN t.quantity_change > 0 THEN t.quantity_change END AS nhap,
    CASE WHEN t.quantity_change < 0 THEN -t.quantity_change END AS xuat,
    t.balance_after AS ton_luy_ke,
    -- Cột này tự tính lại số dư lũy kế từ đầu để so với balance_after đã ghi
    SUM(t.quantity_change) OVER (ORDER BY t.transaction_date, t.id) AS ton_tinh_lai
FROM stock_transactions t
WHERE t.product_id = 1 AND t.warehouse_id = 1
ORDER BY t.transaction_date, t.id;
