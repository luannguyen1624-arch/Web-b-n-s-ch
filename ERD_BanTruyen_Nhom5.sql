/* =====================================================================================
   ĐỒ ÁN NHÓM 5 — WEBSITE BÁN TRUYỆN TRANH & SÁCH
   MÔ HÌNH CƠ SỞ DỮ LIỆU (SQL SERVER 2019+)
   -------------------------------------------------------------------------------------
   Nguồn thiết kế : Product_Backlog_Ban_Truyen_Nhóm_5.xlsx (22 user story RQ01–RQ22)
   Quy ước tên    : Tên bảng/cột là tiếng Việt KHÔNG DẤU (chuẩn định danh SQL Server).
                    Bảng hiển thị tiếng Việt có dấu trên sơ đồ ERD.
   Ánh xạ tên     : TaiKhoan = Tài khoản              | DiaChiNhanHang = Địa chỉ nhận hàng
                    DatLaiMatKhau = Đặt lại mật khẩu    | DanhMuc        = Danh mục
                    TacGia = Tác giả                   | Truyen         = Truyện
                    TruyenTacGia = Truyện – Tác giả    | TapTruyen      = Tập truyện
                    GioHang         = Giỏ hàng         | DonHang        = Đơn hàng
                    ChiTietDonHang = Chi tiết đơn hàng | LichSuTrangThaiDonHang = Lịch sử trạng thái đơn hàng
                    ThanhToan = Thanh toán             | DanhGia        = Đánh giá
                    MaGiamGIa = Mã giảm giá            | LichSuDungMaGiamGia = Lịch sử dùng mã giảm giá
   -------------------------------------------------------------------------------------
   QUY TẮC KỸ THUẬT ĐÃ ÁP DỤNG
   1. Tiền tệ dùng DECIMAL(18,2) — không dùng FLOAT/REAL để tránh sai số làm tròn.
   2. Chuỗi tiếng Việt dùng NVARCHAR; chuỗi ASCII (email, hash, mã giao dịch) dùng VARCHAR.
   3. Thời gian dùng DATETIME2(0) — không dùng DATETIME (độ chính xác thấp, tốn 8 byte).
   4. Mọi khóa ngoại để NO ACTION: tránh lỗi 1785 "multiple cascade paths" của SQL Server
      và tránh xóa dây chuyền làm mất dữ liệu lịch sử đơn hàng.
   5. Không đặt tên bảng/cột trùng từ khóa hệ thống (User, Order, Status, Description...).
   6. Cột tổng tiền / thành tiền là computed column PERSISTED — không lưu trùng dữ liệu.
   7. Mỗi khóa ngoại đều có index riêng để tránh table scan khi JOIN.
   8. Ràng buộc nghiệp vụ đặt bằng CHECK constraint và UNIQUE/index phù hợp.
   9. Script chạy lại được: tự tạo database nếu chưa có và xóa bảng cũ theo đúng thứ tự phụ thuộc.
   ===================================================================================== */

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;   -- bắt buộc cho filtered index + computed column
GO

IF DB_ID(N'WebBanTruyenNhom5') IS NULL
BEGIN
    CREATE DATABASE WebBanTruyenNhom5;
END
GO

USE WebBanTruyenNhom5;
GO

/* ---------- Xóa bảng cũ theo thứ tự con -> cha (chạy lại nhiều lần vẫn đúng) ---------- */
DROP TABLE IF EXISTS dbo.DanhGia;
DROP TABLE IF EXISTS dbo.LichSuDungMaGiamGia;
DROP TABLE IF EXISTS dbo.MaGiamGIa;
DROP TABLE IF EXISTS dbo.ThanhToan;
DROP TABLE IF EXISTS dbo.LichSuTrangThaiDonHang;
DROP TABLE IF EXISTS dbo.ChiTietDonHang;
DROP TABLE IF EXISTS dbo.DonHang;
DROP TABLE IF EXISTS dbo.GioHang;
DROP TABLE IF EXISTS dbo.DatLaiMatKhau;
DROP TABLE IF EXISTS dbo.DiaChiNhanHang;
DROP TABLE IF EXISTS dbo.TapTruyen;
DROP TABLE IF EXISTS dbo.TruyenTacGia;
DROP TABLE IF EXISTS dbo.Truyen;
DROP TABLE IF EXISTS dbo.TacGia;
DROP TABLE IF EXISTS dbo.DanhMuc;
DROP TABLE IF EXISTS dbo.TaiKhoan;
GO

