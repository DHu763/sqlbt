-- =====================================================================
-- BÀI TẬP LUYỆN TRUY VẤN – CSDL rikkei_shop (38 câu, 4 mức: một bảng → JOIN → truy vấn lồng → thử thách)
--
-- CHUẨN BỊ
--   Mở 00_tao_csdl_rikkei_shop.sql trong MySQL Workbench / DBeaver và chạy CẢ FILE một lần.
--   (Nếu đang chạy dự án rikkei-shop-starter thì dùng: npm run db:reset)
--
-- CÁCH LÀM (được dùng AI bản miễn phí: ChatGPT, Gemini, Copilot…)
--   1. Dán phần CREATE TABLE trong 00_tao_csdl_rikkei_shop.sql vào khung chat để AI biết cấu trúc bảng.
--   2. Hỏi AI từng câu, chép câu SQL vào chỗ "Bài làm", chạy thử.
--   3. So với "Kết quả mong đợi" (số dòng + giá trị dòng đầu; tên cột / thứ tự cột có thể khác). Không khớp → đọc lại SQL,
--      tìm xem thiếu kiến thức SQL nào (NULL, LEFT JOIN, HAVING, thứ tự sắp xếp…), sửa prompt, hỏi lại.
--   4. Ghi vào prompts.md: prompt đầu tiên, câu SQL sai, kiến thức đã dùng để sửa, prompt đã sửa.
--
-- Mọi câu chỉ ĐỌC dữ liệu (SELECT). Lỡ làm thay đổi dữ liệu thì chạy lại file 00.
-- =====================================================================
USE rikkei_shop;

-- #####################################################################
-- MỨC 1. MỘT BẢNG – SELECT, WHERE, ORDER BY, LIMIT, HÀM GỘP, GROUP BY, HAVING
-- #####################################################################

-- Câu 1.1. Liệt kê SKU, tên, giá của các sản phẩm ĐANG BÁN. Giá cao xếp trước;
--          cùng giá thì id nhỏ xếp trước.
-- Kết quả mong đợi: 24 dòng · dòng đầu: LT-002 | Laptop Rikkei Pro 16 | 32990000
-- Bài làm:
SELECT sku, name, price
FROM products
WHERE is_active = 1
ORDER BY price DESC, id ASC;

-- Câu 1.2. Sản phẩm đang bán "sắp hết hàng" (tồn kho từ 1 đến 5): id, SKU, tên, tồn kho.
--          Tồn kho ít xếp trước.
-- Kết quả mong đợi: 6 dòng · dòng đầu: 9 | KB-004 | Bàn phím cơ phiên bản giới hạn | 1
-- Bài làm:
SELECT id, sku, name, stock
FROM products
WHERE is_active = 1
AND stock BETWEEN 1 AND 5
ORDER BY stock ASC;

-- Câu 1.3. Tìm các sản phẩm có tên chứa cụm từ "không dây".
-- Kết quả mong đợi: 3 dòng · dòng đầu: 7 | Bàn phím cơ không dây K75 | 1290000
-- Bài làm:
SELECT id, name, price
FROM products
WHERE name LIKE '%không dây%';

-- Câu 1.4. Chuột (SKU bắt đầu bằng "MS-") hoặc tai nghe (SKU bắt đầu bằng "HP-") đang bán,
--          còn hàng, giá dưới 1.000.000. Giá thấp xếp trước.
-- Kết quả mong đợi: 6 dòng · dòng đầu: 12 | MS-001 | Chuột không dây M1 | 290000 | 60
-- Bài làm:
SELECT id, sku, name, price, stock
FROM products
WHERE is_active = 1
AND stock > 0
AND price < 1000000
AND (
    sku LIKE 'MS-%'
    OR sku LIKE 'HP-%'
)
ORDER BY price ASC;

-- Câu 1.5. Có bao nhiêu tài khoản cho mỗi vai trò (customer / admin)?
-- Kết quả mong đợi: 2 dòng · dòng đầu: customer | 8
-- Bài làm:
SELECT role, COUNT(*) AS so_tai_khoan
FROM users
GROUP BY role;

