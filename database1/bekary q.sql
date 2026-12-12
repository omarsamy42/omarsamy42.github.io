CREATE DATABASE BakeryManagement
ON PRIMARY
( NAME = Bakery_primary_data,
    FILENAME = 'C:\SQLData\Bakery_primary_data.mdf',
    SIZE = 10MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 5MB ),
FILEGROUP SecondaryFG
( NAME = Bakery_secondary_data,
    FILENAME = 'C:\SQLData\Bakery_secondary_data.ndf',
    SIZE = 10MB,
    MAXSIZE = 100MB,
    FILEGROWTH = 5MB )
LOG ON
(NAME = Bakery_log1,
    FILENAME = 'C:\SQLData\Bakery_log1.ldf',
    SIZE = 5MB,
    MAXSIZE = 50MB,
    FILEGROWTH = 2MB ),
(NAME = Bakery_log2,
    FILENAME = 'C:\SQLData\Bakery_log2.ldf',
    SIZE = 5MB,
    MAXSIZE = 50MB,
    FILEGROWTH = 2MB );
GO
/* ========================================================== */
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
CONSTRAINT UQ_Suppliers_Phone UNIQUE (Phone) );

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
  CONSTRAINT CK_Ingredients_StockQuantity CHECK (StockQuantity >= 0) );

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
GO

SELECT name FROM sys.tables ORDER BY name;

/* =======Bakery Management System - Phase 2=========== */
USE BakeryManagement;
GO
-- Parent tables first (multi-row INSERT statements)
INSERT INTO Suppliers (SupplierName, ContactPerson, Phone, Email, Address)
VALUES
    ('Golden Grain Mills', 'Mahmoud Adel', '01001234567', 'sales@goldengrain.com', '15 Industrial Zone, Cairo'),
    ('Nile Dairy Farms', 'Heba Samir', '01112345678', 'orders@niledairy.com', '42 Giza Agricultural Rd, Giza'),
    ('Sweet Cane Sugar Co.', 'Tarek Nabil', '01223456789', 'info@sweetcane.com', '88 Port Said St, Alexandria'),
    ('Cacao & Spice Traders', 'Salma Fathy', '01554567890', 'contact@cacaospice.com', '10 Downtown Market, Cairo'),
    ('Fresh Harvest Orchards', 'Karim Zaki', '01095678901', 'supply@freshharvest.com', '7 Fayoum Oasis Rd, Fayoum');

INSERT INTO Products (ProductName, Description, Price, StockQuantity, Category)
VALUES
    (N'Classic Croissant', N'Flaky French butter croissant baked fresh daily', 35.00, 40, N'Pastries'),
    (N'Sourdough Loaf', N'Artisanal naturally leavened whole wheat bread', 65.00, 20, N'Bread'),
    (N'Chocolate Fudge Cake', N'Rich dark chocolate layer cake with ganache', 320.00, 8, N'Cakes'),
    (N'Cinnamon Roll', N'Soft brioche roll swirled with cinnamon and glaze', 45.00, 30, N'Pastries'),
    (N'Strawberry Tart', N'Crisp shortcrust pastry filled with vanilla cream and berries', 75.00, 15, N'Tarts');

INSERT INTO Employees (FullName, Position, Phone, Email, NationalID, Salary)
VALUES
    ('Youssef Ibrahim', 'Head Baker', '01011112222', 'youssef.ibrahim@bakery.com', '29805120101234', 9500.00),
    ('Mariam Hossam', 'Pastry Chef', '01122223333', 'mariam.hossam@bakery.com', '29908200105678', 8500.00),
    ('Ali Mostafa', 'Cashier', '01233334444', 'ali.mostafa@bakery.com', '30103150109876', 5500.00),
    ('Nadia Sherif', 'Store Manager', '01544445555', 'nadia.sherif@bakery.com', '29511040104321', 12000.00),
    (N'Omar Gamal', N'Assistant Baker', N'01066667777', N'omar.gamal@bakery.com', '30207190108765', 6000.00);

-- Child tables
INSERT INTO Ingredients (SupplierID, IngredientName, Unit, UnitPrice, StockQuantity, MinimumStock)
VALUES
    (1, 'Bread Flour', 'kg', 22.00, 150.00, 30.00),
    (2, 'Unsalted Butter', 'kg', 180.00, 40.00, 10.00),
    (3, 'Granulated Sugar', 'kg', 32.00, 80.00, 15.00),
    (4, 'Dark Chocolate Couverture', 'kg', 260.00, 25.00, 5.00),
    (5, 'Fresh Strawberries', 'kg', 45.00, 18.00, 5.00),
    (4, N'Ceylon Cinnamon Powder', N'kg', 190.00, 10.00, 2.00);

-- Linking table: Recipes
INSERT INTO Recipes (ProductID, IngredientID, QuantityRequired, Unit)
VALUES
    (1, 1, 0.15, 'kg'),
    (1, 2, 0.08, 'kg'),
    (2, 1, 0.50, 'kg'),
    (3, 4, 0.40, 'kg'),
    (4, 6, 0.02, 'kg'),
    (5, 5, 0.12, 'kg');

-- Child table: Orders
INSERT INTO Orders (CustomerName, OrderDate, TotalAmount, Status, EmployeeID)
VALUES
    ('Khaled Mansour', '2026-12-01', 135.00, 'Completed', 3),
    ('Dina El-Sayed', '2026-12-02', 320.00, 'Completed', 3),
    ('Ramy Wahba', '2026-12-05', 150.00, 'Preparing', 4),
    ('Laila Fouad', '2026-12-08', 90.00, 'Pending', 3),
    ('Hassan Reda', '2026-12-09', 65.00, 'Cancelled', 4),
    ('Mona Zaki', '2026-12-10', 110.00, 'Pending', 3);