/* =====================================================================================
   1. NHÓM TÀI KHOẢN & BẢO MẬT  (RQ01, RQ21)
   ===================================================================================== */

CREATE TABLE dbo.TaiKhoan
(
    MaTaiKhoan       BIGINT IDENTITY(1,1) NOT NULL,
    Email            NVARCHAR(150)        NOT NULL,
    MatKhau          VARCHAR(255)         NOT NULL,   -- chuỗi băm BCrypt/Argon2, không lưu mật khẩu thô
    HoTen            NVARCHAR(100)        NOT NULL,
    SoDienThoai      VARCHAR(15)          NULL,
    NgaySinh         DATE                 NULL,
    VaiTro           NVARCHAR(20)         NOT NULL CONSTRAINT DF_TaiKhoan_VaiTro   DEFAULT (N'User'),
    TrangThai        NVARCHAR(20)         NOT NULL CONSTRAINT DF_TaiKhoan_TrangThai DEFAULT (N'Hoạt động'),
    NgayTao          DATETIME2(0)         NOT NULL CONSTRAINT DF_TaiKhoan_NgayTao  DEFAULT (SYSDATETIME()),
    NgayDangNhapCuoi DATETIME2(0)         NULL,
    CONSTRAINT PK_TaiKhoan PRIMARY KEY CLUSTERED (MaTaiKhoan),
    CONSTRAINT UQ_TaiKhoan_Email UNIQUE (Email),
    CONSTRAINT CK_TaiKhoan_VaiTro   CHECK (VaiTro IN (N'User', N'Admin')),
    CONSTRAINT CK_TaiKhoan_TrangThai CHECK (TrangThai IN (N'Hoạt động', N'Bị khóa')),
    CONSTRAINT CK_TaiKhoan_Email   CHECK (Email LIKE N'%_@_%._%')
);
GO

CREATE TABLE dbo.DiaChiNhanHang
(
    MaDiaChi      BIGINT IDENTITY(1,1) NOT NULL,
    MaTaiKhoan    BIGINT                NOT NULL,
    TenNguoiNhan  NVARCHAR(100)         NOT NULL,
    SoDienThoai   VARCHAR(15)           NOT NULL,
    DiaChiChiTiet NVARCHAR(200)         NOT NULL,
    PhuongXa      NVARCHAR(100)         NOT NULL,
    QuanHuyen     NVARCHAR(100)         NOT NULL,
    TinhThanh     NVARCHAR(100)         NOT NULL,
    CONSTRAINT PK_DiaChiNhanHang PRIMARY KEY CLUSTERED (MaDiaChi),
    CONSTRAINT FK_DiaChi_TaiKhoan FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan)
);
GO

-- Theo ERD: DiaChiNhanHang không có cột LaMacDinh
CREATE INDEX IX_DiaChi_TaiKhoan ON dbo.DiaChiNhanHang (MaTaiKhoan);
GO

CREATE TABLE dbo.DatLaiMatKhau
(
    MaDatLai   BIGINT IDENTITY(1,1) NOT NULL,
    MaTaiKhoan BIGINT                NOT NULL,
    MaOTP      VARCHAR(10)           NOT NULL,
    HetHan     DATETIME2(0)          NOT NULL,
    DaSuDung   BIT                   NOT NULL CONSTRAINT DF_DatLai_DaSuDung DEFAULT (0),
    NgayTao    DATETIME2(0)          NOT NULL CONSTRAINT DF_DatLai_NgayTao  DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_DatLaiMatKhau PRIMARY KEY CLUSTERED (MaDatLai),
    CONSTRAINT FK_DatLai_TaiKhoan FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan),
    CONSTRAINT CK_DatLai_HetHan CHECK (HetHan > NgayTao)
);
GO

