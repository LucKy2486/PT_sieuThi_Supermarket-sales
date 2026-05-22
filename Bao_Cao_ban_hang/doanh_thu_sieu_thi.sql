create database doanh_thu_sieu_thi_db;

use doanh_thu_sieu_thi_db;

Select * From doanh_thu_sieu_thi;

Describe doanh_thu_sieu_thi;

-- chế độ an toàn
SET SQL_SAFE_UPDATES = 0;
SELECT COUNT(*) AS TongSoBanGhi
FROM doanh_thu_sieu_thi;
#tông danh thu
SELECT ROUND(SUM(Revenue), 2) AS TongDoanhThu_USD
FROM doanh_thu_sieu_thi;
#lợi nhuận TB
SELECT ROUND(AVG(Gross_income), 2) AS LoiNhuanGopTrungBinh
FROM doanh_thu_sieu_thi;
#Date
-- Thêm cột Date_clean
ALTER TABLE doanh_thu_sieu_thi
ADD COLUMN Date_clean DATE;

-- Lấy dữ liệu cột này chuyển sang cột Date_clean
UPDATE doanh_thu_sieu_thi
SET Date_clean = STR_TO_DATE(Ngay_giao_dich, '%d/%m/%Y');

-- Xóa cột gốc
ALTER TABLE doanh_thu_sieu_thi
DROP COLUMN Ngay_giao_dich;

-- Thay đổi tên Date_clean thành Ngay_giao_dich
ALTER TABLE doanh_thu_sieu_thi
CHANGE COLUMN Date_clean Ngay_giao_dich Date;


#Time
-- Thêm cột Time_clean
ALTER TABLE doanh_thu_sieu_thi
ADD COLUMN Time_clean Time;

-- Lấy dữ liệu cột này chuyển sang cột Time_clean
UPDATE doanh_thu_sieu_thi
SET Time_clean = STR_TO_DATE(Gio_giao_dich, '%l:%i:%s %p');

-- Xóa cột gốc
ALTER TABLE doanh_thu_sieu_thi
DROP COLUMN Gio_giao_dich;

-- Thay đổi tên Time_clean thành Gio_giao_dich
ALTER TABLE doanh_thu_sieu_thi
CHANGE COLUMN Time_clean Gio_giao_dich Time;
--
	LOAD DATA INFILE 'doanh_thu_sieu_thi.csv'
	INTO TABLE sales
	FIELDS TERMINATED BY ','
	IGNORE 1 LINES;


-- Thay dôi kiểu dữ liệu
ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Ma_hoa_don VARCHAR(100);

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Chi_nhanh CHAR(100);

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Thanh_pho VARCHAR(100);

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Loai_khach_hang VARCHAR(100);

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Gioi_tinh VARCHAR(50);

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Dong_san_pham VARCHAR(100);

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Don_gia Float;

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN `Thue_5%` FLOAT;

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Tong_tien FLOAT;

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Phuong_thuc_thanh_toan varchar(100);

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Gia_von FLOAT;

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Ty_suat_loi_nhuan FLOAT;

ALTER TABLE doanh_thu_sieu_thi
MODIFY COLUMN Danh_gia FLOAT;
-------------------------------------
-- Thêm table
ALTER TABLE doanh_thu_sieu_thi
ADD COLUMN Month INT,
ADD COLUMN Revenue FLOAT,
ADD COLUMN Profit FLOAT;

UPDATE doanh_thu_sieu_thi
SET Month = MONTH(Ngay_giao_dich),
    Revenue = Tong_tien,
    Profit = Loi_nhuan_gop;
-------------------------------------
#Truy Vấn
#So sánh lợi nhuận theo dòng sản phẩm
SELECT 
    Dong_san_pham AS LoaiSanPham,
    ROUND(SUM(Revenue), 2) AS TongDoanhThu,
    ROUND(SUM(Gia_von), 2) AS TongGiaVon
FROM doanh_thu_sieu_thi
GROUP BY Dong_san_pham

#Chi nhánh nào mang lại doanh thu cao nhất?
SELECT Chi_nhanh, SUM(Revenue) AS DoanhThu
FROM doanh_thu_sieu_thi
GROUP BY Chi_nhanh
ORDER BY DoanhThu DESC;

#GD theo giờ
SELECT 
    Gio_giao_dich AS Gio,
    ROUND(SUM(Tong_tien), 2) AS TongDoanhThu
FROM doanh_thu_sieu_thi
GROUP BY Gio_giao_dich
ORDER BY Gio_giao_dich;

#Doanh thu theo giới tính
SELECT 
    Gioi_tinh,
    SUM(Tong_tien) AS Tong_doanh_thu,
    AVG(Tong_tien) AS Trung_binh_hoa_don
FROM doanh_thu_sieu_thi
GROUP BY Gioi_tinh
ORDER BY Tong_doanh_thu DESC;

#Theo phân loại khách hàng
SELECT Loai_khach_hang,
       COUNT(*) AS So_Don_Hang,
       SUM(Revenue) AS TongDoanhThu,
       AVG(Danh_gia) AS Avg_Danh_gia
