/*Project 2 – SQL Data Analysis */

/*דקל שניידר*/

USE WideWorldImporters

GO

--Question 1

WITH RevenuePerYear 
AS (
    SELECT
        YEAR(SI.InvoiceDate) AS InvoiceYear,
        SUM(SIL.ExtendedPrice - SIL.TaxAmount) AS IncomePerYear,
        COUNT(DISTINCT MONTH(SI.InvoiceDate)) AS NumberOfDistinctMonth,
        SUM(SIL.ExtendedPrice - SIL.TaxAmount) / COUNT(DISTINCT MONTH(SI.InvoiceDate)) * 12 AS YearlyLinearIncome
    FROM Sales.InvoiceLines SIL INNER JOIN Sales.Invoices SI
         ON SIL.InvoiceID = SI.InvoiceID
    GROUP BY YEAR(SI.InvoiceDate)
   ),
WithGrowth 
AS (
    SELECT
        InvoiceYear,
        IncomePerYear,
        NumberOfDistinctMonth,
        YearlyLinearIncome,
        LAG(YearlyLinearIncome) OVER (ORDER BY InvoiceYear) AS PrevYearIncome
    FROM RevenuePerYear
   )
SELECT
    InvoiceYear,
	FORMAT(IncomePerYear,'#,#.00') AS IncomePerYear,
    NumberOfDistinctMonth,
	FORMAT(YearlyLinearIncome,'#,#.00') AS YearlyLinearIncome,
    CASE 
        WHEN PrevYearIncome IS NULL THEN NULL
		ELSE CAST(ROUND(100.0 * (YearlyLinearIncome - PrevYearIncome) / PrevYearIncome, 2) AS FLOAT)
    END AS GrowthRate
FROM WithGrowth
ORDER BY InvoiceYear;


GO


--Question 2

WITH CustomerQuarterlyRevenue 
AS (
    SELECT
        SC.CustomerName,
        YEAR(SI.InvoiceDate) AS TheYear,
        DATEPART(QUARTER, SI.InvoiceDate) AS TheQuarter,
        SUM(SIL.ExtendedPrice - SIL.TaxAmount) AS IncomePerQuarterYear
    FROM Sales.InvoiceLines SIL JOIN Sales.Invoices SI 
		 ON SIL.InvoiceID = SI.InvoiceID 
		 JOIN Sales.Customers SC 
		 ON SI.CustomerID = SC.CustomerID
    GROUP BY SC.CustomerName, YEAR(SI.InvoiceDate), DATEPART(QUARTER, SI.InvoiceDate)
   ),
RankedCustomers
AS (
    SELECT *,
        ROW_NUMBER() OVER ( PARTITION BY TheYear, TheQuarter ORDER BY IncomePerQuarterYear DESC ) AS RN
    FROM CustomerQuarterlyRevenue
   )
SELECT
    TheYear,
    TheQuarter,
    CustomerName,
    CAST(IncomePerQuarterYear AS MONEY) AS IncomePerQuarterYear,
    RN
FROM RankedCustomers
WHERE RN <= 5
ORDER BY TheYear, TheQuarter, RN;


GO


--Question 3

SELECT TOP 10
    SIL.StockItemID,
    WS.StockItemName,
    SUM(SIL.ExtendedPrice - SIL.TaxAmount) AS TotalProfit
FROM Sales.InvoiceLines SIL JOIN Warehouse.StockItems WS
     ON SIL.StockItemID = WS.StockItemID
GROUP BY SIL.StockItemID, WS.StockItemName
ORDER BY TotalProfit DESC;


GO


--Question 4

SELECT 
    ROW_NUMBER() OVER (ORDER BY (WSI.RecommendedRetailPrice - WSI.UnitPrice) DESC) AS Rn,
    WSI.StockItemID,
    WSI.StockItemName,
    WSI.UnitPrice,
    WSI.RecommendedRetailPrice,
    (WSI.RecommendedRetailPrice - WSI.UnitPrice) AS NominalProductProfit,
    DENSE_RANK() OVER (ORDER BY (WSI.RecommendedRetailPrice - WSI.UnitPrice) DESC) AS DNR
FROM Warehouse.StockItems WSI
ORDER BY NominalProductProfit DESC;


GO


--Question 5

SELECT
      CAST(PS.SupplierID AS VARCHAR) + ' - ' + PS.SupplierName AS SupplierDetails,
      STRING_AGG(CAST(SI.StockItemID AS VARCHAR) + '  ' + SI.StockItemName, '/, ') AS ProductList
FROM Purchasing.Suppliers PS JOIN Warehouse.StockItems SI 
     ON PS.SupplierID = SI.SupplierID
GROUP BY PS.SupplierID, PS.SupplierName
ORDER BY PS.SupplierID ASC;


GO


--Question 6

SELECT TOP 5 
     SC.CustomerID,
	 AC.CityName,
	 ACN.CountryName,
     ACN.Continent,
	 ACN.Region,
	 CAST(SUM(SIL.ExtendedPrice) AS MONEY) AS TotalExtendedPrice
FROM Sales.InvoiceLines SIL JOIN Sales.Invoices SI 
	 ON SIL.InvoiceID = SI.InvoiceID 
	 JOIN Sales.Customers SC 
	 ON SI.CustomerID = SC.CustomerID
	 LEFT JOIN Application.Cities AC 
	 ON SC.DeliveryCityID = AC.CityID
	 LEFT JOIN Application.StateProvinces SP 
	 ON AC.StateProvinceID = SP.StateProvinceID
	 LEFT JOIN Application.Countries ACN 
	 ON SP.CountryID = ACN.CountryID
