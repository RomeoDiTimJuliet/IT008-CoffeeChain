IF DB_ID(N'CoffeeChainDb') IS NULL
BEGIN
    CREATE DATABASE CoffeeChainDb;
END
GO

USE CoffeeChainDb;
GO

CREATE TABLE dbo.Branches
(
    Id INT IDENTITY(1,1) NOT NULL
        CONSTRAINT PK_Branches PRIMARY KEY,
    Name NVARCHAR(120) NOT NULL,
    Address NVARCHAR(255) NOT NULL
);
GO

-- Admin accounts only.
CREATE TABLE dbo.Users
(
    Id INT IDENTITY(1,1) NOT NULL
        CONSTRAINT PK_Users PRIMARY KEY,
    Username NVARCHAR(50) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL
);
GO

CREATE TABLE dbo.Products
(
    Id INT IDENTITY(1,1) NOT NULL
        CONSTRAINT PK_Products PRIMARY KEY,

    Name NVARCHAR(120) NOT NULL,

    CurrentPrice DECIMAL(18,2) NOT NULL,

    IsActivate BIT NOT NULL CONSTRAINT DF_Products_IsActivate DEFAULT (1),

    CONSTRAINT CK_Products_CurrentPrice
        CHECK (CurrentPrice >= 0)
);
GO

-- Fixed sales history: only completed, paid orders.
CREATE TABLE dbo.Orders
(
    Id INT IDENTITY(1,1) NOT NULL
        CONSTRAINT PK_Orders PRIMARY KEY,
    BranchId INT NOT NULL,
    TotalAmount DECIMAL(18,2) NOT NULL
        CONSTRAINT DF_Orders_TotalAmount DEFAULT (0),
    PaidAt DATETIME2(0) NOT NULL,

    CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount >= 0),
    CONSTRAINT FK_Orders_Branches
        FOREIGN KEY (BranchId) REFERENCES dbo.Branches(Id)
);
GO

CREATE INDEX IX_Orders_Branch_PaidAt
    ON dbo.Orders(BranchId, PaidAt);
GO

CREATE TABLE dbo.OrderItems
(
    Id INT IDENTITY(1,1) NOT NULL
        CONSTRAINT PK_OrderItems PRIMARY KEY,
    OrderId INT NOT NULL,
    ProductId INT NOT NULL,
    Quantity INT NOT NULL,
    UnitPrice DECIMAL(18,2) NOT NULL,

    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice >= 0),
    CONSTRAINT FK_OrderItems_Orders
        FOREIGN KEY (OrderId) REFERENCES dbo.Orders(Id),
    CONSTRAINT FK_OrderItems_Products
        FOREIGN KEY (ProductId) REFERENCES dbo.Products(Id)
);
GO

CREATE INDEX IX_OrderItems_OrderId ON dbo.OrderItems(OrderId);
GO
CREATE INDEX IX_OrderItems_ProductId ON dbo.OrderItems(ProductId);
GO

CREATE TABLE dbo.Expenses
(
    Id INT IDENTITY(1,1) NOT NULL
        CONSTRAINT PK_Expenses PRIMARY KEY,
    BranchId INT NOT NULL,
    Category VARCHAR(20) NOT NULL,
    Amount DECIMAL(18,2) NOT NULL,
    ExpenseDate DATE NOT NULL,
    Note NVARCHAR(255) NULL,
    UpdatedAt DATETIME2(0) NULL,

    CONSTRAINT CK_Expenses_Category
        CHECK (Category IN ('ELECTRICITY', 'WATER', 'RENT', 'STAFF')),
    CONSTRAINT CK_Expenses_Amount CHECK (Amount > 0),
    CONSTRAINT FK_Expenses_Branches
        FOREIGN KEY (BranchId) REFERENCES dbo.Branches(Id)
);
GO

CREATE INDEX IX_Expenses_Branch_ExpenseDate
    ON dbo.Expenses(BranchId, ExpenseDate);
GO