-- Câu 1.6. Hồ sơ của những người sinh từ 01/01/2000 đến 31/12/2003: user_id, số điện thoại,
--          ngày sinh. Người lớn tuổi hơn xếp trước.
-- Kết quả mong đợi: 4 dòng · dòng đầu: 6 | 0955555555 | 2000-07-07
-- Bài làm:
SELECT user_id, phone, birthday
FROM user_profiles
WHERE birthday BETWEEN '2000-01-01' AND '2003-12-31'
ORDER BY birthday ASC;

-- Câu 1.7. Với mỗi trạng thái đơn (pending / paid / cancelled): số đơn và tổng tiền.
-- Kết quả mong đợi: 3 dòng · dòng đầu: pending | 3 | 39650000
-- Bài làm:
SELECT status,
       COUNT(*) AS so_don,
       SUM(total) AS tong_tien
FROM orders
GROUP BY status;

-- Câu 1.8. Đơn ĐÃ THANH TOÁN có giá trị lớn nhất: mã đơn, tổng tiền, thời điểm đặt.
-- Kết quả mong đợi: 1 dòng · dòng đầu: RK-2026-000016 | 104450000 | 2026-07-06 14:10:00
-- Bài làm:
SELECT code, total, created_at
FROM orders
WHERE status = 'paid'
ORDER BY total DESC
LIMIT 1;

-- Câu 1.9. Doanh thu theo tháng (chỉ đơn paid), chỉ hiện những tháng có doanh thu
--          từ 30.000.000 trở lên: tháng (dạng 2026-01), số đơn, doanh thu.
-- Kết quả mong đợi: 4 dòng · dòng đầu: 2026-04 | 2 | 48940000
-- Bài làm:
SELECT DATE_FORMAT(created_at, '%Y-%m') AS thang,
       COUNT(*) AS so_don,
       SUM(total) AS doanh_thu
FROM orders
WHERE status = 'paid'
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
HAVING SUM(total) >= 30000000
ORDER BY thang ASC;

-- Câu 1.10. Trang 3 của danh sách sản phẩm đang bán (mỗi trang 5 sản phẩm), giá tăng dần.
-- Kết quả mong đợi: 5 dòng · dòng đầu: 22 | HP-002 | Tai nghe không dây Buds | 990000
-- Bài làm:
SELECT id, sku, name, price
FROM products
WHERE is_active = 1
ORDER BY price ASC, id ASC
LIMIT 5 OFFSET 10;

-- Câu 1.11. Với mỗi danh mục (category_id): số sản phẩm đang bán, giá thấp nhất, giá cao nhất,
--           giá trung bình (làm tròn đến đồng).
-- Kết quả mong đợi: 5 dòng · dòng đầu: 1 | 4 | 12490000 | 32990000 | 22990000
-- Bài làm:
SELECT category_id,
       COUNT(*) AS so_san_pham,
       MIN(price) AS gia_thap_nhat,
       MAX(price) AS gia_cao_nhat,
       ROUND(AVG(price), 0) AS gia_trung_binh
FROM products
WHERE is_active = 1
GROUP BY category_id
ORDER BY category_id ASC;

-- Câu 1.12. Mỗi nhãn (tag_id) đang được gắn cho bao nhiêu sản phẩm? Chỉ hiện nhãn gắn cho
--           từ 6 sản phẩm trở lên, nhiều xếp trước. (Chỉ dùng bảng product_tags.)
-- Kết quả mong đợi: 2 dòng · dòng đầu: 1 | 7
-- Bài làm:
SELECT tag_id,
       COUNT(*) AS so_san_pham
FROM product_tags
GROUP BY tag_id
HAVING COUNT(*) >= 6
ORDER BY so_san_pham DESC;

-- Câu 1.13. Những đơn được đặt vào buổi tối (từ 18:00 trở đi): mã đơn, thời điểm, trạng thái.
-- Kết quả mong đợi: 4 dòng · dòng đầu: RK-2026-000003 | 2026-01-22 19:54:00 | paid
-- Bài làm:
SELECT code, created_at, status
FROM orders
WHERE TIME(created_at) >= '18:00:00'
ORDER BY created_at ASC;

