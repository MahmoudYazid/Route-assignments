--task1 1.1
SELECT C.CustomerID, C.CompanyName ,Count(OrderID) as numberOfOrders
from Customers as C left join Orders as  O 
on C.CustomerID = O.CustomerID 
Group by C.CustomerID, C.CompanyName 
having Count(OrderID) =0

-- 1.2
Select City from Customers UNION Select City from Employees 

-- 1.3 

Select 
E1.FirstName + ' '+ E1.LastName as EmployeeName , 

(Select FirstName + ' ' + LastName from Employees as e where e.EmployeeID=E1.ReportsTo) AS ManagerName

from Employees as E1 

--2.1
SELECT * from Products as p
WHERE (SELECT AVG(UnitPrice) from Products) <=  p.UnitPrice 

--2.2
select * 
, (select TOP(1) OrderDate from Orders as o where c.CustomerID =  o.CustomerID order by OrderDate DESC) as LatestOrderDate
from Customers as c ;

-- 3.1 , -- 3.2 

WITH CategoryAverages as (

	SELECT CategoryID , AVG(UnitPrice) as AVGUnitPrice from Products group by CategoryID

)
select P.ProductName , C.CategoryName , P.UnitPrice , CA.AVGUnitPrice ,  (CA.AVGUnitPrice - P.UnitPrice) as PriceDifference
from CategoryAverages as CA inner join Categories as C
on C.CategoryID = CA.CategoryID
join  Products as p 
on p.CategoryID = C.CategoryID


