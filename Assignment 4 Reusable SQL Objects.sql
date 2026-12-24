USE Northwind;
GO


-- Task 1.1: View with all orders that have not been shipped yet
CREATE VIEW vw_UnshippedOrders
AS
SELECT
    o.OrderID,
    c.CompanyName,
    s.CompanyName AS ShippingCompany,
    o.OrderDate
FROM Orders AS o
INNER JOIN Customers AS c ON o.CustomerID = c.CustomerID
INNER JOIN Shippers  AS s ON o.ShipVia = s.ShipperID
WHERE o.ShippedDate IS NULL;
GO

-- Task 2.17
CREATE FUNCTION dbo.fn_CalculateNetLineTotal
(
    @Quantity  SMALLINT,
    @UnitPrice MONEY,
    @Discount  REAL
)
RETURNS MONEY
AS
BEGIN
    RETURN CAST(@Quantity * @UnitPrice * (1 - @Discount) AS MONEY);
END;
GO

-- Tasks 3.1 - 3.3: Procedure that validates the birth date, then inserts
CREATE PROCEDURE sp_InsertNewEmployee
    @FirstName NVARCHAR(10),
    @LastName  NVARCHAR(20),
    @Title     NVARCHAR(30),
    @BirthDate DATETIME
AS
BEGIN
    IF @BirthDate >= GETDATE()
    BEGIN
        PRINT 'Invalid Birth Date: Cannot be in the future';
        RETURN;
    END;

    INSERT INTO Employees (FirstName, LastName, Title, BirthDate)
    VALUES (@FirstName, @LastName, @Title, @BirthDate);
END;
GO


-- Task 1.2
SELECT *
FROM vw_UnshippedOrders
ORDER BY OrderDate DESC;
GO

-- Task 2.2
SELECT
    OrderID,
    ProductID,
    dbo.fn_CalculateNetLineTotal(Quantity, UnitPrice, Discount) AS NetLineTotal
FROM [Order Details];
GO

-- Task 3.4 
EXEC sp_InsertNewEmployee
    @FirstName = N'John',
    @LastName  = N'Doe',
    @Title     = N'Sales Representative',
    @BirthDate = '1990-01-01';
GO

-- Task 3.4 
EXEC sp_InsertNewEmployee
    @FirstName = N'John',
    @LastName  = N'Doe',
    @Title     = N'Sales Representative',
    @BirthDate = '2050-01-01';
GO
