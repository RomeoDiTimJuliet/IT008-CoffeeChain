# Thiết kế cơ sở dữ liệu CoffeeChain

**IT008 · Lập trình trực quan** · Microsoft SQL Server · `CoffeeChainDb`

## 1. Phạm vi

Ứng dụng WPF dành cho **Admin** dùng dữ liệu bán hàng cố định để hiển thị doanh thu, chi phí, lợi nhuận và sản phẩm bán chạy theo chi nhánh. Menu và giá hiện tại được dùng chung cho toàn chuỗi.

Mỗi đơn hàng trong bộ dữ liệu đại diện cho một giao dịch đã thanh toán. Hệ thống không quản lý tài khoản Staff, tồn kho hằng ngày, đơn chờ hay quy trình thanh toán tại quầy. Script chỉ tạo cấu trúc, chưa có tài khoản hoặc dữ liệu mẫu.

## 2. Sơ đồ quan hệ

![Sơ đồ 6 bảng và 4 khóa ngoại của CoffeeChainDb](./CoffeeChain_ERD.png)

| Bảng cha | Khóa ngoại ở bảng con | Ý nghĩa |
|---|---|---|
| `Branches` | `Orders.BranchId` | Mỗi đơn hàng thuộc một chi nhánh. |
| `Branches` | `Expenses.BranchId` | Mỗi khoản chi thuộc một chi nhánh. |
| `Orders` | `OrderItems.OrderId` | Mỗi dòng chi tiết thuộc một đơn hàng. |
| `Products` | `OrderItems.ProductId` | Mỗi dòng chi tiết ghi nhận một sản phẩm. |

Cả bốn khóa ngoại đều bắt buộc. Một bản ghi cha có thể có từ 0 đến nhiều bản ghi con. `OrderItems` thể hiện quan hệ nhiều–nhiều giữa đơn hàng và sản phẩm. `Users` đứng độc lập vì Admin quản lý toàn chuỗi.

## 3. Từ điển dữ liệu

Mỗi bảng có khóa chính (PK) là `Id` tự tăng từ 1, bước tăng 1. FK là khóa ngoại.

### 3.1. `Branches` — Chi nhánh

| Cột | Kiểu SQL Server | Cho phép NULL | Ý nghĩa và ràng buộc |
|---|---|---|---|
| `Id` | `INT` | Không | PK |
| `Name` | `NVARCHAR(120)` | Không | Tên chi nhánh |
| `Address` | `NVARCHAR(255)` | Không | Địa chỉ |

### 3.2. `Users` — Tài khoản Admin

| Cột | Kiểu SQL Server | Cho phép NULL | Ý nghĩa và ràng buộc |
|---|---|---|---|
| `Id` | `INT` | Không | PK |
| `Username` | `NVARCHAR(50)` | Không | Tên đăng nhập duy nhất |
| `PasswordHash` | `NVARCHAR(255)` | Không | Mật khẩu đã băm |

### 3.3. `Products` — Sản phẩm

| Cột | Kiểu SQL Server | Cho phép NULL | Ý nghĩa và ràng buộc |
|---|---|---|---|
| `Id` | `INT` | Không | PK |
| `Name` | `NVARCHAR(120)` | Không | Tên sản phẩm |
| `CurrentPrice` | `DECIMAL(18,2)` | Không | Giá hiện tại dùng chung cho toàn chuỗi, không âm |
| `IsActivate` | `BIT` | Không | Mặc định `1` (đang bán), `0` (ngừng bán) |

### 3.4. `Orders` — Đơn đã thanh toán

| Cột | Kiểu SQL Server | Cho phép NULL | Ý nghĩa và ràng buộc |
|---|---|---|---|
| `Id` | `INT` | Không | PK |
| `BranchId` | `INT` | Không | FK → `Branches.Id` |
| `TotalAmount` | `DECIMAL(18,2)` | Không | Tổng tiền không âm, mặc định bằng 0 |
| `PaidAt` | `DATETIME2(0)` | Không | Thời điểm thanh toán |

### 3.5. `OrderItems` — Chi tiết đơn hàng

| Cột | Kiểu SQL Server | Cho phép NULL | Ý nghĩa và ràng buộc |
|---|---|---|---|
| `Id` | `INT` | Không | PK |
| `OrderId` | `INT` | Không | FK → `Orders.Id` |
| `ProductId` | `INT` | Không | FK → `Products.Id` |
| `Quantity` | `INT` | Không | Số lượng lớn hơn 0 |
| `UnitPrice` | `DECIMAL(18,2)` | Không | Đơn giá tại thời điểm bán, không âm |

### 3.6. `Expenses` — Chi phí

| Cột | Kiểu SQL Server | Cho phép NULL | Ý nghĩa và ràng buộc |
|---|---|---|---|
| `Id` | `INT` | Không | PK |
| `BranchId` | `INT` | Không | FK → `Branches.Id` |
| `Category` | `VARCHAR(20)` | Không | Loại chi phí theo danh mục bên dưới |
| `Amount` | `DECIMAL(18,2)` | Không | Số tiền lớn hơn 0 |
| `ExpenseDate` | `DATE` | Không | Ngày ghi nhận chi phí |
| `Note` | `NVARCHAR(255)` | Có | Ghi chú |
| `UpdatedAt` | `DATETIME2(0)` | Có | Lần chỉnh sửa gần nhất |

