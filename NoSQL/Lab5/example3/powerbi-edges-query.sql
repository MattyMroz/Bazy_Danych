SELECT TOP 200
  Source = C.CustomerName
  ,Target = P.StockItemName
  ,Weight = B.PurchasedCount
FROM
  Nodes.Customers AS C
  ,Edges.Bought AS B
  ,Nodes.StockItems AS P
WHERE
  MATCH(C-(B)->P)
ORDER BY
  B.PurchasedCount DESC, C.CustomerName, P.StockItemName
