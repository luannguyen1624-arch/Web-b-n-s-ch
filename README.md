# SOF3062 - Assignment Lập trình Java 6

Website bán hàng dùng Spring Boot MVC + RESTful API, Thymeleaf, Spring Security, SQL Server và VueJS/Axios.

## 1. Cấu trúc thư mục

```text
Assignment/
├── Source/                     # Mã nguồn Spring Boot (Maven)
│   ├── pom.xml
│   ├── src/main/java/fpoly/assignment/
│   │   ├── config/             # Security, DataInitializer
│   │   ├── controller/api/     # REST API (khách + admin)
│   │   ├── controller/mvc/     # Trang Thymeleaf (SEO)
│   │   ├── entity/             # JPA entity
│   │   ├── repository/         # Spring Data JPA
│   │   └── security/           # UserDetailsService
│   └── src/main/resources/
│       ├── templates/          # Thymeleaf + Vue pages
│       └── static/             # CSS, JS giỏ hàng
├── Database/database.sql       # Script tạo/reset CSDL SQL Server
└── BaoCao/BaoCao.doc           # Báo cáo
```

## 2. Yêu cầu môi trường

- JDK 17+ (máy này đang dùng Temurin 25)
- Maven 3.9+
- SQL Server 2008+ (máy này: localhost:1433, `sa/solo`)
- Trình duyệt có Internet để tải Vue/Axios từ CDN và ảnh sản phẩm từ Unsplash (có ảnh fallback nội bộ nếu mất mạng)

## 3. Tạo cơ sở dữ liệu

Chạy script (có thể chạy lại nhiều lần; script sẽ reset các bảng):

```powershell
sqlcmd -S localhost,1433 -U sa -P solo -C -f 65001 `
  -i "D:\FPT POLY\SOF3062\Assignment\Database\database.sql"
```

Script tạo CSDL `SOF3062_Assignment` và các bảng: `Roles`, `Accounts`, `Authorities`, `Categories`, `Products`, `Orders`, `OrderDetails`.

Dữ liệu mẫu: 3 tài khoản, 3 danh mục, 6 sản phẩm. Mật khẩu đã được hash BCrypt cho chuỗi `123`.

## 4. Chạy ứng dụng

```powershell
cd "D:\FPT POLY\SOF3062\Assignment\Source"
& "C:\Users\ACER\tools\apache-maven-3.9.11\bin\mvn.cmd" spring-boot:run
```

Mở: http://localhost:8080

Build jar:

```powershell
& "C:\Users\ACER\tools\apache-maven-3.9.11\bin\mvn.cmd" clean package
java -jar target/assignment-1.0.0.jar
```

## 5. Tài khoản thử

| Username | Password | Vai trò |
|---|---|---|
| `user@gmail.com` | `123` | USER |
| `admin@gmail.com` | `123` | ADMIN |
| `both@gmail.com` | `123` | USER + ADMIN |

## 6. Chức năng đã triển khai

### Khách mua hàng (1.1)
- `/` – liệt kê sản phẩm, lọc danh mục, tìm kiếm (Thymeleaf/SEO)
- `/product/{id}` – chi tiết sản phẩm (Thymeleaf/SEO)
- `/cart` – giỏ hàng dùng localStorage + Vue
- `/order/checkout` – đặt hàng qua `POST /api/orders`
- `/order/my` – xem đơn hàng cá nhân qua `GET /api/orders/my`
- `/account/profile` – cập nhật họ tên, email, ảnh, đổi mật khẩu

### Quản trị (1.2)
- `/admin/products` – CRUD sản phẩm qua `/api/admin/products`
- `/admin/users` – thêm/sửa/xóa người dùng, gán vai trò USER/ADMIN, khóa tài khoản
- `/admin/orders` – xem đơn, cập nhật trạng thái `CHO_XAC_NHAN / DANG_GIAO / DA_GIAO / DA_HUY`

### Bảo mật (1.3)
- Đăng nhập form `/login`, đăng xuất `/logout`
- Mật khẩu BCrypt
- `/order/**`, `/account/**`, `/api/orders/**`, `/api/account/**` yêu cầu đăng nhập
- `/admin/**`, `/api/admin/**` yêu cầu `ROLE_ADMIN`
- Sai quyền trả 403; chưa đăng nhập chuyển về `/login`

### Công nghệ (1.4)
- Spring Boot MVC + Thymeleaf cho liệt kê/chi tiết hàng hóa
- REST API + VueJS/Axios cho giỏ hàng, đặt hàng, tài khoản và quản trị
- SQL Server + Spring Data JPA

## 7. Ghi chú

- Giao diện đã được tinh chỉnh theo quy trình `/unslop`: bỏ Bootstrap, dùng CSS nội bộ với hệ thống spacing/typography/color riêng; trang khách dùng lưới sản phẩm và nhãn mã danh mục, trang quản trị dùng shell sidebar + bảng số liệu/trạng thái.
- Ảnh sản phẩm trong `database.sql` là ảnh cụ thể theo từng mặt hàng; `static/images/fallback.svg` dùng khi ảnh từ xa không tải được.
- Có thể chạy lại `database.sql` để đưa dữ liệu về trạng thái sạch trước khi nộp.
