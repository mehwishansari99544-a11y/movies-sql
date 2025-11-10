CREATE DATABASE MovieDB;
USE MovieDB;

--- Create Tables
CREATE TABLE Movies (
    movie_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100),
    release_year YEAR,
    genre VARCHAR(50),
    language VARCHAR(50),
    duration INT,
    budget DECIMAL(12,2),
    rating DECIMAL(3,1)
);

CREATE TABLE Directors (
    director_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    country VARCHAR(50)
);

CREATE TABLE Actors (
    actor_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    birth_year YEAR
);

CREATE TABLE Movie_Director (
    movie_id INT,
    director_id INT,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id),
    FOREIGN KEY (director_id) REFERENCES Directors(director_id)
);

CREATE TABLE Movie_Actor (
    movie_id INT,
    actor_id INT,
    role VARCHAR(50),
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id),
    FOREIGN KEY (actor_id) REFERENCES Actors(actor_id)
);

CREATE TABLE Sales (
    sale_id INT AUTO_INCREMENT PRIMARY KEY,
    movie_id INT,
    tickets_sold INT,
    revenue DECIMAL(12,2),
    sale_date DATE,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id)
);

----  Insert Data
INSERT INTO Movies (title, release_year, genre, language, duration, budget, rating) VALUES
('Inception', 2010, 'Sci-Fi', 'English', 148, 160000000, 8.8),
('Titanic', 1997, 'Romance', 'English', 195, 200000000, 7.9),
('The Dark Knight', 2008, 'Action', 'English', 152, 185000000, 9.0),
('Interstellar', 2014, 'Sci-Fi', 'English', 169, 165000000, 8.6),
('Avatar', 2009, 'Fantasy', 'English', 162, 237000000, 7.8),
('3 Idiots', 2009, 'Comedy', 'Hindi', 170, 5500000, 8.4),
('Dangal', 2016, 'Drama', 'Hindi', 161, 9000000, 8.3);

INSERT INTO Directors (name, country) VALUES
('Christopher Nolan', 'UK'),
('James Cameron', 'Canada'),
('Rajkumar Hirani', 'India'),
('Nitesh Tiwari', 'India');

INSERT INTO Actors (name, birth_year) VALUES
('Leonardo DiCaprio', 1974),
('Christian Bale', 1974),
('Anne Hathaway', 1982),
('Kate Winslet', 1975),
('Aamir Khan', 1965),
('Fatima Sana Shaikh', 1992);

INSERT INTO Movie_Director VALUES
(1,1),(2,2),(3,1),(4,1),(5,2),(6,3),(7,4);

INSERT INTO Movie_Actor VALUES
(1,1,'Lead'),(2,1,'Lead'),(2,4,'Lead'),(3,2,'Lead'),(4,3,'Lead'),
(5,1,'Lead'),(6,5,'Lead'),(7,5,'Lead'),(7,6,'Supporting');

INSERT INTO Sales (movie_id, tickets_sold, revenue, sale_date) VALUES
(1,12000000,825000000,'2010-07-16'),
(2,30000000,2187000000,'1997-12-19'),
(3,25000000,1005000000,'2008-07-18'),
(4,15000000,677000000,'2014-11-07'),
(5,32000000,2847000000,'2009-12-18'),
(6,10000000,85000000,'2009-12-25'),
(7,15000000,310000000,'2016-12-23');


-- Total revenue generated
SELECT CONCAT('$', FORMAT(SUM(revenue), 0)) AS total_revenue FROM Sales;

---- Top 5 movies by revenue
SELECT m.title, SUM(s.revenue) AS total_revenue
FROM Movies m
JOIN Sales s ON m.movie_id = s.movie_id
GROUP BY m.title
ORDER BY total_revenue DESC
LIMIT 5;

--- Director-wise total revenue
SELECT d.name AS director, SUM(s.revenue) AS total_revenue
FROM Directors d
JOIN Movie_Director md ON d.director_id = md.director_id
JOIN Sales s ON md.movie_id = s.movie_id
GROUP BY d.name
ORDER BY total_revenue DESC;

--- Genre-wise average rating
SELECT genre, ROUND(AVG(rating),2) AS avg_rating
FROM Movies
GROUP BY genre
ORDER BY avg_rating DESC;

---- Calculate profit for each movie
SELECT m.title, 
       m.budget, 
       s.revenue, 
       (s.revenue - m.budget) AS profit
FROM Movies m
JOIN Sales s ON m.movie_id = s.movie_id
ORDER BY profit DESC;

--- Top 3 actors based on revenue
SELECT a.name, SUM(s.revenue) AS total_revenue
FROM Actors a
JOIN Movie_Actor ma ON a.actor_id = ma.actor_id
JOIN Sales s ON ma.movie_id = s.movie_id
GROUP BY a.name
ORDER BY total_revenue DESC
LIMIT 3;

--- Cumulative revenue growth by release year
SELECT release_year,
       SUM(SUM(s.revenue)) OVER (ORDER BY release_year) AS cumulative_revenue
FROM Movies m
JOIN Sales s ON m.movie_id = s.movie_id
GROUP BY release_year
ORDER BY release_year;


---- Create a View (for quick access)
CREATE VIEW TopRatedMovies AS
SELECT title, genre, rating
FROM Movies
WHERE rating > 8.5
ORDER BY rating DESC;

-- Check the view
SELECT * FROM TopRatedMovies;

---- Stored Procedure
DELIMITER //
CREATE PROCEDURE GetMoviesByGenre(IN genreName VARCHAR(50))
BEGIN
    SELECT title, release_year, rating
    FROM Movies
    WHERE genre = genreName;
END //
DELIMITER ;

-- Call the procedure
CALL GetMoviesByGenre('Sci-Fi');

--- Trigger (to log new movie inserts)
CREATE TABLE Movie_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    movie_title VARCHAR(100),
    action VARCHAR(50),
    log_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
CREATE TRIGGER after_movie_insert
AFTER INSERT ON Movies
FOR EACH ROW
BEGIN
    INSERT INTO Movie_Log (movie_title, action)
    VALUES (NEW.title, 'New Movie Added');
END //
DELIMITER ;

-- Test Trigger
INSERT INTO Movies (title, release_year, genre, language, duration, budget, rating)
VALUES ('Joker', 2019, 'Drama', 'English', 122, 55000000, 8.5);

SELECT * FROM Movie_Log;