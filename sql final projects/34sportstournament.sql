-- 0. CREATE DATABASE
CREATE DATABASE IF NOT EXISTS sports_tournament_db;
USE sports_tournament_db;

-- 1. DROP TABLES IF EXIST (fresh setup)
DROP TABLE IF EXISTS scores;
DROP TABLE IF EXISTS matches;
DROP TABLE IF EXISTS teams;

-- 2. TEAMS TABLE
CREATE TABLE teams (
    id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL UNIQUE
);

-- 3. MATCHES TABLE
CREATE TABLE matches (
    id INT PRIMARY KEY AUTO_INCREMENT,
    team1_id INT NOT NULL,
    team2_id INT NOT NULL,
    match_date DATE NOT NULL,
    FOREIGN KEY (team1_id) REFERENCES teams(id) ON DELETE CASCADE,
    FOREIGN KEY (team2_id) REFERENCES teams(id) ON DELETE CASCADE
);

-- 4. SCORES TABLE
CREATE TABLE scores (
    match_id INT NOT NULL,
    team_id INT NOT NULL,
    score INT NOT NULL,
    PRIMARY KEY (match_id, team_id),
    FOREIGN KEY (match_id) REFERENCES matches(id) ON DELETE CASCADE,
    FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE
);

-- 5. SAMPLE DATA

-- TEAMS
INSERT INTO teams (name) VALUES
('Eagles'),
('Tigers'),
('Sharks'),
('Wolves');

-- MATCHES
INSERT INTO matches (team1_id, team2_id, match_date) VALUES
(1, 2, '2024-06-01'),
(3, 4, '2024-06-02'),
(1, 3, '2024-06-05'),
(2, 4, '2024-06-06'),
(1, 4, '2024-06-10');

-- SCORES (match_id, team_id, score)
INSERT INTO scores VALUES
(1, 1, 3), (1, 2, 2),  -- Eagles beat Tigers
(2, 3, 1), (2, 4, 4),  -- Wolves beat Sharks
(3, 1, 2), (3, 3, 2),  -- Draw between Eagles and Sharks
(4, 2, 0), (4, 4, 1),  -- Wolves beat Tigers
(5, 1, 5), (5, 4, 2);  -- Eagles beat Wolves

-- 6. QUERY: Win/Loss/Draw Stats for each team
SELECT 
    t.name,
    SUM(CASE 
        WHEN s.score > opp.score THEN 1 ELSE 0 END) AS wins,
    SUM(CASE 
        WHEN s.score < opp.score THEN 1 ELSE 0 END) AS losses,
    SUM(CASE 
        WHEN s.score = opp.score THEN 1 ELSE 0 END) AS draws
FROM scores s
JOIN scores opp 
    ON s.match_id = opp.match_id AND s.team_id <> opp.team_id
JOIN teams t ON s.team_id = t.id
GROUP BY t.id, t.name
ORDER BY wins DESC;

-- 7. QUERY: Leaderboard Ranking (3 pts win, 1 pt draw, 0 pt loss)
SELECT 
    t.name,
    SUM(
        CASE 
            WHEN s.score > opp.score THEN 3
            WHEN s.score = opp.score THEN 1
            ELSE 0
        END
    ) AS points,
    SUM(CASE WHEN s.score > opp.score THEN 1 ELSE 0 END) AS wins,
    SUM(CASE WHEN s.score = opp.score THEN 1 ELSE 0 END) AS draws,
    SUM(CASE WHEN s.score < opp.score THEN 1 ELSE 0 END) AS losses
FROM scores s
JOIN scores opp 
    ON s.match_id = opp.match_id AND s.team_id <> opp.team_id
JOIN teams t ON s.team_id = t.id
GROUP BY t.id, t.name
ORDER BY points DESC, wins DESC;

-- 8. QUERY: All match results with winner
SELECT 
    m.id AS match_id,
    t1.name AS team1,
    t2.name AS team2,
    s1.score AS team1_score,
    s2.score AS team2_score,
    CASE
        WHEN s1.score > s2.score THEN t1.name
        WHEN s1.score < s2.score THEN t2.name
        ELSE 'Draw'
    END AS winner
FROM matches m
JOIN teams t1 ON m.team1_id = t1.id
JOIN teams t2 ON m.team2_id = t2.id
JOIN scores s1 ON m.id = s1.match_id AND s1.team_id = t1.id
JOIN scores s2 ON m.id = s2.match_id AND s2.team_id = t2.id
ORDER BY m.match_date;
