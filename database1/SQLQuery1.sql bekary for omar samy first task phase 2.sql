CREATE DATABASE BakeryManagement
ON PRIMARY
(
    NAME = Bakery_primary_data,
    FILENAME = 'C:\SQLData\Bakery_primary_data.mdf',
    SIZE = 10MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 5MB
),
FILEGROUP SecondaryFG
(
    NAME = Bakery_secondary_data,
    FILENAME = 'C:\SQLData\Bakery_secondary_data.ndf',
    SIZE = 10MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 5MB
)
LOG ON
(
    NAME = Bakery_log1,
    FILENAME = 'C:\SQLData\Bakery_log1.ldf',
    SIZE = 5MB,
    MAXSIZE = 50MB,
    FILEGROWTH = 2MB
),
(
    NAME = Bakery_log2,
    FILENAME = 'C:\SQLData\Bakery_log2.ldf',
    SIZE = 5MB,
    MAXSIZE = 50MB,
    FILEGROWTH = 2MB
);
GO

USE BakeryManagement;
GO

CREATE TABLE Suppliers (
    SupplierID    INT IDENTITY(1,1) Not Null,
    SupplierName  NVARCHAR(100) NOT NULL,
    ContactPerson NVARCHAR(100),
    Phone         NVARCHAR(20) NOT NULL,
    Email         NVARCHAR(100),
    Address       NVARCHAR(200),
 CONSTRAINT PK_Suppliers PRIMARY KEY (SupplierID),
CONSTRAINT UQ_Suppliers_Phone UNIQUE (Phone)
);

CREATE TABLE Ingredients (
    IngredientID   INT IDENTITY(1,1) NOT NULL,
    SupplierID     INT NOT NULL,
    IngredientName NVARCHAR(100) NOT NULL,
    Unit           NVARCHAR(20)  NOT NULL,
    UnitPrice      DECIMAL(10,2) NOT NULL,
   StockQuantity  DECIMAL(10,2) NOT NULL CONSTRAINT Defult_Ingredients_StockQuantity DEFAULT 0,
    MinimumStock   DECIMAL(10,2) NOT NULL CONSTRAINT Defult_Ingredients_MinimumStock DEFAULT 0,
    CONSTRAINT PK_Ingredients PRIMARY KEY (IngredientID),
    CONSTRAINT FK_Ingredients_Suppliers FOREIGN KEY (SupplierID) REFERENCES Suppliers(SupplierID),
   CONSTRAINT UQ_Ingredients_IngredientName UNIQUE (IngredientName),
   CONSTRAINT CK_Ingredients_UnitPrice CHECK (UnitPrice > 0),
  CONSTRAINT CK_Ingredients_StockQuantity CHECK (StockQuantity >= 0)
);

CREATE TABLE Products (
    ProductID     INT IDENTITY(1,1) NOT NULL,
    ProductName   NVARCHAR(100) NOT NULL,
    Description   NVARCHAR(300),
    Price         DECIMAL(10,2) NOT NULL,
    StockQuantity INT NOT NULL CONSTRAINT DEFULT_Products_StockQuantity DEFAULT 0,
    Category      NVARCHAR(50),
   
    CONSTRAINT PK_Products PRIMARY KEY (ProductID),
    CONSTRAINT UQ_Products_ProductName UNIQUE (ProductName),
    CONSTRAINT CK_Products_Price CHECK (Price > 0),
    CONSTRAINT CK_Products_StockQuantity CHECK (StockQuantity >= 0)
);

CREATE TABLE Recipes (
    ProductID        INT NOT NULL,
    IngredientID     INT NOT NULL,
    QuantityRequired DECIMAL(10,2) NOT NULL,
    Unit             NVARCHAR(20)  NOT NULL,
    CONSTRAINT PK_Recipes PRIMARY KEY (ProductID, IngredientID),
    CONSTRAINT FK_Recipes_Products
        FOREIGN KEY (ProductID) REFERENCES Products(ProductID),
    CONSTRAINT FK_Recipes_Ingredients
        FOREIGN KEY (IngredientID) REFERENCES Ingredients(IngredientID)
);

