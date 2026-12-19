-- Sual 1: Qiyməti 50-dən yuxarı olan məhsulların bahadan ucuza sıralanması.
-- Məqsəd: Anbarda ən çox gəlir gətirə biləcək bahalı məhsulları və onların qiymətlərini görmək.
SELECT ProductID, ProductName, UnitPrice 
FROM Products
WHERE UnitPrice > 50
ORDER BY UnitPrice DESC;

-- Sual 2: Londonda yaşayan və "Sales Representative" vəzifəsində işləyən əməkdaşlar.
-- Məqsəd: London ofisində yerli müştərilərlə birbaşa işləyən satış komandamızın kimlərdən ibarət olduğunu bilmək.
SELECT EmployeeID, FirstName, LastName, Title, City 
FROM Employees
WHERE City = 'London' AND Title = 'Sales Representative';

-- Sual 3: Ən çox sifariş verən top 5 müştəri.
-- Məqsəd: Şirkətdən ən tez-tez alış-veriş edən və ən sadiq 5 müştərini müəyyən etmək.
SELECT CustomerID, COUNT(OrderID) AS TotalOrders
FROM Orders
GROUP BY CustomerID
ORDER BY TotalOrders DESC
LIMIT 5;

-- Sual 4: Müqavilə vaxtından gec göndərilən və daşıma xərci 100 dollardan çox olan ilk 10 sifariş.
-- Məqsəd: Logistika şöbəsində ən çox gecikən və ən yüksək xərcli 10 sifarişi tapıb analiz etmək.
SELECT OrderID, CustomerID, RequiredDate, ShippedDate, Freight
FROM Orders
WHERE ShippedDate > RequiredDate AND Freight > 100
ORDER BY Freight DESC
LIMIT 10;

-- Sual 5: ABŞ (USA) xaricində yerləşən müştərilərin siyahısı.
-- Məqsəd: Beynəlxalq bazarlardakı müştəri bazamızı analiz etmək və xarici ölkələrdəki aktivliyimizi görmək.
SELECT CustomerID, CompanyName, ContactName, Country, City
FROM Customers
WHERE Country <> 'USA'
ORDER BY Country ASC, City ASC;

-- Checkpoint 2
-- Məqsəd: Sifarişlərin (Orders) hansı müştəriyə (Customers) aid olduğunu, hansı işçi (Employees) tərəfindən işlənildiyini, 
-- həmin işçinin rəhbərinin (Manager) kim olduğunu və sifarişin hansı kuryer şirkəti (Shippers) ilə göndərildiyini tək bir cədvəldə görmək.
SELECT 
    o.OrderID, 
    c.CompanyName, 
    e.FirstName, 
    e.LastName, 
    m.FirstName AS ManagerFirstName,
    s.CompanyName AS ShipperName
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
INNER JOIN Employees e ON o.EmployeeID = e.EmployeeID
LEFT JOIN Employees m ON e.ReportsTo = m.EmployeeID
INNER JOIN Shippers s ON o.ShipVia = s.ShipperID;

-- CHECKPOINT 3: Aggregation with GROUP BY/HAVING
-- Məqsəd: Şirkətdə ümumi sifariş sayı 1800-dən çox olan ən yüksək performanslı işçilərin (top performers) təyini.

SELECT 
    e.EmployeeID,
    COUNT(o.OrderID) AS TotalOrders
FROM Employees e 
LEFT JOIN Orders o ON e.EmployeeID = o.EmployeeID
GROUP BY e.EmployeeID
HAVING COUNT(o.OrderID) > 1800
ORDER BY TotalOrders DESC;

-- CHECKPOINT 4: Subquery and CTE
-- Məqsəd: Şirkətin ümumi məhsul portfelindəki orta qiymətdən daha baha olan məhsulların siyahılanması.

WITH OrtaQiymət AS (
    SELECT AVG(UnitPrice) AS AvgPrice 
    FROM Products
)
SELECT p.ProductID, p.ProductName, p.UnitPrice
FROM Products p
CROSS JOIN OrtaQiymət o
WHERE p.UnitPrice > o.AvgPrice
ORDER BY p.UnitPrice DESC;

-- Checkpoint 5
-- İzah: Sətirləri itirmədən analiz etmək üçün Window Function (RANK() OVER) istifadə etdim.
-- PARTITION BY ilə məhsulları kateqoriyalarına ayırdım, 
-- ORDER BY ilə isə hər kateqoriyanın öz içində qiymətləri baha olandan ucuza sıralayaraq hər məhsulun neçənci yerdə dayandığını (PriceRank) tapdım.
SELECT 
    CategoryID, 
    ProductName, 
    UnitPrice,
    RANK() OVER (PARTITION BY CategoryID ORDER BY UnitPrice DESC) AS PriceRank
FROM Products;

-- CHECKPOINT 6: Optimallaşdırma
-- İzah: Sorğu hər məhsul üçün [Order Details] cədvəlində (~609 min sətir) axtarış aparır.
-- ProductID üzrə indeks yaratdıqda baza bütün cədvəli oxumur, lazım olan sətirlərə birbaşa keçir.

-- 1. Sorğu (EXISTS variantı)
SELECT p.ProductID, p.ProductName
FROM Products p
WHERE EXISTS (
    SELECT 1 FROM [Order Details] od
    WHERE od.ProductID = p.ProductID AND od.Quantity > 100
);

-- 2. Sorğu (JOIN variantı)
SELECT DISTINCT p.ProductID, p.ProductName
FROM Products p
INNER JOIN [Order Details] od ON p.ProductID = od.ProductID
WHERE od.Quantity > 100;

-- 3. İndeksin yaradılması
CREATE INDEX IF NOT EXISTS ix_orderdetails_product_qty
ON [Order Details] (ProductID, Quantity);
