-- Use or create database
CREATE DATABASE IF NOT EXISTS movie_db;
USE movie_db;

-- Disable foreign key checks to allow dropping tables safely
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS ratings;
DROP TABLE IF EXISTS movies;
DROP TABLE IF EXISTS genres;

-- Enable foreign key checks back
SET FOREIGN_KEY_CHECKS = 1;

-- Create genres table
CREATE TABLE genres (
  id INT PRIMARY KEY,
  name VARCHAR(100) NOT NULL
);

-- Create movies table
CREATE TABLE movies (
  id INT PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  release_year YEAR NOT NULL,
  genre_id INT NOT NULL,
  FOREIGN KEY (genre_id) REFERENCES genres(id) ON DELETE CASCADE
);

-- Create ratings table
CREATE TABLE ratings (
  user_id INT NOT NULL,
  movie_id INT NOT NULL,
  score TINYINT NOT NULL CHECK (score BETWEEN 1 AND 10),
  PRIMARY KEY (user_id, movie_id),
  FOREIGN KEY (movie_id) REFERENCES movies(id) ON DELETE CASCADE
);

-- Insert sample data into genres
INSERT INTO genres (id, name) VALUES
(1, 'Action'),
(2, 'Comedy'),
(3, 'Drama');

-- Insert sample data into movies
INSERT INTO movies (id, title, release_year, genre_id) VALUES
(1, 'Fast & Furious', 2019, 1),
(2, 'The Hangover', 2009, 2),
(3, 'The Godfather', 1972, 3);

-- Insert sample data into ratings
INSERT INTO ratings (user_id, movie_id, score) VALUES
(1, 1, 8),
(2, 1, 7),
(3, 2, 9),
(1, 3, 10),
(2, 3, 9);

-- Query: Average rating per movie with genre name
SELECT
  m.title,
  g.name AS genre,
  m.release_year,
  ROUND(AVG(r.score), 2) AS avg_rating
FROM movies m
JOIN genres g ON m.genre_id = g.id
LEFT JOIN ratings r ON m.id = r.movie_id
GROUP BY m.id, m.title, g.name, m.release_year
ORDER BY avg_rating DESC;

-- Query: List movies of a specific genre with average rating (example: 'Action')
SELECT
  m.title,
  ROUND(AVG(r.score), 2) AS avg_rating
FROM movies m
JOIN genres g ON m.genre_id = g.id
LEFT JOIN ratings r ON m.id = r.movie_id
WHERE g.name = 'Action'
GROUP BY m.id, m.title;
