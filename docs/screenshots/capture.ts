/**
 * Tự chụp ảnh các màn hình của SmartStock từ dữ liệu demo.
 *
 * Mục đích: ảnh dán vào báo cáo và vào docs/HUONG_DAN_SU_DUNG.md luôn khớp với
 * phiên bản mã hiện tại. Chụp tay dễ bị quên cập nhật khi giao diện đổi.
 *
 * Cách chạy: xem docs/screenshots/README.md
 */
import { chromium, type Browser, type Page } from 'playwright';
import { mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const HERE = dirname(fileURLToPath(import.meta.url));

/** Địa chỉ frontend. Vite có thể nhảy sang 5174 nếu 5173 đã bị chiếm. */
const BASE_URL = process.env.SMARTSTOCK_URL ?? 'http://localhost:5173';

/** Thư mục lưu ảnh. */
const OUT_DIR = process.env.SMARTSTOCK_OUT ?? join(HERE, 'img');

/** Kích thước cửa sổ: 1440x900 vừa đủ rộng để bảng không bị cắt cột. */
const DESKTOP = { width: 1440, height: 900 };

/** Kích thước điện thoại, dùng cho vài ảnh chứng minh giao diện co giãn được. */
const MOBILE = { width: 390, height: 844 };

interface Account {
  username: string;
  password: string;
  /** Tiền tố tên file để ảnh của từng vai trò không ghi đè nhau. */
  prefix: string;
}

const ADMIN: Account = { username: 'admin', password: 'Admin@123', prefix: '' };
const STAFF: Account = { username: 'nhanvien', password: 'Nhanvien@123', prefix: 'staff-' };

interface Shot {
  /** Tên file, không cần đuôi .png */
  name: string;
  /** Đường dẫn trong ứng dụng */
  path: string;
  /**
   * Chuỗi phải xuất hiện trên trang trước khi chụp. Nếu thiếu, ảnh có thể bị
   * chụp lúc bảng còn đang tải và chỉ thấy khung xương.
   */
  waitFor?: string;
  /** Việc cần làm thêm trước khi chụp (mở tab, bấm lọc...). */
  prepare?: (page: Page) => Promise<void>;
  /** Chụp toàn bộ chiều dài trang thay vì chỉ phần nhìn thấy. */
  fullPage?: boolean;
  viewport?: { width: number; height: number };
}

/**
 * Danh sách màn hình chụp bằng tài khoản ADMIN.
 * Thứ tự ở đây cũng là thứ tự trình bày trong tài liệu hướng dẫn sử dụng.
 */
const ADMIN_SHOTS: Shot[] = [
  { name: '02-dashboard', path: '/dashboard', waitFor: 'Tổng quan', fullPage: true },
  { name: '03-ton-kho', path: '/inventory', waitFor: 'Tồn kho' },
  { name: '04-ton-kho-sap-het', path: '/inventory?stockState=LOW', waitFor: 'Tồn kho' },
  {
    name: '05-the-kho',
    // Chọn sẵn sản phẩm và kho qua tham số URL, nếu không ảnh chỉ chụp được
    // màn hình trống 'Vui lòng chọn sản phẩm và kho'
    path: '/stock-card?productId=42&warehouseId=1',
    waitFor: 'Thẻ kho',
  },
  { name: '06-san-pham', path: '/products', waitFor: 'Sản phẩm' },
  { name: '07-san-pham-them-moi', path: '/products/new', waitFor: 'sản phẩm' },
  { name: '08-loai-hang', path: '/categories', waitFor: 'Loại hàng' },
  { name: '09-nha-cung-cap', path: '/suppliers', waitFor: 'Nhà cung cấp' },
  { name: '10-phieu-nhap-danh-sach', path: '/receipts', waitFor: 'Phiếu nhập' },
  { name: '11-phieu-nhap-lap-moi', path: '/receipts/new', waitFor: 'phiếu nhập' },
  {
    name: '12-phieu-nhap-chi-tiet',
    path: '/receipts',
    waitFor: 'Phiếu nhập',
    // Mở phiếu đầu tiên trong danh sách: id của dữ liệu demo thay đổi mỗi lần
    // sinh lại, nên bấm vào dòng an toàn hơn là viết cứng /receipts/1
    prepare: async (page) => {
      await page.locator('tbody tr a').first().click();
      await page.waitForURL(/\/receipts\/\d+$/, { timeout: 20_000 });
      await page.waitForTimeout(800);
    },
    fullPage: true,
  },
  { name: '13-phieu-xuat-danh-sach', path: '/issues', waitFor: 'Phiếu xuất' },
  { name: '14-phieu-xuat-lap-moi', path: '/issues/new', waitFor: 'phiếu xuất' },
  { name: '15-kiem-ke-danh-sach', path: '/stocktakes', waitFor: 'Kiểm kê' },
  { name: '16-goi-y-nhap-hang', path: '/replenishment', waitFor: 'Gợi ý nhập hàng' },
  { name: '17-bao-cao', path: '/reports', waitFor: 'Báo cáo', fullPage: true },
  { name: '18-in-ma-vach', path: '/barcode-labels', waitFor: 'mã vạch' },
  { name: '19-nguoi-dung', path: '/users', waitFor: 'Người dùng' },
  { name: '20-kho-chi-nhanh', path: '/warehouses', waitFor: 'Kho' },
  { name: '21-nhat-ky-hoat-dong', path: '/audit-logs', waitFor: 'Nhật ký' },
  { name: '22-cau-hinh', path: '/settings', waitFor: 'Cấu hình' },
  { name: '23-thong-bao', path: '/notifications', waitFor: 'Thông báo' },
  { name: '24-ho-so-ca-nhan', path: '/profile', waitFor: 'Hồ sơ' },
  {
    name: '25-dien-thoai-ton-kho',
    path: '/inventory',
    waitFor: 'Tồn kho',
    viewport: MOBILE,
  },
];

/**
 * Màn hình chụp bằng tài khoản STAFF. Đây là bằng chứng quan trọng nhất cho
 * phần phân quyền của báo cáo: cùng một trang nhưng nhân viên kho không thấy
 * cột giá vốn và giá trị tồn.
 */
const STAFF_SHOTS: Shot[] = [
  { name: 'ton-kho-khong-co-gia-von', path: '/inventory', waitFor: 'Tồn kho' },
  { name: 'menu-bi-an-bot', path: '/dashboard', waitFor: 'Tổng quan' },
];

async function login(page: Page, account: Account): Promise<void> {
  await page.goto(`${BASE_URL}/login`, { waitUntil: 'domcontentloaded' });
  // Form đăng nhập không đặt thuộc tính name nên Ant Design sinh id trùng tên
  // field: #username và #password
  await page.locator('#username').fill(account.username);
  await page.locator('#password').fill(account.password);
  await page.getByRole('button', { name: 'Đăng nhập' }).click();
  // Chờ điều hướng sang dashboard thay vì chờ cố định một khoảng thời gian
  await page.waitForURL(/\/dashboard/, { timeout: 30_000 });
  await page.getByText('Tổng quan').first().waitFor({ timeout: 30_000 });
}

async function capture(page: Page, shot: Shot, prefix: string): Promise<void> {
  const file = join(OUT_DIR, `${prefix}${shot.name}.png`);
  if (shot.viewport) {
    await page.setViewportSize(shot.viewport);
  }
  await page.goto(`${BASE_URL}${shot.path}`, { waitUntil: 'domcontentloaded' });
  if (shot.waitFor) {
    await page.getByText(shot.waitFor).first().waitFor({ timeout: 20_000 });
  }
  if (shot.prepare) {
    await shot.prepare(page);
  }
  // Chờ các biểu đồ Recharts vẽ xong và hiệu ứng của Ant Design kết thúc
  await page.waitForTimeout(900);
  await page.screenshot({ path: file, fullPage: shot.fullPage ?? false });
  if (shot.viewport) {
    await page.setViewportSize(DESKTOP);
  }
  console.log(`  da chup ${prefix}${shot.name}.png`);
}

async function captureForAccount(
  browser: Browser,
  account: Account,
  shots: Shot[],
): Promise<number> {
  // Mỗi vai trò dùng một context riêng để không mang theo token của vai trò trước
  const context = await browser.newContext({ viewport: DESKTOP, locale: 'vi-VN' });
  const page = await context.newPage();
  let failed = 0;
  try {
    console.log(`Dang nhap bang ${account.username}`);
    await login(page, account);
    for (const shot of shots) {
      try {
        await capture(page, shot, account.prefix);
      } catch (error) {
        failed += 1;
        console.error(`  LOI khi chup ${shot.name}: ${(error as Error).message}`);
      }
    }
  } finally {
    await context.close();
  }
  return failed;
}

async function main(): Promise<void> {
  mkdirSync(OUT_DIR, { recursive: true });
  console.log(`Dia chi ung dung: ${BASE_URL}`);
  console.log(`Luu anh vao     : ${OUT_DIR}`);

  const browser = await chromium.launch();
  let failed = 0;
  try {
    // Màn hình đăng nhập: chụp trước khi có phiên làm việc
    const guest = await browser.newContext({ viewport: DESKTOP, locale: 'vi-VN' });
    const guestPage = await guest.newPage();
    await guestPage.goto(`${BASE_URL}/login`, { waitUntil: 'domcontentloaded' });
    await guestPage.getByRole('button', { name: 'Đăng nhập' }).waitFor({ timeout: 30_000 });
    await guestPage.waitForTimeout(600);
    await guestPage.screenshot({ path: join(OUT_DIR, '01-dang-nhap.png') });
    console.log('  da chup 01-dang-nhap.png');
    await guest.close();

    failed += await captureForAccount(browser, ADMIN, ADMIN_SHOTS);
    failed += await captureForAccount(browser, STAFF, STAFF_SHOTS);
  } finally {
    await browser.close();
  }

  const total = 1 + ADMIN_SHOTS.length + STAFF_SHOTS.length;
  console.log(`\nXong: ${total - failed}/${total} anh. Thu muc: ${OUT_DIR}`);
  if (failed > 0) {
    // Thoát khác 0 để biết ngay có ảnh bị thiếu, tránh dán ảnh cũ vào báo cáo
    process.exitCode = 1;
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