FROM doanh_thu_sieu_thi
GROUP BY Loai_khach_hang;

#Tỷ lệ doanh thu giữa các thành phố
SELECT 
    Thanh_pho,
    ROUND(SUM(Tong_tien) / (SELECT SUM(Tong_tien) FROM doanh_thu_sieu_thi) * 100, 2) AS Ti_le_doanh_thu
FROM doanh_thu_sieu_thi
GROUP BY Thanh_pho;

#Tổng doanh thu theo tháng, chi nhánh, phương thức thanh toán
SELECT 
    DATE_FORMAT(Ngay_giao_dich, '%Y-%m') AS Thang,
    Chi_nhanh,
    Phuong_thuc_thanh_toan,
    SUM(Tong_tien) AS Tong_doanh_thu
FROM doanh_thu_sieu_thi
GROUP BY Thang, Chi_nhanh, Phuong_thuc_thanh_toan
ORDER BY Thang, Chi_nhanh;

#Tỷ trọng doanh thu theo loại sản phẩm
SELECT 
    Dong_san_pham AS LoaiSanPham,
    ROUND(SUM(Revenue), 2) AS TongDoanhThu,
    ROUND(SUM(Revenue) / (SELECT SUM(Revenue) FROM doanh_thu_sieu_thi) * 100, 2) AS TyLeDoanhThu
FROM doanh_thu_sieu_thi
GROUP BY Dong_san_pham
ORDER BY TyLeDoanhThu DESC;

#Doanh thu trung bình theo loại khách hàng (Member/Normal)
SELECT 
    Loai_khach_hang,
    ROUND(AVG(Tong_tien), 2) AS Doanh_thu_trung_binh
FROM doanh_thu_sieu_thi
GROUP BY Loai_khach_hang;
-------------------------------------

#Loại sản phẩm nào được ưa chuộng nhất?
#Theo Số lượng đơn hàng
SELECT Dong_san_pham, COUNT(*) AS SoLuongDonHang
FROM doanh_thu_sieu_thi
GROUP BY Dong_san_pham
ORDER BY SoLuongDonHang DESC
LIMIT 1;

#Theo doanh thu
SELECT Dong_san_pham, SUM(Revenue) AS DoanhThu
FROM doanh_thu_sieu_thi
GROUP BY Dong_san_pham
ORDER BY DoanhThu DESC;


#Phương thức thanh toán nào phổ biến nhất?
SELECT Phuong_thuc_thanh_toan, COUNT(*) AS SoLuong
FROM doanh_thu_sieu_thi
GROUP BY Phuong_thuc_thanh_toan
ORDER BY SoLuong DESC;


#Yếu tố nào ảnh hưởng đến tổng doanh thu và sự hài lòng của khách hàng (Rating)?
#Theo sản phẩm
SELECT Dong_san_pham,
       AVG(Danh_gia) AS Avg_Danh_gia,
       SUM(Revenue) AS TongDoanhThu
FROM doanh_thu_sieu_thi
GROUP BY Dong_san_pham
ORDER BY TongDoanhThu DESC;

#Theo chi nhánh
SELECT Chi_nhanh,
       AVG(Danh_gia) AS Avg_Danh_gia,
       SUM(Revenue) AS TongDoanhThu
FROM doanh_thu_sieu_thi
GROUP BY Chi_nhanh;

#Có sự khác biệt nào giữa khách hàng nam và nữ, hoặc giữa thành viên và khách vãng lai không?
#Theo giới tính
SELECT Gioi_tinh,
       COUNT(*) AS SoLuongDonHang,
       SUM(Revenue) AS TongDoanhThu,
       AVG(Danh_gia) AS Avg_Danh_gia
FROM doanh_thu_sieu_thi
GROUP BY Gioi_tinh;

#Tông danh thu theo thánh
SELECT 
    DATE_FORMAT(Ngay_giao_dich, '%Y-%m') AS Thang,
    SUM(Tong_tien) AS Tong_doanh_thu
FROM doanh_thu_sieu_thi
GROUP BY Thang
ORDER BY Thang;

#Sản phẩm có doanh thu cao nhất
SELECT 
    Dong_san_pham,
    SUM(Tong_tien) AS Tong_doanh_thu
FROM doanh_thu_sieu_thi
GROUP BY Dong_san_pham
ORDER BY Tong_doanh_thu DESC
LIMIT 1;
#Điểm đánh giá trung bình theo chi nhánh
SELECT 
    Chi_nhanh,
    ROUND(AVG(Danh_gia), 2) AS Diem_danh_gia_tb
FROM doanh_thu_sieu_thi
GROUP BY Chi_nhanh
ORDER BY Diem_danh_gia_tb DESC;

#Thống kê doanh thu theo phương thức thanh toán
SELECT 
    Phuong_thuc_thanh_toan,
    COUNT(*) AS So_giao_dich,
    ROUND(SUM(Tong_tien), 2) AS Tong_doanh_thu
FROM doanh_thu_sieu_thi
GROUP BY Phuong_thuc_thanh_toan
ORDER BY Tong_doanh_thu DESC;
