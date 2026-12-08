CREATE DATABASE GraphRestaurants;
GO
USE GraphRestaurants;
GO

CREATE TABLE Person (ID INTEGER PRIMARY KEY, name VARCHAR(100)) AS NODE;
CREATE TABLE Restaurant (ID INTEGER NOT NULL, name VARCHAR(100), city VARCHAR(100)) AS NODE;
CREATE TABLE City (ID INTEGER PRIMARY KEY, name VARCHAR(100), stateName VARCHAR(100)) AS NODE;
CREATE TABLE likes (rating INTEGER) AS EDGE;
CREATE TABLE friendOf AS EDGE;
CREATE TABLE livesIn AS EDGE;
CREATE TABLE locatedIn AS EDGE;
GO

INSERT INTO Person (ID, name) VALUES
(1, 'John'), (2, 'Mary'), (3, 'Alice'), (4, 'Jacob'), (5, 'Julie');

INSERT INTO Restaurant (ID, name, city) VALUES
(1, 'Taco Dell', 'Bellevue'),
(2, 'Ginger and Spice', 'Seattle'),
(3, 'Noodle Land', 'Redmond');

INSERT INTO City (ID, name, stateName) VALUES
(1, 'Bellevue', 'WA'),
(2, 'Seattle', 'WA'),
(3, 'Redmond', 'WA');

INSERT INTO likes ($from_id, $to_id, rating)
SELECT Person.$node_id, Restaurant.$node_id, v.rating
FROM (VALUES (1, 1, 9), (2, 2, 9), (3, 3, 9), (4, 3, 9), (5, 2, 9), (1, 2, 4), (2, 3, 7), (3, 1, 8)) AS v(pid, rid, rating)
JOIN Person ON Person.ID = v.pid
JOIN Restaurant ON Restaurant.ID = v.rid;

INSERT INTO livesIn ($from_id, $to_id)
SELECT Person.$node_id, City.$node_id
FROM (VALUES (1, 1), (2, 2), (3, 3), (4, 3), (5, 1)) AS v(pid, cid)
JOIN Person ON Person.ID = v.pid
JOIN City ON City.ID = v.cid;

INSERT INTO locatedIn ($from_id, $to_id)
SELECT Restaurant.$node_id, City.$node_id
FROM (VALUES (1, 1), (2, 2), (3, 3)) AS v(rid, cid)
JOIN Restaurant ON Restaurant.ID = v.rid
JOIN City ON City.ID = v.cid;

INSERT INTO friendOf ($from_id, $to_id)
SELECT p1.$node_id, p2.$node_id
FROM (VALUES (1, 2), (2, 3), (3, 4), (4, 5), (5, 1), (1, 3)) AS v(a, b)
JOIN Person p1 ON p1.ID = v.a
JOIN Person p2 ON p2.ID = v.b;
GO

