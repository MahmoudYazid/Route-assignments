USE Northwind;
GO

-- Task 1.1
CREATE TABLE dbo.Project_AuditLog
(
    LogID           INT IDENTITY(1,1) NOT NULL
        CONSTRAINT PK_Project_AuditLog PRIMARY KEY,
    TableName       NVARCHAR(50) NOT NULL,
    ActionPerformed NVARCHAR(50) NOT NULL,
    ActionDate      DATETIME NOT NULL
        CONSTRAINT DF_Project_AuditLog_ActionDate DEFAULT GETDATE()
);
GO

-- Task 1.2
ALTER TABLE dbo.Project_AuditLog
ADD ChangedBy NVARCHAR(128) NOT NULL
    CONSTRAINT DF_Project_AuditLog_ChangedBy DEFAULT SUSER_SNAME();
GO

-- Task 2.1
SELECT
    UPPER(ProductName) AS ProductName,
    CASE
        WHEN UnitPrice > 50 THEN 'Premium'
        ELSE 'Standard'
    END AS PriceCategory
FROM dbo.Products;
GO

-- Task 2.2
SELECT
    p.ProductName,
    p.UnitsInStock,
    CAST(p.UnitPrice AS DECIMAL(10,2)) AS UnitPriceFormatted
FROM dbo.Products AS p
WHERE p.Discontinued = 0
  AND p.UnitsInStock > 0
ORDER BY p.UnitPrice DESC;
GO

-- Task 2.3
SELECT
    CustomerID,
    CompanyName,
    COALESCE(Region, N'No region recorded') AS RegionDisplay,
    CASE
        WHEN Region IS NULL THEN 'Missing'
        ELSE 'Real value'
    END AS RegionStatus
FROM dbo.Customers;
GO

-- Task 3.1
SELECT City, Country FROM dbo.Customers
UNION
SELECT City, Country FROM dbo.Employees;
GO

-- Task 3.2
SELECT
    c.CategoryName,
    COUNT(*) AS ProductCount
FROM dbo.Categories AS c
INNER JOIN dbo.Products AS p ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryName
HAVING COUNT(*) > 10;
GO

-- Task 3.3
SELECT
    e.FirstName + N' ' + e.LastName AS EmployeeName,
    COALESCE(m.FirstName + N' ' + m.LastName, N'No manager') AS ManagerName
FROM dbo.Employees AS e
LEFT JOIN dbo.Employees AS m ON e.ReportsTo = m.EmployeeID;
GO

-- Task 3.4
SELECT City FROM dbo.Customers
INTERSECT
SELECT City FROM dbo.Employees;
GO

-- Task 4.1
WITH EmpSales AS
(
    SELECT
        o.EmployeeID,
        SUM(od.Quantity * od.UnitPrice) AS TotalSales
    FROM dbo.Orders AS o
    INNER JOIN dbo.[Order Details] AS od ON od.OrderID = o.OrderID
    GROUP BY o.EmployeeID
)
SELECT
    e.FirstName,
    es.TotalSales
FROM EmpSales AS es
INNER JOIN dbo.Employees AS e ON e.EmployeeID = es.EmployeeID;
GO

-- Task 4.2
SELECT c.CustomerID
FROM dbo.Customers AS c
WHERE NOT EXISTS
(
    SELECT 1
    FROM dbo.Orders AS o
    WHERE o.CustomerID = c.CustomerID
);
GO

-- Task 4.3
SELECT
    p.ProductName,
    p.CategoryID,
    p.UnitPrice
FROM dbo.Products AS p
WHERE p.UnitPrice >
(
    SELECT AVG(p2.UnitPrice)
    FROM dbo.Products AS p2
    WHERE p2.CategoryID = p.CategoryID
);
GO

-- Task 4.4
SELECT ProductID, ProductName, UnitPrice
INTO #TopProducts
FROM dbo.Products
WHERE UnitPrice > 50;

SELECT ProductID, ProductName, UnitPrice
FROM #TopProducts;
GO

-- Task 4.5
DECLARE @TopCategories TABLE
(
    CategoryID   INT PRIMARY KEY,
    CategoryName NVARCHAR(15) NOT NULL,
    ProductCount INT NOT NULL
);

INSERT INTO @TopCategories (CategoryID, CategoryName, ProductCount)
SELECT TOP (3)
    c.CategoryID,
    c.CategoryName,
    COUNT(*)
FROM dbo.Categories AS c
INNER JOIN dbo.Products AS p ON p.CategoryID = c.CategoryID
GROUP BY c.CategoryID, c.CategoryName
ORDER BY COUNT(*) DESC, c.CategoryID;

SELECT CategoryID, CategoryName, ProductCount
FROM @TopCategories;
GO

-- Task 5.1
CREATE VIEW dbo.vw_CustomerOrderSummary
AS
SELECT
    c.CustomerID,
    c.CompanyName,
    COUNT(o.OrderID) AS OrderCount
FROM dbo.Customers AS c
LEFT JOIN dbo.Orders AS o ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.CompanyName;
GO

-- Task 5.2
CREATE PROCEDURE dbo.sp_GetCustomerOrders
    @CustomerID NCHAR(5)
AS
BEGIN
    SELECT
        OrderID, CustomerID, EmployeeID, OrderDate, RequiredDate,
        ShippedDate, ShipVia, Freight, ShipName, ShipAddress,
        ShipCity, ShipRegion, ShipPostalCode, ShipCountry
    FROM dbo.Orders
    WHERE CustomerID = @CustomerID;