CREATE INDEX IX_DatLai_TaiKhoan_OTP ON dbo.DatLaiMatKhau (MaTaiKhoan, MaOTP);
GO

/* =====================================================================================
   2. NHÓM DANH MỤC SẢN PHẨM  (RQ02, RQ03, RQ05, RQ10–RQ14)
   ===================================================================================== */

CREATE TABLE dbo.DanhMuc
(
    MaDanhMuc       INT IDENTITY(1,1) NOT NULL,
    TenDanhMuc      NVARCHAR(100)     NOT NULL,
    MoTa            NVARCHAR(500)     NULL,
    TrangThaiHienThi BIT              NOT NULL CONSTRAINT DF_DanhMuc_HienThi DEFAULT (1),
    NgayTao         DATETIME2(0)      NOT NULL CONSTRAINT DF_DanhMuc_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_DanhMuc PRIMARY KEY CLUSTERED (MaDanhMuc),
    CONSTRAINT UQ_DanhMuc_Ten UNIQUE (TenDanhMuc)
);
GO

CREATE TABLE dbo.TacGia
(
    MaTacGia        BIGINT IDENTITY(1,1) NOT NULL,
    TenTacGia       NVARCHAR(150)        NOT NULL,
    TieuSu          NVARCHAR(1000)       NULL,
    QuocGia         NVARCHAR(100)        NULL,
    TrangThaiHienThi BIT                 NOT NULL CONSTRAINT DF_TacGia_HienThi DEFAULT (1),
    CONSTRAINT PK_TacGia PRIMARY KEY CLUSTERED (MaTacGia)
);
GO

CREATE TABLE dbo.Truyen
(
    MaTruyen          BIGINT IDENTITY(1,1) NOT NULL,
    MaDanhMuc         INT                  NOT NULL,
    TenTruyen         NVARCHAR(200)        NOT NULL,
    MoTa              NVARCHAR(MAX)        NULL,
    DuongDanAnhBia    NVARCHAR(500)        NULL,      -- RQ12: ảnh bìa JPG/PNG/WEBP
    TrangThaiPhatHanh NVARCHAR(30)         NOT NULL CONSTRAINT DF_Truyen_PhatHanh DEFAULT (N'Đang phát hành'),
    TrangThaiHienThi  BIT                  NOT NULL CONSTRAINT DF_Truyen_HienThi  DEFAULT (1),
    NgayTao           DATETIME2(0)         NOT NULL CONSTRAINT DF_Truyen_NgayTao  DEFAULT (SYSDATETIME()),
    NgayCapNhat       DATETIME2(0)         NULL,
    CONSTRAINT PK_Truyen PRIMARY KEY CLUSTERED (MaTruyen),
    CONSTRAINT FK_Truyen_DanhMuc FOREIGN KEY (MaDanhMuc) REFERENCES dbo.DanhMuc (MaDanhMuc),
    CONSTRAINT CK_Truyen_PhatHanh CHECK (TrangThaiPhatHanh IN (N'Đang phát hành', N'Trọn bộ')),
    CONSTRAINT CK_Truyen_AnhBia   CHECK (DuongDanAnhBia IS NULL OR DuongDanAnhBia LIKE N'%.jpg'
                                      OR DuongDanAnhBia LIKE N'%.jpeg' OR DuongDanAnhBia LIKE N'%.png'
                                      OR DuongDanAnhBia LIKE N'%.webp')
);
GO

CREATE INDEX IX_Truyen_DanhMuc ON dbo.Truyen (MaDanhMuc);
GO

