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
GO

SELECT name FROM sys.tables ORDER BY name;
