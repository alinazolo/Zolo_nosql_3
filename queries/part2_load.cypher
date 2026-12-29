// ==================================================
// PART 2. DATA LOADING
// ==================================================


// 1. Завантаження користувачів (User)

LOAD CSV WITH HEADERS FROM 'file:///users.csv' AS row
MERGE (u:User {userId: toInteger(row.userId)})
SET u.gender = row.gender,
    u.age = toInteger(row.age),
    u.occupation = toInteger(row.occupation),
    u.zipCode = row.zipCode;


// 2. Завантаження фільмів (Movie)

LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
MERGE (m:Movie {movieId: toInteger(row.movieId)})
SET m.title = row.title,
    m.year = toInteger(row.year);


// 3. Завантаження жанрів (Genre)

LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row
UNWIND split(row.genres, '|') AS genreName
MERGE (g:Genre {name: trim(genreName)});


// ==================================================
// 4. Створення обмежень унікальності та індексів
// ==================================================

CREATE CONSTRAINT user_id_unique IF NOT EXISTS
FOR (u:User)
REQUIRE u.userId IS UNIQUE;

CREATE CONSTRAINT movie_id_unique IF NOT EXISTS
FOR (m:Movie)
REQUIRE m.movieId IS UNIQUE;

CREATE CONSTRAINT genre_name_unique IF NOT EXISTS
FOR (g:Genre)
REQUIRE g.name IS UNIQUE;


// Очікування готовності індексів

CALL db.awaitIndexes(300);


// ==================================================
// 5. Створення зв'язків HAS_GENRE
// ==================================================

LOAD CSV WITH HEADERS FROM 'file:///movies.csv' AS row

MATCH (m:Movie {movieId: toInteger(row.movieId)})

UNWIND split(row.genres, '|') AS genreName

MATCH (g:Genre {name: trim(genreName)})

MERGE (m)-[:HAS_GENRE]->(g);


// ==================================================
// 6. Завантаження оцінок (RATED) пакетами
// ==================================================

CALL apoc.periodic.iterate(
    "
    LOAD CSV WITH HEADERS
    FROM 'file:///ratings.csv' AS row
    RETURN row
    ",
    "
    MATCH (u:User {userId: toInteger(row.userId)})
    MATCH (m:Movie {movieId: toInteger(row.movieId)})

    MERGE (u)-[r:RATED]->(m)

    SET r.rating = toInteger(row.rating),
        r.timestamp = toInteger(row.timestamp)
    ",
    {
        batchSize: 10000,
        parallel: false,
        retries: 3
    }
)
YIELD batches, total, timeTaken,
      committedOperations, failedOperations,
      failedBatches, errorMessages

RETURN batches, total, timeTaken,
       committedOperations, failedOperations,
       failedBatches, errorMessages;


// ==================================================
// 7. Перевірка результатів завантаження
// ==================================================

// Кількість користувачів
MATCH (u:User)
RETURN count(u) AS users;

// Кількість фільмів
MATCH (m:Movie)
RETURN count(m) AS movies;

// Кількість жанрів
MATCH (g:Genre)
RETURN count(g) AS genres;

// Кількість оцінок
MATCH ()-[r:RATED]->()
RETURN count(r) AS ratings;

// Кількість зв'язків між фільмами та жанрами
MATCH ()-[r:HAS_GENRE]->()
RETURN count(r) AS movieGenres;

// Загальна кількість вузлів
MATCH (n)
RETURN count(n) AS totalNodes;

// Загальна кількість зв'язків
MATCH ()-[r]->()
RETURN count(r) AS totalRelationships;


// ==================================================
// 8. Візуальна перевірка графа
// ==================================================

MATCH path = (u:User)-[:RATED]->(m:Movie)
             -[:HAS_GENRE]->(g:Genre)
RETURN path
LIMIT 25;