-- #####################################################################
-- MỨC 2. NHIỀU BẢNG – INNER JOIN, LEFT JOIN, BẢNG NỐI n-n
-- #####################################################################

-- Câu 2.1. Sản phẩm đang bán thuộc danh mục "Chuột" hoặc "Tai nghe": tên sản phẩm,
--          tên danh mục, giá. Lọc theo TÊN danh mục (không được ghi cứng id).
-- Kết quả mong đợi: 10 dòng · dòng đầu: Chuột có dây cơ bản | Chuột | 150000
-- Bài làm:
SELECT p.name AS ten_san_pham,
       c.name AS ten_danh_muc,
       p.price
FROM products p
JOIN categories c
ON p.category_id = c.id
WHERE p.is_active = 1
AND c.name IN ('Chuột', 'Tai nghe')
ORDER BY c.name ASC, p.id ASC;

-- Câu 2.2. Các nhãn của sản phẩm "Bàn phím gaming RGB".
-- Kết quả mong đợi: 2 dòng · dòng đầu: 2 | Giảm giá
-- Bài làm:
SELECT t.id, t.name
FROM products p
JOIN product_tags pt
ON p.id = pt.product_id
JOIN tags t
ON pt.tag_id = t.id
WHERE p.name = 'Bàn phím gaming RGB';

-- Câu 2.3. Sản phẩm đang bán có nhãn "Gaming": SKU, tên, giá. Giá thấp xếp trước.
-- Kết quả mong đợi: 5 dòng · dòng đầu: MS-002 | Chuột gaming Viper | 690000
-- Bài làm:
SELECT p.sku, p.name, p.price
FROM products p
JOIN product_tags pt
ON p.id = pt.product_id
JOIN tags t
ON pt.tag_id = t.id
WHERE p.is_active = 1
AND t.name = 'Gaming'
ORDER BY p.price ASC, p.id ASC;

-- Câu 2.4. Mỗi sản phẩm đang bán và SỐ NHÃN đã gắn – kể cả sản phẩm chưa có nhãn nào (phải ra 0).
--          Ít nhãn xếp trước.
-- Kết quả mong đợi: 24 dòng · dòng đầu: 11 | Bàn phím mini 60% | 0
-- Bài làm:
SELECT p.id,
       p.name,
       COUNT(pt.tag_id) AS so_nhan
FROM products p
LEFT JOIN product_tags pt
ON p.id = pt.product_id
WHERE p.is_active = 1
GROUP BY p.id, p.name
ORDER BY so_nhan ASC, p.id ASC;

-- Câu 2.5. Danh sách khách hàng (role customer) kèm số điện thoại và địa chỉ – kể cả khách
--          chưa có hồ sơ (hiện chữ "Chưa cập nhật").
-- Kết quả mong đợi: 8 dòng · dòng đầu: 2 | Khách A Nguyễn | 0911111111 | Hà Nội
-- Bài làm:
SELECT u.id,
       u.full_name,
       COALESCE(up.phone, 'Chưa cập nhật') AS phone,
       COALESCE(up.address, 'Chưa cập nhật') AS address
FROM users u
LEFT JOIN user_profiles up
ON u.id = up.user_id
WHERE u.role = 'customer'
ORDER BY u.id ASC;

-- Câu 2.6. Chi tiết đơn "RK-2026-000003": tên khách, tên sản phẩm, số lượng, đơn giá, thành tiền.
-- Kết quả mong đợi: 3 dòng · dòng đầu: RK-2026-000003 | Khách A Nguyễn | Bàn phím cơ không dây K75 | 1 | 1290000 | 1290000
-- Bài làm:
SELECT o.code,
       u.full_name,
       p.name,
       oi.quantity,
       oi.unit_price,
       oi.quantity * oi.unit_price AS thanh_tien
FROM orders o
JOIN users u
ON o.user_id = u.id
JOIN order_items oi
ON o.id = oi.order_id
JOIN products p
ON oi.product_id = p.id
WHERE o.code = 'RK-2026-000003';