Các giá trị hợp lệ của `Expenses.Category` gồm `ELECTRICITY` (điện), `WATER` (nước), `RENT` (mặt bằng) và `STAFF` (chi phí nhân sự). Khoản chi nhân sự vẫn được tính vào lợi nhuận dù ứng dụng chỉ có tài khoản Admin.

## 4. Cách tính số liệu trên dashboard

Áp dụng cùng bộ lọc chi nhánh và kỳ báo cáo cho doanh thu và chi phí. Khi lọc theo ngày, lấy từ đầu ngày bắt đầu đến trước 0 giờ của ngày liền sau ngày kết thúc để tính đủ các đơn trong ngày cuối.

| Chỉ số | Cách tính |
|---|---|
| Số đơn | Đếm bản ghi trong `Orders` theo `PaidAt`. |
| Doanh thu | Cộng `Orders.TotalAmount` theo `PaidAt`. |
| Chi phí | Cộng `Expenses.Amount` theo `ExpenseDate`. |
| Lợi nhuận ước tính | Doanh thu trừ tổng chi phí đã ghi nhận. |
| Sản phẩm bán chạy | Lọc đơn theo chi nhánh và thời gian, nối với `OrderItems`, cộng `Quantity` theo `ProductId` rồi sắp xếp giảm dần. |

**Tránh cộng trùng.** Một đơn 60.000 đồng có hai dòng chi tiết sẽ xuất hiện hai lần khi nối với `OrderItems`. Nếu cộng `TotalAmount` sau phép nối, kết quả thành 120.000 đồng. Hãy tính doanh thu trực tiếp từ `Orders` và tổng hợp chi phí riêng trước khi ghép kết quả theo chi nhánh.

## 5. Quy tắc chuẩn bị và cập nhật dữ liệu

- **Trạng thái bán.** Chỉ chọn sản phẩm có `IsActivate = 1` khi lập đơn mới. Báo cáo lịch sử tính cả sản phẩm đã ngừng bán.
- **Giá lịch sử.** Khi giá bán hiện tại thay đổi, chỉ cập nhật `Products.CurrentPrice`. Giữ nguyên `OrderItems.UnitPrice` của đơn cũ.
- **Tổng tiền.** Khi tạo dữ liệu mẫu, mỗi đơn cần ít nhất một dòng chi tiết và `TotalAmount` phải bằng tổng `Quantity × UnitPrice` của các dòng đó. Script không tự tính hoặc kiểm tra hai điều kiện này.
- **Chi phí.** Ứng dụng tự gán `UpdatedAt` khi sửa khoản chi nếu cần theo dõi thời điểm chỉnh sửa.
- **Xóa dữ liệu.** Các khóa ngoại không tự động xóa bản ghi con. SQL Server chặn xóa chi nhánh còn đơn hoặc khoản chi, sản phẩm còn trong chi tiết đơn và đơn hàng còn dòng chi tiết. Nên giữ các bản ghi này để bảo toàn lịch sử báo cáo.

## 6. Chỉ mục phục vụ truy vấn

| Chỉ mục | Bảng và thứ tự cột | Mục đích |
|---|---|---|
| `IX_Orders_Branch_PaidAt` | `Orders(BranchId, PaidAt)` | Lọc đơn theo chi nhánh và thời gian thanh toán. |
| `IX_OrderItems_OrderId` | `OrderItems(OrderId)` | Tra cứu các dòng chi tiết của một đơn. |
| `IX_OrderItems_ProductId` | `OrderItems(ProductId)` | Tra cứu các dòng bán hàng của một sản phẩm. |
| `IX_Expenses_Branch_ExpenseDate` | `Expenses(BranchId, ExpenseDate)` | Lọc chi phí theo chi nhánh và ngày. |

## 7. Khởi tạo trên SQL Server

1. Mở SQL Server Management Studio (SSMS) và kết nối với SQL Server.
2. Mở [CoffeeChain_Database.sql](./CoffeeChain_Database.sql) và chọn **Execute** trên môi trường mới.
3. Làm mới mục **CoffeeChainDb → Tables** và kiểm tra đủ 6 bảng trong schema `dbo`.
4. Khi có dữ liệu mẫu, thêm chi nhánh và sản phẩm trước, sau đó thêm đơn hàng, khoản chi và cuối cùng là chi tiết đơn. Có thể thêm tài khoản Admin độc lập.

> **Lưu ý**  
> Script chỉ kiểm tra sự tồn tại của database trước khi tạo. Các lệnh tạo bảng và chỉ mục chạy trực tiếp. Nếu đã có phiên bản 8 bảng, cần chuyển đổi dữ liệu riêng hoặc dùng một môi trường mới. Chạy lại script sẽ không tự nâng cấp cấu trúc cũ.


## 8. Nâng cấp database 6 bảng đã có dữ liệu

Chạy [001_AddProductsIsActivate.sql](./migrations/001_AddProductsIsActivate.sql) trong SSMS. Lần đầu thêm cột, mọi sản phẩm hiện có nhận giá trị `1`. Nếu cột đã tồn tại, script giữ nguyên trạng thái từng sản phẩm.
