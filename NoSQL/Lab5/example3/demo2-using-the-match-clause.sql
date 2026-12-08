USE [WideWorldImporters];
GO

SELECT * FROM Edges.Friends;

SELECT
  P1.FullName
  ,P1.[Language]
  ,Friends_Number = COUNT(*)
FROM
  Nodes.Person AS P1
  ,Edges.Friends AS Friends
  ,Nodes.Person AS P2
WHERE
  MATCH(P1-(Friends)->P2)
  AND (P1.[Language] = 'Finnish')
GROUP BY
  P1.FullName, P1.[Language]
ORDER BY
  Friends_Number DESC, P1.[Language];
GO

SELECT
  TOP 5
  P1.FullName
  ,P1.[Language]
  ,GreekFriends = COUNT(*)
FROM
  Nodes.Person AS P1
  ,Edges.Friends AS F1
  ,Nodes.Person AS P2
  ,Edges.Friends AS F2
  ,Nodes.Person AS P3
WHERE
  MATCH(P1-(F1)-> P2-(F2)-> P3)
  AND ((P2.[Language] = 'Greek') OR (P3.[Language] = 'Greek'))
GROUP BY
  P1.FullName, P1.[Language]
ORDER BY
  GreekFriends DESC, P1.[Language];
GO

SELECT
  P1.FullName
  ,P2.FullName
  ,P2.[Language]

FROM
  Nodes.Person AS P1
  ,Edges.Friends AS F1
  ,Nodes.Person AS P2
  ,Edges.Friends AS F2
  ,Nodes.Person AS P3
WHERE
  MATCH(P1-(F1)-> P2 <-(F2)-P3)
  AND (P2.[Language] = 'Croatian')
  AND (P1.$node_id <> P3.$node_id);
GO