CREATE TABLE Employees (
EmployeeID INT IDENTITY(1,1) NOT NULL,
FullName   NVARCHAR(100) NOT NULL,
Position   NVARCHAR(50)  NULL,
Phone      NVARCHAR(20)  NULL,
Email      NVARCHAR(100) NOT NULL,
NationalID VARCHAR(20)   NOT NULL,
Salary     DECIMAL(10,2) NOT NULL,

  CONSTRAINT PK_Employees PRIMARY KEY (EmployeeID),
CONSTRAINT UQ_Employees_Email UNIQUE (Email),
CONSTRAINT UQ_Employees_NationalID UNIQUE (NationalID),
CONSTRAINT CK_Employees_Salary CHECK (Salary > 0)
) ;
CREATE TABLE Orders (
  OrderID      INT IDENTITY(1,1) NOT NULL,
CustomerName NVARCHAR(100) NOT NULL,
OrderDate    DATE NOT NULL CONSTRAINT DF_Orders_OrderDate DEFAULT GETDATE(),
TotalAmount  DECIMAL(10,2) NOT NULL CONSTRAINT DF_Orders_TotalAmount DEFAULT 0,
Status       VARCHAR(50) NOT NULL CONSTRAINT DF_Orders_Status DEFAULT 'Pending',
EmployeeID   INT NOT NULL,

    CONSTRAINT PK_Orders
        PRIMARY KEY (OrderID),
    CONSTRAINT FK_Orders_Employees
        FOREIGN KEY (EmployeeID)
        REFERENCES Employees(EmployeeID),
        CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount >= 0),
CONSTRAINT CK_Orders_Status
    CHECK (Status IN ('Pending','Preparing','Completed','Cancelled'))
) ON SecondaryFG;

CREATE TABLE Order_Details (
    OrderID   INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity  INT NOT NULL  ,
    UnitPrice DECIMAL(10,2) NOT NULL,
    Subtotal  AS (Quantity * UnitPrice) PERSISTED,
    CONSTRAINT PK_Order_Details 
          PRIMARY KEY (OrderID, ProductID),
    CONSTRAINT FK_OD_Orders
         FOREIGN KEY (OrderID)
         REFERENCES Orders(orderID),
    CONSTRAINT FK_OD_Products
        FOREIGN KEY (ProductID)
        REFERENCES Products(ProductID),
        CONSTRAINT CK_OrderDetails_Quantity CHECK (Quantity >= 1),
CONSTRAINT CK_OrderDetails_UnitPrice CHECK (UnitPrice > 0)

) ON SecondaryFG;


SELECT name FROM sys.tables ORDER BY name;

USE BakeryManagement;
GO


INSERT INTO Suppliers (SupplierName, ContactPerson, Phone, Email, Address)
VALUES
    (N'Golden Grain Mills', N'Mahmoud Adel', N'01001234567', N'sales@goldengrain.com', N'15 Industrial Zone, Cairo'),
    (N'Nile Dairy Farms', N'Heba Samir', N'01112345678', N'orders@niledairy.com', N'42 Giza Agricultural Rd, Giza'),
    (N'Sweet Cane Sugar Co.', N'Tarek Nabil', N'01223456789', N'info@sweetcane.com', N'88 Port Said St, Alexandria'),
    (N'Cacao & Spice Traders', N'Salma Fathy', N'01554567890', N'contact@cacaospice.com', N'10 Downtown Market, Cairo'),
    (N'Fresh Harvest Orchards', N'Karim Zaki', N'01095678901', N'supply@freshharvest.com', N'7 Fayoum Oasis Rd, Fayoum');

INSERT INTO Products (ProductName, Description, Price, StockQuantity, Category)
VALUES
    (N'Classic Croissant', N'Flaky French butter croissant baked fresh daily', 35.00, 40, N'Pastries'),
    (N'Sourdough Loaf', N'Artisanal naturally leavened whole wheat bread', 65.00, 20, N'Bread'),
    (N'Chocolate Fudge Cake', N'Rich dark chocolate layer cake with ganache', 320.00, 8, N'Cakes'),
    (N'Cinnamon Roll', N'Soft brioche roll swirled with cinnamon and glaze', 45.00, 30, N'Pastries'),
    (N'Strawberry Tart', N'Crisp shortcrust pastry filled with vanilla cream and berries', 75.00, 15, N'Tarts');