-- Câu 2.7. Danh sách MỌI đơn hàng kèm tên khách; đơn của tài khoản đã xóa hiện
--          "(tài khoản đã xóa)". Đơn mới nhất xếp trước.
-- Kết quả mong đợi: 24 dòng · dòng đầu: RK-2026-000024 | (tài khoản đã xóa) | pending | 27490000 | 2026-10-23 11:13:00
-- Bài làm:
SELECT o.code,
       COALESCE(u.full_name, '(tài khoản đã xóa)') AS ten_khach,
       o.status,
       o.total,
       o.created_at
FROM orders o
LEFT JOIN users u
ON o.user_id = u.id
ORDER BY o.created_at DESC;

-- Câu 2.8. Số lượng đã bán và doanh thu theo TÊN danh mục, chỉ tính đơn paid.
--          Doanh thu cao xếp trước.
-- Kết quả mong đợi: 5 dòng · dòng đầu: Laptop | 10 | 256400000
-- Bài làm:
SELECT c.name,
       SUM(oi.quantity) AS so_luong_da_ban,
       SUM(oi.quantity * oi.unit_price) AS doanh_thu
FROM categories c
JOIN products p
ON c.id = p.category_id
JOIN order_items oi
ON p.id = oi.product_id
JOIN orders o
ON oi.order_id = o.id
WHERE o.status = 'paid'
GROUP BY c.id, c.name
ORDER BY doanh_thu DESC;

-- Câu 2.9. Kiểm tra dữ liệu: có đơn nào mà orders.total KHÁC tổng thành tiền các dòng hàng không?
--          Hiện mã đơn, total, tổng tính lại.
-- Kết quả mong đợi: 0 dòng · dòng đầu: (không có dòng nào)
-- Bài làm:
SELECT c.name,
       SUM(oi.quantity) AS so_luong_da_ban,
       SUM(oi.quantity * oi.unit_price) AS doanh_thu
FROM categories c
JOIN products p
ON c.id = p.category_id
JOIN order_items oi
ON p.id = oi.product_id
JOIN orders o
ON oi.order_id = o.id
WHERE o.status = 'paid'
GROUP BY c.id, c.name
ORDER BY doanh_thu DESC;

-- Câu 2.10. Khách có địa chỉ "Hà Nội" (theo hồ sơ): mỗi người có bao nhiêu đơn paid và tổng chi.
--           Khách Hà Nội chưa có đơn paid nào cũng phải hiện (0 đơn, 0 đồng).
-- Kết quả mong đợi: 2 dòng · dòng đầu: 2 | Khách A Nguyễn | 4 | 31100000
-- Bài làm:
SELECT u.id,
       u.full_name,
       COUNT(o.id) AS so_don_paid,
       COALESCE(SUM(o.total), 0) AS tong_chi
FROM users u
JOIN user_profiles up
ON u.id = up.user_id
LEFT JOIN orders o
ON u.id = o.user_id
AND o.status = 'paid'
WHERE u.role = 'customer'
AND up.address = 'Hà Nội'
GROUP BY u.id, u.full_name
ORDER BY u.id ASC;

-- Câu 2.11. Những đơn có mua "Tai nghe chống ồn Pro": mã đơn, tên khách, số lượng, trạng thái đơn.
-- Kết quả mong đợi: 4 dòng · dòng đầu: RK-2026-000001 | Khách A Nguyễn | 1 | paid
-- Bài làm:
SELECT o.code,
       u.full_name,
       oi.quantity,
       o.status
FROM orders o
JOIN users u
ON o.user_id = u.id
JOIN order_items oi
ON o.id = oi.order_id
JOIN products p
ON oi.product_id = p.id
WHERE p.name = 'Tai nghe chống ồn Pro'
ORDER BY o.code ASC;

-- #####################################################################
-- MỨC 3. TRUY VẤN LỒNG – IN, EXISTS, NOT EXISTS, LỒNG TƯƠNG QUAN, BẢNG DẪN XUẤT
-- #####################################################################

-- Câu 3.1. Sản phẩm CHƯA TỪNG xuất hiện trong đơn hàng nào: id, SKU, tên, đang bán hay không.
-- Kết quả mong đợi: 6 dòng · dòng đầu: 5 | LT-005 | Laptop văn phòng Office 13 | 0
-- Bài làm:
SELECT p.id,
       p.sku,
       p.name,
       p.is_active