-- Theo mũi tên ERD: TacGia (1) – TruyenTacGia (1) nên MaTacGia phải UNIQUE.
CREATE TABLE dbo.TruyenTacGia
(
    MaTruyen     BIGINT       NOT NULL,
    MaTacGia     BIGINT       NOT NULL,
    VaiTroTacGia NVARCHAR(50) NULL,
    CONSTRAINT PK_TruyenTacGia PRIMARY KEY CLUSTERED (MaTruyen, MaTacGia),
    CONSTRAINT FK_TruyenTacGia_Truyen FOREIGN KEY (MaTruyen) REFERENCES dbo.Truyen (MaTruyen),
    CONSTRAINT FK_TruyenTacGia_TacGia FOREIGN KEY (MaTacGia) REFERENCES dbo.TacGia (MaTacGia),
    CONSTRAINT UQ_TruyenTacGia_TacGia UNIQUE (MaTacGia)
);
GO

CREATE INDEX IX_TruyenTacGia_TacGia ON dbo.TruyenTacGia (MaTacGia);
GO

-- Tồn kho quản lý theo TỪNG TẬP (RQ14) nên đặt trên TapTruyen, không tách bảng TonKho riêng.
CREATE TABLE dbo.TapTruyen
(
    MaTap        BIGINT IDENTITY(1,1) NOT NULL,
    MaTruyen     BIGINT                NOT NULL,
    SoTap        INT                   NOT NULL,
    TenTap       NVARCHAR(150)         NULL,
    GiaBan       DECIMAL(18,2)         NOT NULL,
    SoLuongTon   INT                   NOT NULL CONSTRAINT DF_TapTruyen_Ton DEFAULT (0),
    NgayPhatHanh DATE                  NULL,
    CONSTRAINT PK_TapTruyen PRIMARY KEY CLUSTERED (MaTap),
    CONSTRAINT FK_TapTruyen_Truyen FOREIGN KEY (MaTruyen) REFERENCES dbo.Truyen (MaTruyen),
    CONSTRAINT UQ_TapTruyen_SoTap UNIQUE (MaTruyen, SoTap),
    CONSTRAINT CK_TapTruyen_Gia   CHECK (GiaBan >= 0),
    CONSTRAINT CK_TapTruyen_Ton   CHECK (SoLuongTon >= 0),
    CONSTRAINT CK_TapTruyen_SoTap CHECK (SoTap > 0)
);
GO

CREATE INDEX IX_TapTruyen_Truyen ON dbo.TapTruyen (MaTruyen);
GO

/* =====================================================================================
   3. NHÓM GIỎ HÀNG  (RQ06)
   Theo mũi tên ERD: TaiKhoan (1) – GioHang (0..1) nên MaTaiKhoan phải UNIQUE.
   Không lưu DonGia trong giỏ: giá luôn đọc từ TapTruyen để tránh dữ liệu lệch.
   ===================================================================================== */

CREATE TABLE dbo.GioHang
(
    MaTaiKhoan BIGINT       NOT NULL,
    MaTap      BIGINT       NOT NULL,
    SoLuong    INT          NOT NULL,
    NgayThem   DATETIME2(0) NOT NULL CONSTRAINT DF_GioHang_NgayThem DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_GioHang PRIMARY KEY CLUSTERED (MaTaiKhoan, MaTap),
    CONSTRAINT FK_GioHang_TaiKhoan FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan),
    CONSTRAINT FK_GioHang_TapTruyen FOREIGN KEY (MaTap) REFERENCES dbo.TapTruyen (MaTap),
    CONSTRAINT UQ_GioHang_TaiKhoan UNIQUE (MaTaiKhoan),
    CONSTRAINT CK_GioHang_SoLuong CHECK (SoLuong > 0)
);
GO

CREATE INDEX IX_GioHang_Tap ON dbo.GioHang (MaTap);
GO

/* =====================================================================================
   4. NHÓM ĐƠN HÀNG & THANH TOÁN  (RQ07, RQ08, RQ15–RQ17, RQ22)
   Đơn hàng lưu BẢN CHỤP người nhận/địa chỉ: khách sửa sổ địa chỉ sau này
   không được làm thay đổi địa chỉ của đơn cũ.
   ===================================================================================== */