INSERT INTO Employees (FullName, Position, Phone, Email, NationalID, Salary)
VALUES
    (N'Youssef Ibrahim', N'Head Baker', N'01011112222', N'youssef.ibrahim@bakery.com', '29805120101234', 9500.00),
    (N'Mariam Hossam', N'Pastry Chef', N'01122223333', N'mariam.hossam@bakery.com', '29908200105678', 8500.00),
    (N'Ali Mostafa', N'Cashier', N'01233334444', N'ali.mostafa@bakery.com', '30103150109876', 5500.00),
    (N'Nadia Sherif', N'Store Manager', N'01544445555', N'nadia.sherif@bakery.com', '29511040104321', 12000.00),
    (N'Omar Gamal', N'Assistant Baker', N'01066667777', N'omar.gamal@bakery.com', '30207190108765', 6000.00);


INSERT INTO Ingredients (SupplierID, IngredientName, Unit, UnitPrice, StockQuantity, MinimumStock)
VALUES
    (1, N'Bread Flour', N'kg', 22.00, 150.00, 30.00),
    (2, N'Unsalted Butter', N'kg', 180.00, 40.00, 10.00),
    (3, N'Granulated Sugar', N'kg', 32.00, 80.00, 15.00),
    (4, N'Dark Chocolate Couverture', N'kg', 260.00, 25.00, 5.00),
    (5, N'Fresh Strawberries', N'kg', 45.00, 18.00, 5.00),
    (4, N'Ceylon Cinnamon Powder', N'kg', 190.00, 10.00, 2.00);

--Linking Table: Recipes 
INSERT INTO Recipes (ProductID, IngredientID, QuantityRequired, Unit)
VALUES
    (1, 1, 0.15, N'kg'),
    (1, 2, 0.08, N'kg'),
    (2, 1, 0.50, N'kg'),
    (3, 4, 0.40, N'kg'),
    (4, 6, 0.02, N'kg'),
    (5, 5, 0.12, N'kg');

--Child Table: Orders 
INSERT INTO Orders (CustomerName, OrderDate, TotalAmount, Status, EmployeeID)
VALUES
    (N'Khaled Mansour', '2026-12-01', 135.00, 'Completed', 3),
    (N'Dina El-Sayed', '2026-12-02', 320.00, 'Completed', 3),
    (N'Ramy Wahba', '2026-12-05', 150.00, 'Preparing', 4),
    (N'Laila Fouad', '2026-12-08', 90.00, 'Pending', 3),
    (N'Hassan Reda', '2026-12-09', 65.00, 'Cancelled', 4),
    (N'Mona Zaki', '2026-12-10', 110.00, 'Pending', 3);

--Linking Table: Order_Details 
INSERT INTO Order_Details (OrderID, ProductID, Quantity, UnitPrice)
VALUES
    (1, 1, 2, 35.00),
    (1, 2, 1, 65.00),
    (2, 3, 1, 320.00),
    (3, 5, 2, 75.00),
    (4, 4, 2, 45.00),
    (5, 2, 1, 65.00);

-- Update 1
UPDATE Ingredients
SET StockQuantity = StockQuantity + 50.00
WHERE IngredientID = 1;

-- Update 2
UPDATE Orders
SET Status = 'Preparing'
WHERE OrderID = 4;

--Delete 
DELETE FROM Order_Details
WHERE OrderID = 5 AND ProductID = 2;

DELETE FROM Orders
WHERE OrderID = 5 AND Status = 'Cancelled';

-- Create a standalone backup copy without foreign key constraints
SELECT * INTO Products_Backup
FROM Products;

-- Truncate the unreferenced copy
TRUNCATE TABLE Products_Backup;
GO