FROM products p
WHERE NOT EXISTS (
    SELECT 1
    FROM order_items oi
    WHERE oi.product_id = p.id
);

-- Câu 3.2. Sản phẩm đang bán có giá CAO HƠN giá trung bình của CHÍNH danh mục chứa nó.
-- Kết quả mong đợi: 8 dòng · dòng đầu: 2 | Laptop Rikkei Pro 16 | 1 | 32990000
-- Bài làm:
SELECT p.id,
       p.name,
       p.category_id,
       p.price
FROM products p
WHERE p.is_active = 1
AND p.price > (
    SELECT AVG(p2.price)
    FROM products p2
    WHERE p2.category_id = p.category_id
    AND p2.is_active = 1
);

-- Câu 3.3. Khách hàng (role customer) CHƯA TỪNG đặt đơn nào.
-- Kết quả mong đợi: 1 dòng · dòng đầu: 9 | Khách K Bùi (chưa mua) | khach.k@example.com
-- Bài làm:
SELECT u.id,
       u.full_name,
       u.email
FROM users u
WHERE u.role = 'customer'
AND NOT EXISTS (
    SELECT 1
    FROM orders o
    WHERE o.user_id = u.id
);

-- Câu 3.4. Khách đã mua CẢ Laptop LẪN Tai nghe (trong các đơn paid, không cần cùng một đơn).
-- Kết quả mong đợi: 4 dòng · dòng đầu: 3 | Khách B Trần
-- Bài làm:
SELECT u.id,
       u.full_name
FROM users u
WHERE u.role = 'customer'
AND EXISTS (
    SELECT 1
    FROM orders o
    JOIN order_items oi
    ON o.id = oi.order_id
    JOIN products p
    ON oi.product_id = p.id
    JOIN categories c
    ON p.category_id = c.id
    WHERE o.user_id = u.id
    AND o.status = 'paid'
    AND c.name = 'Laptop'
)
AND EXISTS (
    SELECT 1
    FROM orders o
    JOIN order_items oi
    ON o.id = oi.order_id
    JOIN products p
    ON oi.product_id = p.id
    JOIN categories c
    ON p.category_id = c.id
    WHERE o.user_id = u.id
    AND o.status = 'paid'
    AND c.name = 'Tai nghe'
);

-- Câu 3.5. Đơn paid có tổng tiền LỚN HƠN mức trung bình của các đơn paid: mã đơn, tổng tiền.
-- Kết quả mong đợi: 8 dòng · dòng đầu: RK-2026-000016 | 104450000
-- Bài làm:
SELECT code, total
FROM orders
WHERE status = 'paid'
AND total > (
    SELECT AVG(total)
    FROM orders
    WHERE status = 'paid'
)
ORDER BY total DESC;

-- Câu 3.6. Khách có tổng chi tiêu (đơn paid) CAO NHẤT. Nếu nhiều người bằng nhau thì hiện tất cả
--          (không được dùng LIMIT 1).
-- Kết quả mong đợi: 1 dòng · dòng đầu: 3 | Khách B Trần | 129800000
-- Bài làm:
WITH chi_tieu AS (
    SELECT u.id,
           u.full_name,
           SUM(o.total) AS tong_chi
    FROM users u
    JOIN orders o
    ON u.id = o.user_id
    WHERE u.role = 'customer'
    AND o.status = 'paid'
    GROUP BY u.id, u.full_name
)
SELECT id,
       full_name,
       tong_chi
FROM chi_tieu
WHERE tong_chi = (
    SELECT MAX(tong_chi)
    FROM chi_tieu
);

-- Câu 3.7. Sản phẩm BÁN CHẠY NHẤT (theo tổng số lượng, đơn paid) của MỖI danh mục.
--          Bằng nhau thì hiện hết.
-- Kết quả mong đợi: 8 dòng · dòng đầu: 1 | Laptop Rikkei Pro 16 | 4
-- Bài làm:
WITH doanh_so AS (
    SELECT p.category_id,
           p.id,
           p.name,
           SUM(oi.quantity) AS so_luong_ban
    FROM products p
    JOIN order_items oi
    ON p.id = oi.product_id
    JOIN orders o
    ON oi.order_id = o.id
    WHERE o.status = 'paid'
    GROUP BY p.category_id, p.id, p.name
)
SELECT ds.category_id,
       ds.name,
       ds.so_luong_ban