CREATE TABLE dbo.DonHang
(
    MaDonHang      BIGINT IDENTITY(1,1) NOT NULL,
    MaTaiKhoan     BIGINT               NOT NULL,
    TrangThai      NVARCHAR(30)         NOT NULL CONSTRAINT DF_DonHang_TrangThai DEFAULT (N'Chờ xử lý'),
    TenNguoiNhan   NVARCHAR(100)        NOT NULL,
    SoDienThoaiNhan VARCHAR(15)         NOT NULL,
    DiaChiGiao     NVARCHAR(255)        NOT NULL,
    TongTienHang   DECIMAL(18,2)        NOT NULL,
    TienGiam       DECIMAL(18,2)        NOT NULL CONSTRAINT DF_DonHang_TienGiam DEFAULT (0),
    PhiVanChuyen   DECIMAL(18,2)        NOT NULL CONSTRAINT DF_DonHang_PhiShip  DEFAULT (0),
    TongThanhToan  AS (TongTienHang - TienGiam + PhiVanChuyen) PERSISTED,
    NgayDat        DATETIME2(0)         NOT NULL CONSTRAINT DF_DonHang_NgayDat DEFAULT (SYSDATETIME()),
    LyDoHuy        NVARCHAR(500)        NULL,
    NgayHuy        DATETIME2(0)         NULL,
    CONSTRAINT PK_DonHang PRIMARY KEY CLUSTERED (MaDonHang),
    CONSTRAINT FK_DonHang_TaiKhoan FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan),
    CONSTRAINT CK_DonHang_TrangThai CHECK (TrangThai IN
        (N'Chờ xử lý', N'Đang đóng gói', N'Đang giao', N'Đã giao', N'Giao thất bại', N'Đã hủy')),
    CONSTRAINT CK_DonHang_Tien CHECK (TongTienHang >= 0 AND TienGiam >= 0 AND PhiVanChuyen >= 0
                                      AND TienGiam <= TongTienHang),
    CONSTRAINT CK_DonHang_Huy CHECK ((TrangThai = N'Đã hủy' AND LyDoHuy IS NOT NULL AND NgayHuy IS NOT NULL)
                                     OR (TrangThai <> N'Đã hủy'))
);
GO

CREATE INDEX IX_DonHang_TaiKhoan ON dbo.DonHang (MaTaiKhoan, NgayDat DESC);
CREATE INDEX IX_DonHang_TrangThai ON dbo.DonHang (TrangThai, NgayDat DESC);
GO

CREATE TABLE dbo.ChiTietDonHang
(
    MaChiTietDonHang BIGINT IDENTITY(1,1) NOT NULL,
    MaDonHang        BIGINT               NOT NULL,
    MaTap            BIGINT               NOT NULL,
    SoLuong          INT                  NOT NULL,
    DonGia           DECIMAL(18,2)        NOT NULL,   -- bản chụp giá tại thời điểm mua
    ThanhTien        AS (CAST(SoLuong * DonGia AS DECIMAL(18,2))) PERSISTED,
    CONSTRAINT PK_ChiTietDonHang PRIMARY KEY CLUSTERED (MaChiTietDonHang),
    CONSTRAINT FK_CTDonHang_DonHang FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang),
    CONSTRAINT FK_CTDonHang_TapTruyen FOREIGN KEY (MaTap) REFERENCES dbo.TapTruyen (MaTap),
    CONSTRAINT CK_CTDonHang_SoLuong CHECK (SoLuong > 0),
    CONSTRAINT CK_CTDonHang_DonGia CHECK (DonGia >= 0)
);
GO

CREATE INDEX IX_CTDonHang_DonHang ON dbo.ChiTietDonHang (MaDonHang);
CREATE INDEX IX_CTDonHang_Tap ON dbo.ChiTietDonHang (MaTap);
GO