GROUP BY 
    SC.CustomerID, AC.CityName, ACN.CountryName, ACN.Continent, ACN.Region
ORDER BY TotalExtendedPrice DESC;


GO


--Question 7

WITH MonthlyTotals 
AS (
    SELECT 
        YEAR(SI.InvoiceDate) AS InvoiceYear,
        MONTH(SI.InvoiceDate) AS InvoiceMonth,
        SUM(SIL.ExtendedPrice - SIL.TaxAmount) AS MonthlyTotal
    FROM Sales.Invoices SI JOIN Sales.InvoiceLines SIL 
		 ON SI.InvoiceID = SIL.InvoiceID
    GROUP BY ROLLUP(YEAR(SI.InvoiceDate), MONTH(SI.InvoiceDate))
   ),
Cumulative 
AS (
    SELECT 
        InvoiceYear,
        InvoiceMonth,
        MonthlyTotal,
        SUM(MonthlyTotal) OVER (PARTITION BY InvoiceYear ORDER BY InvoiceMonth
                                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
                               ) AS CumulativeTotal
    FROM MonthlyTotals
    WHERE InvoiceMonth IS NOT NULL
   )
SELECT 
    ISNULL(CAST(MT.InvoiceYear AS VARCHAR), 'Grand Total') AS InvoiceYear,
    ISNULL(CAST(MT.InvoiceMonth AS VARCHAR), 'Grand Total') AS InvoiceMonth,
    FORMAT(MT.MonthlyTotal, '#,#.00') AS MonthlyTotal,
    FORMAT(C.CumulativeTotal, '#,#.00') AS CumulativeTotal
FROM MonthlyTotals MT LEFT JOIN Cumulative C
    ON MT.InvoiceYear = C.InvoiceYear AND MT.InvoiceMonth = C.InvoiceMonth
WHERE NOT (MT.InvoiceYear IS NULL AND MT.InvoiceMonth IS NULL)
ORDER BY  MT.InvoiceYear,
        CASE 
            WHEN MT.InvoiceMonth IS NULL THEN 13 ELSE MT.InvoiceMonth
        END;


GO


--Question 8

SELECT *
FROM (
      SELECT 
        YEAR(OrderDate) AS OrderYear,
        MONTH(OrderDate) AS OrderMonth
      FROM Sales.Orders
     ) AS SourceData
PIVOT (
       COUNT(OrderYear)
       FOR OrderYear IN ([2013], [2014], [2015], [2016])
      ) AS PivotResult
ORDER BY OrderMonth;


GO


--Question 9

WITH OrdersCTE 
AS (
    SELECT 
        O.CustomerID,
        C.CustomerName,
        O.OrderDate,
        LAG(O.OrderDate) OVER (PARTITION BY O.CustomerID ORDER BY O.OrderDate) AS PreviousOrderDate
    FROM Sales.Orders O JOIN Sales.Customers C 
	     ON O.CustomerID = C.CustomerID
   ),
AvgDaysCTE 
AS (
    SELECT 
        CustomerID,
        CustomerName,
        OrderDate,
        PreviousOrderDate,
        DATEDIFF(DAY, PreviousOrderDate, OrderDate) AS DaysBetweenOrders,
        AVG(DATEDIFF(DAY, PreviousOrderDate, OrderDate)) OVER (PARTITION BY CustomerID) AS AvgDaysBetweenOrders,
        MAX(OrderDate) OVER (PARTITION BY CustomerID) AS LastCustOrderDate,
        MAX(OrderDate) OVER () AS LastOrderDateAll
    FROM OrdersCTE
   ),
FinalCTE 
AS (
    SELECT *,
        DATEDIFF(DAY, LastCustOrderDate, LastOrderDateAll) AS DaysSinceLastOrder,
        CASE 
            WHEN DATEDIFF(DAY, LastCustOrderDate, LastOrderDateAll) <= AvgDaysBetweenOrders THEN 'Active'
            ELSE 'Potential Churn'
        END AS CustomerStatus
    FROM AvgDaysCTE
   )
SELECT 
    CustomerID,
    CustomerName,
    OrderDate,
    PreviousOrderDate,
    AvgDaysBetweenOrders,
    LastCustOrderDate,
    LastOrderDateAll,
    DaysSinceLastOrder,
    CustomerStatus
FROM FinalCTE
ORDER BY CustomerID, OrderDate;


GO


--Question 10


WITH CustomersRenamed 
AS (
    SELECT DISTINCT C.CustomerCategoryID,
        CASE 
            WHEN C.CustomerName LIKE '%Tailspin%' THEN 'Tailspin'
            WHEN C.CustomerName LIKE '%Wingtip%' THEN 'Wingtip'
            ELSE C.CustomerName
        END AS DistinctCustName
    FROM Sales.Customers C
   ),
CustomerCountPerCategory 
AS (
    SELECT  CC.CustomerCategoryName,
            COUNT(*) AS CustomerCOUNT
    FROM CustomersRenamed CR JOIN Sales.CustomerCategories CC 
         ON CR.CustomerCategoryID = CC.CustomerCategoryID
    GROUP BY CC.CustomerCategoryName
   ),
TotalCustomers 
AS (
    SELECT COUNT(*) AS TotalCustCount FROM CustomersRenamed
   )
SELECT 
    CCP.CustomerCategoryName,
    CCP.CustomerCOUNT,
    TC.TotalCustCount,
    FORMAT(100.0 * CCP.CustomerCOUNT / TC.TotalCustCount, 'N2') + '%' AS DistributionFactor
FROM CustomerCountPerCategory CCP
CROSS JOIN TotalCustomers TC
ORDER BY CustomerCategoryName;