FROM doanh_so ds
WHERE ds.so_luong_ban = (
    SELECT MAX(ds2.so_luong_ban)
    FROM doanh_so ds2
    WHERE ds2.category_id = ds.category_id
)
ORDER BY ds.category_id ASC;

-- Câu 3.8. Doanh thu (đơn paid) theo danh mục – hiện CẢ danh mục chưa bán được gì (doanh thu 0).
-- Kết quả mong đợi: 6 dòng · dòng đầu: 1 | Laptop | 256400000
-- Bài làm:
SELECT c.id,
       c.name,
       COALESCE(
           SUM(
               CASE
                   WHEN o.status = 'paid'
                   THEN oi.quantity * oi.unit_price
                   ELSE 0
               END
           ), 0
       ) AS doanh_thu
FROM categories c
LEFT JOIN products p
ON c.id = p.category_id
LEFT JOIN order_items oi
ON p.id = oi.product_id
LEFT JOIN orders o
ON oi.order_id = o.id
GROUP BY c.id, c.name
ORDER BY c.id ASC;

-- Câu 3.9. Danh mục có doanh thu (đơn paid) CAO HƠN doanh thu trung bình của các danh mục ĐÃ BÁN ĐƯỢC.
-- Kết quả mong đợi: 1 dòng · dòng đầu: Laptop | 256400000
-- Bài làm:
WITH doanh_thu_danh_muc AS (
    SELECT c.id,
           c.name,
           COALESCE(
               SUM(
                   CASE
                       WHEN o.status = 'paid'
                       THEN oi.quantity * oi.unit_price
                       ELSE 0
                   END
               ), 0
           ) AS doanh_thu
    FROM categories c
    LEFT JOIN products p
    ON c.id = p.category_id
    LEFT JOIN order_items oi
    ON p.id = oi.product_id
    LEFT JOIN orders o
    ON oi.order_id = o.id
    GROUP BY c.id, c.name
)
SELECT name,
       doanh_thu
FROM doanh_thu_danh_muc
WHERE doanh_thu > (
    SELECT AVG(doanh_thu)
    FROM doanh_thu_danh_muc
    WHERE doanh_thu > 0
)
ORDER BY doanh_thu DESC;

-- #####################################################################
-- MỨC 4. THỬ THÁCH TỔNG HỢP
-- #####################################################################

-- Câu 4.1. "Khách thân thiết": có từ 3 đơn paid trở lên VÀ tổng chi từ 20.000.000 trở lên.
--          Hiện: tên, địa chỉ (chưa có hồ sơ thì "Chưa cập nhật"), số đơn paid, tổng chi,
--          thời điểm đặt đơn paid gần nhất. Tổng chi cao xếp trước.
-- Kết quả mong đợi: 4 dòng · dòng đầu: Khách B Trần | Đà Nẵng | 3 | 129800000 | 2026-07-06 14:10:00
-- Bài làm:
SELECT u.full_name,
       COALESCE(up.address, 'Chưa cập nhật') AS address,
       COUNT(o.id) AS so_don_paid,
       SUM(o.total) AS tong_chi,
       MAX(o.created_at) AS don_gan_nhat
FROM users u
LEFT JOIN user_profiles up
ON u.id = up.user_id
JOIN orders o
ON u.id = o.user_id
WHERE u.role = 'customer'
AND o.status = 'paid'
GROUP BY u.id, u.full_name, up.address
HAVING COUNT(o.id) >= 3
AND SUM(o.total) >= 20000000
ORDER BY tong_chi DESC;

