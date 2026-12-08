USE [WideWorldImporters];
GO

CREATE TABLE Nodes.Customers
(
  [CustomerID] INTEGER NOT NULL
  ,[CustomerName] NVARCHAR(100) NOT NULL
  ,[WebsiteURL] NVARCHAR(256) NOT NULL
)
AS NODE;
GO

INSERT INTO Nodes.Customers
(
  [CustomerID]
  ,[CustomerName]
  ,[WebsiteURL]
)
SELECT
  [CustomerID]
  ,[CustomerName]
  ,[WebsiteURL]
FROM
  Sales.Customers;
GO

IF OBJECT_ID('Nodes.StockItems', 'U') IS NULL
  CREATE TABLE Nodes.StockItems
  (
    StockItemID INTEGER IDENTITY(1, 1) NOT NULL
    ,StockItemName NVARCHAR(100) NOT NULL
    ,Barcode NVARCHAR(50) NULL
    ,Photo VARBINARY(MAX)
    ,LastEditedBy INTEGER NOT NULL
  )
  AS NODE;
  GO

IF OBJECT_ID('Nodes.StockItems', 'U') IS NOT NULL
BEGIN
  SET IDENTITY_INSERT Nodes.StockItems ON;

  INSERT INTO Nodes.StockItems
  (
    StockItemID
    ,StockItemName
    ,LastEditedBy
  )
  SELECT
    StockItemID
    ,StockItemName
    ,LastEditedBy
  FROM
    Warehouse.StockItems;

  SET IDENTITY_INSERT Nodes.StockItems OFF;
END;

CREATE TABLE Edges.Bought
(
  [PurchasedCount] BIGINT
)
AS EDGE;
GO

INSERT INTO Edges.Bought
(
  $from_id
  ,$to_id
  ,[PurchasedCount]
)
SELECT

  C.$node_id

  ,P.$node_id

  ,PurchasedCount = COUNT(OD.OrderLineID)
FROM
  Sales.OrderLines AS OD
JOIN
  Sales.Orders AS OH ON OH.OrderID = OD.OrderID
JOIN
  Nodes.Customers AS C ON C.CustomerID = OH.CustomerID
JOIN
  Nodes.StockItems AS P ON P.StockItemID = OD.StockItemID
GROUP BY
  C.$node_id
  ,P.$node_id;
GO
