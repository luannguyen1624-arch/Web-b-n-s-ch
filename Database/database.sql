-- SOF3062 Assignment - SQL Server database script
-- Chay lai duoc nhieu lan; se tao (hoac reset) CSDL SOF3062_Assignment.

IF DB_ID(N'SOF3062_Assignment') IS NULL
BEGIN
    CREATE DATABASE [SOF3062_Assignment];
END
GO

USE [SOF3062_Assignment];
GO

IF OBJECT_ID(N'dbo.OrderDetails', N'U') IS NOT NULL DROP TABLE dbo.OrderDetails;
IF OBJECT_ID(N'dbo.Orders', N'U') IS NOT NULL DROP TABLE dbo.Orders;
IF OBJECT_ID(N'dbo.Products', N'U') IS NOT NULL DROP TABLE dbo.Products;
IF OBJECT_ID(N'dbo.Authorities', N'U') IS NOT NULL DROP TABLE dbo.Authorities;
IF OBJECT_ID(N'dbo.Accounts', N'U') IS NOT NULL DROP TABLE dbo.Accounts;
IF OBJECT_ID(N'dbo.Categories', N'U') IS NOT NULL DROP TABLE dbo.Categories;
IF OBJECT_ID(N'dbo.Roles', N'U') IS NOT NULL DROP TABLE dbo.Roles;
GO

CREATE TABLE dbo.Roles (
    Id NVARCHAR(20) NOT NULL PRIMARY KEY,
    Name NVARCHAR(50) NOT NULL
);
GO

CREATE TABLE dbo.Accounts (
    Username NVARCHAR(50) NOT NULL PRIMARY KEY,
    Password NVARCHAR(255) NOT NULL,
    Fullname NVARCHAR(100) NOT NULL,
    Email NVARCHAR(100) NOT NULL,
    Photo NVARCHAR(255) NULL,
    Activated BIT NOT NULL DEFAULT 1,
    Admin BIT NOT NULL DEFAULT 0
);
GO

CREATE TABLE dbo.Authorities (
    Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL,
    RoleId NVARCHAR(20) NOT NULL,
    CONSTRAINT FK_Auth_Account FOREIGN KEY (Username) REFERENCES dbo.Accounts(Username),
    CONSTRAINT FK_Auth_Role FOREIGN KEY (RoleId) REFERENCES dbo.Roles(Id),
    CONSTRAINT UQ_Auth UNIQUE (Username, RoleId)
);
GO

CREATE TABLE dbo.Categories (
    Id CHAR(4) NOT NULL PRIMARY KEY,
    Name NVARCHAR(100) NOT NULL
);
GO

CREATE TABLE dbo.Products (
    Id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Name NVARCHAR(255) NOT NULL,
    Image NVARCHAR(255) NULL,
    Price FLOAT NOT NULL,
    CreateDate DATE NOT NULL DEFAULT GETDATE(),
    Available BIT NOT NULL DEFAULT 1,
    Description NVARCHAR(MAX) NULL,
    CategoryId CHAR(4) NOT NULL,
    CONSTRAINT FK_Product_Category FOREIGN KEY (CategoryId) REFERENCES dbo.Categories(Id)
);
GO

CREATE TABLE dbo.Orders (
    Id BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL,
    CreateDate DATETIME NOT NULL DEFAULT GETDATE(),
    Address NVARCHAR(255) NOT NULL,
    Status NVARCHAR(30) NOT NULL DEFAULT N'CHO_XAC_NHAN',
    CONSTRAINT FK_Order_Account FOREIGN KEY (Username) REFERENCES dbo.Accounts(Username)
);
GO

CREATE TABLE dbo.OrderDetails (
    Id BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    OrderId BIGINT NOT NULL,
    ProductId INT NOT NULL,
    Price FLOAT NOT NULL,
    Quantity INT NOT NULL,
    CONSTRAINT FK_OD_Order FOREIGN KEY (OrderId) REFERENCES dbo.Orders(Id),
    CONSTRAINT FK_OD_Product FOREIGN KEY (ProductId) REFERENCES dbo.Products(Id)
);
GO

INSERT INTO dbo.Roles (Id, Name) VALUES
(N'USER', N'Người dùng'),
(N'ADMIN', N'Quản trị');
GO

-- BCrypt hash cua mat khau "123" (dung voi BCryptPasswordEncoder trong app).
INSERT INTO dbo.Accounts (Username, Password, Fullname, Email, Photo, Activated, Admin) VALUES
(N'user@gmail.com',  N'$2b$10$EJt4KUlyB/0G62e8JlzScOc8ZuH4xqX8RlM5i5beyUXMpxg2pXKAy', N'Nguyen Van User',  N'user@gmail.com',  NULL, 1, 0),
(N'admin@gmail.com', N'$2b$10$EJt4KUlyB/0G62e8JlzScOc8ZuH4xqX8RlM5i5beyUXMpxg2pXKAy', N'Tran Thi Admin',  N'admin@gmail.com', NULL, 1, 1),
(N'both@gmail.com',  N'$2b$10$EJt4KUlyB/0G62e8JlzScOc8ZuH4xqX8RlM5i5beyUXMpxg2pXKAy', N'Le Van Both',     N'both@gmail.com',  NULL, 1, 1);
GO

INSERT INTO dbo.Authorities (Username, RoleId) VALUES
(N'user@gmail.com',  N'USER'),
(N'admin@gmail.com', N'ADMIN'),
(N'both@gmail.com',  N'USER'),
(N'both@gmail.com',  N'ADMIN');
GO

INSERT INTO dbo.Categories (Id, Name) VALUES
(N'LAP', N'Laptop'),
(N'PHO', N'Điện thoại'),
(N'ACC', N'Phụ kiện');
GO

INSERT INTO dbo.Products (Name, Image, Price, CreateDate, Available, Description, CategoryId) VALUES
(N'MacBook Air 13',       N'https://images.unsplash.com/photo-1517336714731-489689fd1ca8?auto=format&fit=crop&w=600&q=80', 25990000, GETDATE(), 1, N'Mỏng nhẹ, pin lâu',        N'LAP'),
(N'Dell Inspiron 15',     N'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?auto=format&fit=crop&w=600&q=80', 18990000, GETDATE(), 1, N'Làm việc ổn định',         N'LAP'),
(N'iPhone 15',            N'https://images.unsplash.com/photo-1592750475338-74b7b21085ab?auto=format&fit=crop&w=600&q=80', 21990000, GETDATE(), 1, N'Camera tốt, hiệu năng cao', N'PHO'),
(N'Samsung Galaxy S24',   N'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?auto=format&fit=crop&w=600&q=80', 19990000, GETDATE(), 1, N'Màn hình đẹp',             N'PHO'),
(N'Tai nghe Bluetooth',   N'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?auto=format&fit=crop&w=600&q=80',   990000, GETDATE(), 1, N'Pin 20 giờ',               N'ACC'),
(N'Chuột không dây',      N'https://images.unsplash.com/photo-1527864550417-7fd91fc51a46?auto=format&fit=crop&w=600&q=80',   490000, GETDATE(), 1, N'Êm, gọn',                  N'ACC');
GO

SELECT
    (SELECT COUNT(*) FROM dbo.Accounts)  AS Accounts,
    (SELECT COUNT(*) FROM dbo.Products)  AS Products,
    (SELECT COUNT(*) FROM dbo.Categories) AS Categories;
GO