-- Linking table: Order_Details
INSERT INTO Order_Details (OrderID, ProductID, Quantity, UnitPrice)
VALUES
    (1, 1, 2, 35.00),
    (1, 2, 1, 65.00),
    (2, 3, 1, 320.00),
    (3, 5, 2, 75.00),
    (4, 4, 2, 45.00),
    (5, 2, 1, 65.00),
    (6, 4, 1, 45.00),
    (6, 2, 1, 65.00);

-- UPDATE 1: new flour delivery arrived
UPDATE Ingredients
SET StockQuantity = StockQuantity + 50.00
WHERE IngredientID = 1;

-- UPDATE 2: order 4 moved to preparation
UPDATE Orders
SET Status = 'Preparing'
WHERE OrderID = 4;

-- DELETE 1: remove the details of the cancelled order (child first)
DELETE FROM Order_Details
WHERE OrderID = 5 AND ProductID = 2;

-- DELETE 2: remove the cancelled order itself
DELETE FROM Orders
WHERE OrderID = 5 AND Status = 'Cancelled';

-- TRUNCATE: on a copy of Products (no foreign key references it)
DROP TABLE IF EXISTS Products_Backup;
SELECT * INTO Products_Backup FROM Products;
TRUNCATE TABLE Products_Backup;
GO

-- Query 1: Pastries or Bread priced between 30 and 70, most expensive first
SELECT P.ProductName AS Product,
       P.Price       AS PriceEGP,
       P.Category
FROM Products AS P
WHERE P.Category IN ('Pastries', 'Bread')
  AND P.Price BETWEEN 30 AND 70
ORDER BY P.Price DESC;

-- Query 2: Employees whose position contains "Baker" or "Chef", A to Z
SELECT E.FullName AS EmployeeName,
       E.Position AS JobTitle,
       E.Salary
FROM Employees AS E
WHERE E.Position LIKE '%Baker%'
   OR E.Position LIKE '%Chef%'
ORDER BY E.FullName ASC;

-- Query 3: Open orders (Pending or Preparing) worth 100 or more, oldest first
SELECT O.OrderID,
       O.CustomerName AS Customer,
       O.OrderDate,
       O.TotalAmount  AS Total,
       O.Status
FROM Orders AS O
WHERE O.Status IN ('Pending', 'Preparing')
  AND O.TotalAmount >= 100
ORDER BY O.OrderDate ASC;

-- Sub-query 1: Products priced above the average price
SELECT ProductName, Price
FROM Products
WHERE Price > (SELECT AVG(Price) FROM Products);

-- Sub-query 2: Products that appear in at least one order
SELECT ProductName, Category
FROM Products
WHERE ProductID IN (SELECT ProductID FROM Order_Details);
GO

-- INNER JOIN: each ingredient with its supplier
SELECT S.SupplierID, S.SupplierName, I.IngredientID, I.IngredientName
FROM Suppliers AS S
INNER JOIN Ingredients AS I
    ON S.SupplierID = I.SupplierID;

-- LEFT JOIN: all employees, even those with no orders (NULLs appear)
SELECT E.EmployeeID, E.FullName, O.OrderID, O.Status
FROM Employees AS E
LEFT JOIN Orders AS O
    ON E.EmployeeID = O.EmployeeID;

-- RIGHT JOIN: all ingredients, even those not used in any recipe
SELECT R.ProductID, I.IngredientID, I.IngredientName
FROM Recipes AS R
RIGHT JOIN Ingredients AS I
    ON R.IngredientID = I.IngredientID;

-- FULL OUTER JOIN: all ingredients and all recipe rows
SELECT I.IngredientName, R.ProductID, R.QuantityRequired
FROM Ingredients AS I
FULL OUTER JOIN Recipes AS R
    ON I.IngredientID = R.IngredientID;

-- Join of 3 tables: supplier -> ingredient -> recipe
SELECT S.SupplierName,
       I.IngredientName,
       R.ProductID,
       R.QuantityRequired
FROM Suppliers AS S
INNER JOIN Ingredients AS I
    ON S.SupplierID = I.SupplierID
INNER JOIN Recipes AS R
    ON I.IngredientID = R.IngredientID;
GO

-- COUNT, SUM, AVG, MAX, MIN on Orders
SELECT COUNT(*)         AS OrdersCount,
       SUM(TotalAmount) AS TotalSales,
       AVG(TotalAmount) AS AverageOrder,
       MAX(TotalAmount) AS BiggestOrder,
       MIN(TotalAmount) AS SmallestOrder
FROM Orders;

-- GROUP BY: number of products and average price per category
SELECT Category,
       COUNT(*)   AS ProductsCount,
       AVG(Price) AS AveragePrice
FROM Products
GROUP BY Category;

-- GROUP BY + HAVING: employees who handled more than 1 order
SELECT EmployeeID,
       COUNT(*)         AS OrdersHandled,
       SUM(TotalAmount) AS TotalSales
FROM Orders
GROUP BY EmployeeID
HAVING COUNT(*) > 1;
GO

-- View 1: on a single table
CREATE VIEW Products_View
AS
SELECT ProductID, ProductName, Price, StockQuantity, Category
FROM Products;
GO

-- View 2: using a JOIN
CREATE VIEW Orders_Employees_View
AS
SELECT O.OrderID,
       O.CustomerName,
       O.OrderDate,
       O.TotalAmount,
       O.Status,
       E.FullName AS EmployeeName
FROM Orders AS O
INNER JOIN Employees AS E
    ON O.EmployeeID = E.EmployeeID;
GO

-- Use the views
SELECT * FROM Products_View;
GO
SELECT * FROM Orders_Employees_View;
GO

-- Drop one view
DROP VIEW Products_View;
GO