END;
GO

EXEC dbo.sp_GetCustomerOrders @CustomerID = N'ALFKI';
GO

-- Task 5.3
CREATE FUNCTION dbo.fn_GetCustomerOrderCount (@CustomerID NCHAR(5))
RETURNS INT
AS
BEGIN
    DECLARE @OrderCount INT;

    SELECT @OrderCount = COUNT(*)
    FROM dbo.Orders
    WHERE CustomerID = @CustomerID;

    RETURN @OrderCount;
END;
GO

SELECT dbo.fn_GetCustomerOrderCount(N'ALFKI') AS AlfkiOrderCount;
GO

-- Tasks 6.1, 6.2 and 6.3
BEGIN TRY
    BEGIN TRANSACTION;

    -- Task 6.3
    SAVE TRANSACTION BeforePriceUpdate;

    -- Task 6.1
    UPDATE dbo.Products
    SET UnitPrice = UnitPrice + 5
    WHERE ProductID = 1;

    SELECT 1/0;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    -- Task 6.2
    ROLLBACK TRANSACTION;

    SELECT ERROR_MESSAGE() AS ErrorMessage;
END CATCH;

SELECT ProductID, UnitPrice
FROM dbo.Products
WHERE ProductID = 1;
GO

-- Task 7.1
CREATE TRIGGER dbo.trg_AuditProducts
ON dbo.Products
AFTER UPDATE
AS
BEGIN
    INSERT INTO dbo.Project_AuditLog (TableName, ActionPerformed)
    SELECT 'Products', 'Product Updated'
    FROM inserted;
END;
GO

-- Task 7.2
CREATE TRIGGER dbo.trg_AuditProductsDelete
ON dbo.Products
AFTER DELETE
AS
BEGIN
    INSERT INTO dbo.Project_AuditLog (TableName, ActionPerformed)
    SELECT 'Products', 'Product Deleted'
    FROM deleted;
END;
GO

-- Task 8.1
CREATE TABLE #Staging_Shippers
(
    ShipperID   INT,
    CompanyName NVARCHAR(50)
);

INSERT INTO #Staging_Shippers (ShipperID, CompanyName)
VALUES
    (1, N'Speedy Express V2'),
    (4, N'Global Logistics');
GO

-- Task 8.2
SET IDENTITY_INSERT dbo.Shippers ON;

MERGE dbo.Shippers AS target
USING #Staging_Shippers AS source
    ON target.ShipperID = source.ShipperID
WHEN MATCHED THEN
    UPDATE SET CompanyName = source.CompanyName
WHEN NOT MATCHED BY TARGET THEN
    INSERT (ShipperID, CompanyName)
    VALUES (source.ShipperID, source.CompanyName);

SET IDENTITY_INSERT dbo.Shippers OFF;
GO

-- Task 8.3
DECLARE @Watermark DATETIME = '19980501';

SELECT OrderID, CustomerID, OrderDate
FROM dbo.Orders
WHERE OrderDate > @Watermark;
GO

-- Task 8.4
SELECT t.ShipperID, t.CompanyName
FROM dbo.Shippers AS t
WHERE NOT EXISTS
(
    SELECT 1
    FROM #Staging_Shippers AS s
    WHERE s.ShipperID = t.ShipperID
);
GO

-- Task 9.1
SELECT
    CategoryID,
    ProductName,
    UnitPrice,
    RANK()       OVER (PARTITION BY CategoryID ORDER BY UnitPrice DESC) AS PriceRank,
    DENSE_RANK() OVER (PARTITION BY CategoryID ORDER BY UnitPrice DESC) AS PriceDenseRank
FROM dbo.Products;
GO

-- Task 9.2
SELECT
    OrderID,
    CustomerID,
    OrderDate,
    LAG(OrderDate) OVER (PARTITION BY CustomerID ORDER BY OrderDate, OrderID) AS PreviousOrderDate
FROM dbo.Orders;
GO

-- Task 9.3
WITH RankedOrders AS
(
    SELECT
        OrderID,
        CustomerID,
        OrderDate,
        ROW_NUMBER() OVER
            (PARTITION BY CustomerID ORDER BY OrderDate DESC, OrderID DESC) AS RowNum
    FROM dbo.Orders
)
SELECT OrderID, CustomerID, OrderDate
FROM RankedOrders
WHERE RowNum = 1;
GO

-- Task 9.4
SELECT
    ProductName,
    UnitPrice,
    NTILE(4) OVER (ORDER BY UnitPrice DESC) AS PriceQuartile
FROM dbo.Products;
GO

-- Task 9.5
SELECT
    OrderID,
    OrderDate,
    Freight,
    SUM(Freight) OVER
    (
        ORDER BY OrderDate, OrderID
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS RunningFreight
FROM dbo.Orders
ORDER BY OrderDate, OrderID;
GO

-- Task 10.1
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
ON dbo.Orders (CustomerID)
INCLUDE (OrderDate, Freight);
GO

-- Task 10.2
SELECT OrderID, OrderDate
FROM dbo.Orders
WHERE YEAR(OrderDate) = 1997;
GO

SELECT OrderID, OrderDate
FROM dbo.Orders
WHERE OrderDate >= '19970101'
  AND OrderDate <  '19980101';
GO

-- Task 10.4
UPDATE STATISTICS Orders;
GO