CREATE TABLE dbo.LichSuTrangThaiDonHang
(
    MaLichSu    BIGINT IDENTITY(1,1) NOT NULL,
    MaDonHang   BIGINT               NOT NULL,
    TrangThaiCu NVARCHAR(30)         NULL,
    TrangThaiMoi NVARCHAR(30)        NOT NULL,
    ThoiGian    DATETIME2(0)         NOT NULL CONSTRAINT DF_LichSu_ThoiGian DEFAULT (SYSDATETIME()),
    GhiChu      NVARCHAR(500)        NULL,
    CONSTRAINT PK_LichSuTrangThaiDonHang PRIMARY KEY CLUSTERED (MaLichSu),
    CONSTRAINT FK_LichSu_DonHang FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang),
    -- Theo mũi tên ERD: DonHang (1) – LichSuTrangThaiDonHang (1)
    CONSTRAINT UQ_LichSu_DonHang UNIQUE (MaDonHang),
    CONSTRAINT CK_LichSu_TrangThai CHECK (TrangThaiMoi IN
        (N'Chờ xử lý', N'Đang đóng gói', N'Đang giao', N'Đã giao', N'Giao thất bại', N'Đã hủy'))
);
GO

CREATE INDEX IX_LichSu_DonHang ON dbo.LichSuTrangThaiDonHang (MaDonHang, ThoiGian);
GO

CREATE TABLE dbo.ThanhToan
(
    MaThanhToan BIGINT IDENTITY(1,1) NOT NULL,
    MaDonHang   BIGINT               NOT NULL,
    PhuongThuc  NVARCHAR(30)         NOT NULL,
    SoTien      DECIMAL(18,2)        NOT NULL,
    TrangThai   NVARCHAR(30)         NOT NULL CONSTRAINT DF_ThanhToan_TrangThai DEFAULT (N'Chờ thanh toán'),
    MaGiaoDich  VARCHAR(100)         NULL,      -- mã giao dịch do VNPAY/ví điện tử trả về
    ThoiGian    DATETIME2(0)         NOT NULL CONSTRAINT DF_ThanhToan_ThoiGian DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_ThanhToan PRIMARY KEY CLUSTERED (MaThanhToan),
    CONSTRAINT FK_ThanhToan_DonHang FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang),
    CONSTRAINT UQ_ThanhToan_DonHang UNIQUE (MaDonHang),   -- quan hệ 1–1 với đơn hàng
    CONSTRAINT CK_ThanhToan_PhuongThuc CHECK (PhuongThuc IN
        (N'COD', N'Chuyển khoản', N'VNPAY', N'Ví điện tử')),
    CONSTRAINT CK_ThanhToan_TrangThai CHECK (TrangThai IN
        (N'Chờ thanh toán', N'Đã thanh toán', N'Thất bại', N'Đã hoàn tiền')),
    CONSTRAINT CK_ThanhToan_SoTien CHECK (SoTien >= 0)
);
GO

CREATE INDEX IX_ThanhToan_MaGiaoDich ON dbo.ThanhToan (MaGiaoDich);
GO

/* =====================================================================================
   5. NHÓM KHUYẾN MÃI  (RQ20)
   Không lưu MaGiamGIa trên DonHang và không lưu cột đếm SoLuotDaDung
   -> một nguồn sự thật duy nhất là LichSuDungMaGiamGia.
   ===================================================================================== */

