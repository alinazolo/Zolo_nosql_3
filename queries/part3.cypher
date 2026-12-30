// ==================================================
// PART 3. BASIC QUERIES
// ==================================================


// Запит 1. Фільми жанру Thriller
// із середнім рейтингом вище 4.0

MATCH (m:Movie)-[:HAS_GENRE]->(g:Genre {name: "Thriller"})
MATCH (u:User)-[r:RATED]->(m)
WITH m,
     avg(r.rating) AS avgRating,
     count(r) AS ratingsCount
WHERE avgRating > 4.0
RETURN m.movieId AS movieId,
       m.title AS title,
       m.year AS year,
       round(avgRating, 2) AS avgRating,
       ratingsCount
ORDER BY avgRating DESC, ratingsCount DESC;


// Запит 2. Користувачі, які поставили оцінку 5
// більш ніж 50 фільмам

MATCH (u:User)-[r:RATED]->(m:Movie)
WHERE r.rating = 5
WITH u, count(DISTINCT m) AS moviesCount
WHERE moviesCount > 50
RETURN u.userId AS userId,
       u.gender AS gender,
       u.age AS age,
       moviesCount
ORDER BY moviesCount DESC;


// Запит 3. Фільми, які обидва користувачі
// оцінили на 4 або 5

MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)
      <-[r2:RATED]-(u2:User {userId: 2})
WHERE r1.rating >= 4 AND r2.rating >= 4
RETURN m.movieId AS movieId,
       m.title AS title,
       r1.rating AS user1Rating,
       r2.rating AS user2Rating
ORDER BY title;


// Запит 4. Середній рейтинг та кількість оцінок
// для кожного жанру

MATCH (u:User)-[r:RATED]->(m:Movie)
      -[:HAS_GENRE]->(g:Genre)
RETURN g.name AS genre,
       round(avg(r.rating), 2) AS avgRating,
       count(r) AS ratingsCount,
       count(DISTINCT m) AS moviesCount
ORDER BY avgRating DESC, ratingsCount DESC;


// Запит 5. Рекомендація фільмів
// на основі схожих смаків користувачів

MATCH (target:User {userId: 1})-[r1:RATED]->(m:Movie)
      <-[r2:RATED]-(similar:User)
WHERE target <> similar
      AND r1.rating >= 4
      AND r2.rating >= 4

WITH target, similar,
     count(DISTINCT m) AS commonMovies
WHERE commonMovies >= 5

MATCH (similar)-[r:RATED]->(recommended:Movie)
WHERE r.rating >= 4
      AND NOT EXISTS {
          MATCH (target)-[:RATED]->(recommended)
      }

RETURN recommended.movieId AS movieId,
       recommended.title AS title,
       count(DISTINCT similar) AS recommendedBy,
       round(avg(r.rating), 2) AS avgRating,
       sum(commonMovies) AS similarityScore
ORDER BY similarityScore DESC,
         recommendedBy DESC,
         avgRating DESC
LIMIT 10;


// Запит 6. Найкоротший шлях між користувачами
// через спільні фільми

MATCH (u1:User {userId: 1}),
      (u2:User {userId: 2})

MATCH path = shortestPath(
    (u1)-[:RATED*]-(u2)
)

RETURN path,
       length(path) AS pathLength,
       [n IN nodes(path) WHERE n:User |
           n.userId] AS users,
       [n IN nodes(path) WHERE n:Movie |
           n.title] AS movies;