-- Câu 4.2. Tỉ lệ hủy đơn (%) của từng khách có ít nhất một đơn, làm tròn 1 chữ số thập phân.
--          Tỉ lệ cao xếp trước.
-- Kết quả mong đợi: 7 dòng · dòng đầu: Khách C Lê | 5 | 2 | 40
-- Bài làm:
SELECT u.full_name,
       COUNT(o.id) AS tong_don,
       SUM(
           CASE
               WHEN o.status = 'cancelled' THEN 1
               ELSE 0
           END
       ) AS so_don_huy,
       ROUND(
           SUM(
               CASE
                   WHEN o.status = 'cancelled' THEN 1
                   ELSE 0
               END
           ) * 100.0 / COUNT(o.id),
           1
       ) AS ti_le_huy
FROM users u
JOIN orders o
ON u.id = o.user_id
WHERE u.role = 'customer'
GROUP BY u.id, u.full_name
ORDER BY ti_le_huy DESC;

-- Câu 4.3. Mã đơn TIẾP THEO mà hệ thống sẽ cấp cho năm 2026, đọc từ bảng order_counters
--          (dạng RK-2026-000025).
-- Kết quả mong đợi: 1 dòng · dòng đầu: RK-2026-000025
-- Bài làm:
SELECT CONCAT(
    'RK-',
    year,
    '-',
    LPAD(last_no + 1, 6, '0')
) AS ma_don_tiep_theo
FROM order_counters
WHERE year = 2026;

-- Câu 4.4. (a) Doanh thu (đơn paid) theo từng NHÃN.
--          (b) So tổng doanh thu của mọi nhãn ở câu (a) với tổng doanh thu thật của cửa hàng.
--              Giải thích vì sao hai con số khác nhau.
-- Kết quả mong đợi: 5 dòng · dòng đầu: Mới | 204370000
-- Kết quả mong đợi: 1 dòng · dòng đầu: 443160000 | 348420000
-- Bài làm:
SELECT t.name,
       COALESCE(
           SUM(
               CASE
                   WHEN o.status = 'paid'
                   THEN oi.quantity * oi.unit_price
                   ELSE 0
               END
           ), 0
       ) AS doanh_thu
FROM tags t
LEFT JOIN product_tags pt
ON t.id = pt.tag_id
LEFT JOIN products p
ON pt.product_id = p.id
LEFT JOIN order_items oi
ON p.id = oi.product_id
LEFT JOIN orders o
ON oi.order_id = o.id
GROUP BY t.id, t.name
ORDER BY doanh_thu DESC;

SELECT
(
    SELECT SUM(doanh_thu)
    FROM (
        SELECT t.id,
               SUM(oi.quantity * oi.unit_price) AS doanh_thu
        FROM tags t
        JOIN product_tags pt
        ON t.id = pt.tag_id
        JOIN products p
        ON pt.product_id = p.id
        JOIN order_items oi
        ON p.id = oi.product_id
        JOIN orders o
        ON oi.order_id = o.id
        WHERE o.status = 'paid'
        GROUP BY t.id
    ) AS doanh_thu_nhan
) AS tong_doanh_thu_cac_nhan,
(
    SELECT SUM(total)
    FROM orders
    WHERE status = 'paid'
) AS tong_doanh_thu_thuc;

-- Câu 4.5. So sánh doanh thu (đơn paid) mỗi tháng với tháng liền trước: tháng, doanh thu,
--          doanh thu tháng trước, chênh lệch. Tháng đầu tiên không có tháng trước thì để NULL.
-- Kết quả mong đợi: 9 dòng · dòng đầu: 2026-01 | 29120000 | NULL | NULL
-- Bài làm:
WITH doanh_thu_thang AS (
    SELECT DATE_FORMAT(created_at, '%Y-%m') AS thang,
           SUM(total) AS doanh_thu
    FROM orders
    WHERE status = 'paid'
    GROUP BY DATE_FORMAT(created_at, '%Y-%m')
),
so_sanh AS (
    SELECT thang,
           doanh_thu,
           LAG(doanh_thu) OVER (
               ORDER BY thang
           ) AS doanh_thu_thang_truoc
    FROM doanh_thu_thang
)
SELECT thang,
       doanh_thu,
       doanh_thu_thang_truoc,
       doanh_thu - doanh_thu_thang_truoc AS chenh_lech
FROM so_sanh
ORDER BY thang ASC;