CREATE TABLE dbo.MaGiamGIa
(
    MaGiamGIa        INT IDENTITY(1,1) NOT NULL,
    MaCode           VARCHAR(50)       NOT NULL,
    TenChuongTrinh   NVARCHAR(150)     NOT NULL,
    LoaiGiam         NVARCHAR(20)      NOT NULL,
    GiaTriGiam        DECIMAL(18,2)    NOT NULL,
    GiaTriDonToiThieu DECIMAL(18,2)    NOT NULL CONSTRAINT DF_MaGiamGIa_DonToiThieu DEFAULT (0),
    GiamToiDa        DECIMAL(18,2)     NULL,       -- chỉ dùng khi LoaiGiam = 'Phần trăm'
    NgayBatDau       DATETIME2(0)      NOT NULL,
    NgayKetThuc      DATETIME2(0)      NOT NULL,
    SoLuotToiDa      INT               NULL,       -- NULL = không giới hạn
    TrangThai        BIT               NOT NULL CONSTRAINT DF_MaGiamGIa_TrangThai DEFAULT (1),
    CONSTRAINT PK_MaGiamGIa PRIMARY KEY CLUSTERED (MaGiamGIa),
    CONSTRAINT UQ_MaGiamGIa_MaCode UNIQUE (MaCode),
    CONSTRAINT CK_MaGiamGIa_Loai CHECK (LoaiGiam IN (N'Phần trăm', N'Số tiền')),
    CONSTRAINT CK_MaGiamGIa_GiaTri CHECK (GiaTriGiam > 0
        AND (LoaiGiam <> N'Phần trăm' OR GiaTriGiam <= 100)),
    CONSTRAINT CK_MaGiamGIa_ThoiHan CHECK (NgayKetThuc > NgayBatDau),
    CONSTRAINT CK_MaGiamGIa_SoLuot CHECK (SoLuotToiDa IS NULL OR SoLuotToiDa > 0)
);
GO

CREATE TABLE dbo.LichSuDungMaGiamGia
(
    MaLichSuDung BIGINT IDENTITY(1,1) NOT NULL,
    MaGiamGIa    INT                  NOT NULL,
    MaDonHang    BIGINT               NOT NULL,
    SoTienGiam   DECIMAL(18,2)        NOT NULL,
    NgayDung     DATETIME2(0)         NOT NULL CONSTRAINT DF_LSDung_NgayDung DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_LichSuDungMaGiamGia PRIMARY KEY CLUSTERED (MaLichSuDung),
    CONSTRAINT FK_LSDung_MaGiamGIa FOREIGN KEY (MaGiamGIa) REFERENCES dbo.MaGiamGIa (MaGiamGIa),
    CONSTRAINT FK_LSDung_DonHang FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang),
    -- Theo mũi tên ERD: DonHang (1) – LichSuDungMaGiamGia (0..N) => không UNIQUE MaDonHang
    CONSTRAINT CK_LSDung_SoTien CHECK (SoTienGiam >= 0)
);
GO

-- Người dùng của lượt dùng mã suy ra từ DonHang.MaTaiKhoan (không lưu trùng).
CREATE INDEX IX_LSDung_MaGiamGIa ON dbo.LichSuDungMaGiamGia (MaGiamGIa);
CREATE INDEX IX_LSDung_DonHang   ON dbo.LichSuDungMaGiamGia (MaDonHang);
GO

/* =====================================================================================
   6. NHÓM ĐÁNH GIÁ  (RQ09)
   Ràng buộc "chỉ được đánh giá khi đã mua" là quy tắc liên bảng
   -> kiểm tra ở tầng ứng dụng/stored procedure (không dùng CHECK được).
   ===================================================================================== */

CREATE TABLE dbo.DanhGia
(
    MaDanhGia          BIGINT IDENTITY(1,1) NOT NULL,
    MaTaiKhoan         BIGINT               NOT NULL,
    MaTruyen           BIGINT               NOT NULL,
    MaDonHang          BIGINT               NOT NULL,
    SoSao              TINYINT              NOT NULL,
    NoiDung            NVARCHAR(1000)       NULL,
    TrangThaiKiemDuyet NVARCHAR(20)         NOT NULL CONSTRAINT DF_DanhGia_KiemDuyet DEFAULT (N'Chờ duyệt'),
    NgayTao            DATETIME2(0)         NOT NULL CONSTRAINT DF_DanhGia_NgayTao DEFAULT (SYSDATETIME()),
    CONSTRAINT PK_DanhGia PRIMARY KEY CLUSTERED (MaDanhGia),
    CONSTRAINT FK_DanhGia_TaiKhoan FOREIGN KEY (MaTaiKhoan) REFERENCES dbo.TaiKhoan (MaTaiKhoan),
    CONSTRAINT FK_DanhGia_Truyen FOREIGN KEY (MaTruyen) REFERENCES dbo.Truyen (MaTruyen),
    CONSTRAINT FK_DanhGia_DonHang FOREIGN KEY (MaDonHang) REFERENCES dbo.DonHang (MaDonHang),
    CONSTRAINT UQ_DanhGia_MoiDon UNIQUE (MaTaiKhoan, MaTruyen),   -- 1 người dùng đánh giá 1 truyện 1 lần
    CONSTRAINT CK_DanhGia_SoSao CHECK (SoSao BETWEEN 1 AND 5),
    CONSTRAINT CK_DanhGia_KiemDuyet CHECK (TrangThaiKiemDuyet IN (N'Chờ duyệt', N'Đã duyệt', N'Từ chối'))
);
GO

