USE [WideWorldImporters];
GO

SELECT
  TOP 5
  RecommendedItem.StockItemName
  ,COUNT(*)
FROM
  Nodes.StockItems AS Item
  ,Nodes.Customers AS Customers
  ,Edges.Bought AS BoughtOther
  ,Edges.Bought AS BoughtThis
  ,Nodes.StockItems AS RecommendedItem
WHERE
  MATCH(RecommendedItem<-(BoughtOther)-Customers-(BoughtThis)->Item)

  AND (Item.StockItemName LIKE 'USB food flash drive - pizza slice')
  AND (Customers.CustomerID <> 18)
  AND (Item.StockItemName <> RecommendedItem.StockItemName)
GROUP BY
  RecommendedItem.StockItemName
ORDER BY COUNT(*) DESC;
GO

WITH Current_Usr AS
(
  SELECT
    CustomerID = 18
	,StockItemID = 7
	,PurchasedCount = 1

),

Other_Usr AS
(
  SELECT
    C.CustomerID
	,P.StockItemID
	,Purchased_by_others = COUNT(*)
  FROM
    Sales.OrderLines AS OD
  JOIN
    Sales.Orders AS OH ON OH.OrderID=OD.OrderID
  JOIN
    Nodes.Customers AS C ON OH.CustomerID=C.CustomerID
  JOIN

	Current_Usr AS P ON P.StockItemID=OD.StockItemID
  WHERE
    C.CustomerID<>P.CustomerID

  GROUP BY
    C.CustomerID
	,P.StockItemID
),

Other_Items AS
(
SELECT
    C.CustomerID
	,P.StockItemID
	,Other_purchased = COUNT(*)
  FROM
    Sales.OrderLines AS OD
  JOIN
    Sales.Orders AS OH ON OH.OrderID=OD.OrderID
  JOIN
    Other_Usr AS C ON OH.CustomerID=C.CustomerID
  JOIN
    Nodes.StockItems AS P ON P.StockItemID=OD.StockItemID
  WHERE
    P.StockItemName<>'USB food flash drive - pizza slice'
  GROUP BY
    C.CustomerID
	,P.StockItemID
)

SELECT
  TOP 5
  P.StockItemName
  ,COUNT(Other_purchased)
FROM
  Other_Items
JOIN
  Nodes.StockItems AS P ON P.StockItemID=Other_Items.StockItemID
GROUP BY
  P.StockItemName
ORDER BY
  COUNT(Other_purchased) DESC;
GO
