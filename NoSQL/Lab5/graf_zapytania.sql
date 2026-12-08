USE GraphRestaurants;
GO

SELECT Restaurant.name
FROM Person, likes, Restaurant
WHERE MATCH (Person-(likes)->Restaurant)
AND Person.name = 'John';

SELECT Restaurant.name
FROM Person, friendOf, Person AS friend, likes, Restaurant
WHERE MATCH (Person-(friendOf)->friend-(likes)->Restaurant)
AND Person.name = 'John';

SELECT Restaurant.name
FROM Person, livesIn, City, likes, Restaurant, locatedIn
WHERE MATCH (Person-(likes)->Restaurant-(locatedIn)->City AND Person-(livesIn)->City)
AND Person.name = 'Alice';

SELECT Person.name AS osoba, friend.name AS znajomy
FROM Person, friendOf, Person AS friend
WHERE MATCH (Person-(friendOf)->friend);

SELECT Person.name AS osoba, Restaurant.name AS restauracja, likes.rating AS ocena
FROM Person, likes, Restaurant
WHERE MATCH (Person-(likes)->Restaurant);

SELECT Person.name AS osoba, STRING_AGG(f.name, '->') WITHIN GROUP (GRAPH PATH) AS lancuch
FROM Person, friendOf FOR PATH AS fo, Person FOR PATH AS f
WHERE MATCH (SHORTEST_PATH(Person(-(fo)->f)+))
AND Person.name = 'John';
GO