CREATE INDEX IX_DanhGia_Truyen ON dbo.DanhGia (MaTruyen, NgayTao DESC);
CREATE INDEX IX_DanhGia_TaiKhoan ON dbo.DanhGia (MaTaiKhoan);
CREATE INDEX IX_DanhGia_DonHang ON dbo.DanhGia (MaDonHang);
GO

/* =====================================================================================
   7. VIEW PHỤC VỤ BÁO CÁO  (RQ18, RQ19)
   ===================================================================================== */

CREATE OR ALTER VIEW dbo.vw_DoanhThuTheoNgay
AS
SELECT CAST(dh.NgayDat AS DATE)              AS Ngay,
       COUNT(DISTINCT dh.MaDonHang)          AS SoDonHang,
       SUM(dh.TongThanhToan)                 AS TongDoanhThu
FROM dbo.DonHang AS dh
WHERE dh.TrangThai = N'Đã giao'
GROUP BY CAST(dh.NgayDat AS DATE);
GO

CREATE OR ALTER VIEW dbo.vw_TopTruyenBanChay
AS
SELECT t.MaTruyen,
       t.TenTruyen,
       SUM(ct.SoLuong)                       AS SoLuongDaBan,
       SUM(ct.ThanhTien)                     AS DoanhThu
FROM dbo.ChiTietDonHang AS ct
JOIN dbo.DonHang   AS dh ON dh.MaDonHang = ct.MaDonHang
JOIN dbo.TapTruyen AS tt ON tt.MaTap     = ct.MaTap
JOIN dbo.Truyen    AS t  ON t.MaTruyen   = tt.MaTruyen
WHERE dh.TrangThai = N'Đã giao'
GROUP BY t.MaTruyen, t.TenTruyen;
GO

/* =====================================================================================
   8. DỮ LIỆU MẪU TỐI THIỂU
   (Không seed tài khoản vì mật khẩu phải được băm bởi ứng dụng.)
   ===================================================================================== */

IF NOT EXISTS (SELECT 1 FROM dbo.DanhMuc)
BEGIN
    INSERT INTO dbo.DanhMuc (TenDanhMuc, MoTa) VALUES
        (N'Manga',                    N'Truyện tranh Nhật Bản'),
        (N'Light Novel',              N'Tiểu thuyết nhẹ kèm minh họa'),
        (N'Truyện tranh thiếu nhi',   N'Truyện tranh dành cho lứa tuổi nhỏ'),
        (N'Sách kỹ năng',             N'Sách phát triển bản thân và kỹ năng sống');
END
GO

IF NOT EXISTS (SELECT 1 FROM dbo.MaGiamGIa)
BEGIN
    INSERT INTO dbo.MaGiamGIa (MaCode, TenChuongTrinh, LoaiGiam, GiaTriGiam,
                               GiaTriDonToiThieu, GiamToiDa, NgayBatDau, NgayKetThuc, SoLuotToiDa)
    VALUES ('WELCOME10', N'Ưu đãi độc giả mới', N'Phần trăm', 10,
            100000, 50000, SYSDATETIME(), DATEADD(DAY, 30, SYSDATETIME()), 100);
END
GO

PRINT N'=== TẠO CSDL WebBanTruyenNhom5 THÀNH CÔNG ===';
GO
