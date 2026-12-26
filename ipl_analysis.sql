-- ============================================================================
-- IPL Match Analysis (2008 - 2019) - MySQL 8+ Schema & Business KPI Queries
-- Source CSV: clean_data.csv exported from AvaniVyas_IPL_Updated.ipynb
-- ============================================================================

CREATE DATABASE IF NOT EXISTS ipl_db;
USE ipl_db;

-- 1. Table Schema (column names & types match clean_data.csv)
CREATE TABLE IF NOT EXISTS ipl_matches (
    id              INT PRIMARY KEY,
    season          INT NOT NULL,
    city            VARCHAR(100),
    `date`          DATE,
    team1           VARCHAR(100) NOT NULL,
    team2           VARCHAR(100) NOT NULL,
    toss_winner     VARCHAR(100) NOT NULL,
    toss_decision   VARCHAR(10)  NOT NULL,
    result          VARCHAR(20)  NOT NULL,
    dl_applied      INT          NOT NULL,
    winner          VARCHAR(100),
    win_by_runs     INT          NOT NULL,
    win_by_wickets  INT          NOT NULL,
    player_of_match VARCHAR(100),
    venue           VARCHAR(150) NOT NULL,
    umpire1         VARCHAR(100),
    umpire2         VARCHAR(100),
    `month`         INT,
    toss_winner_won DECIMAL(3,1),
    won_by          VARCHAR(20),
    match_closeness VARCHAR(20)
);

-- Q1: Overall Match Summary & Toss Winner Win %
SELECT
    COUNT(*) AS total_matches,
    COUNT(winner) AS completed_matches,
    SUM(CASE WHEN result = 'tie' THEN 1 ELSE 0 END) AS tied_matches,
    SUM(CASE WHEN result = 'no result' THEN 1 ELSE 0 END) AS no_result_matches,
    ROUND(100.0 * SUM(toss_winner_won) / NULLIF(COUNT(winner), 0), 1) AS toss_winner_win_pct
FROM ipl_matches;

-- Q2: Does Toss Decision Matter? (Field vs Bat Win %)
SELECT
    toss_decision,
    COUNT(*) AS matches,
    SUM(toss_winner_won) AS toss_winner_wins,
    ROUND(100.0 * SUM(toss_winner_won) / COUNT(*), 1) AS win_pct
FROM ipl_matches
WHERE winner IS NOT NULL
GROUP BY toss_decision
ORDER BY win_pct DESC;

-- Q3: Chasing vs Defending Win % (Normal Decisive Matches)
SELECT
    won_by,
    COUNT(*) AS wins,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS win_share_pct
FROM ipl_matches
WHERE result = 'normal'
GROUP BY won_by;

-- Q4: Venue-wise Chase Win % (Venues with >= 20 Normal Matches)
SELECT
    venue,
    COUNT(*) AS decisive_matches,
    SUM(CASE WHEN won_by = 'chasing' THEN 1 ELSE 0 END) AS chase_wins,
    SUM(CASE WHEN won_by = 'defending' THEN 1 ELSE 0 END) AS defend_wins,
    ROUND(100.0 * SUM(CASE WHEN won_by = 'chasing' THEN 1 ELSE 0 END) / COUNT(*), 1) AS chase_win_pct
FROM ipl_matches
WHERE result = 'normal'
GROUP BY venue
HAVING COUNT(*) >= 20
ORDER BY chase_win_pct DESC;

-- Q5: Season-wise Toss Decision Shift & Chase Win %
SELECT
    season,
    COUNT(*) AS total_matches,
    ROUND(100.0 * SUM(CASE WHEN toss_decision = 'field' THEN 1 ELSE 0 END) / COUNT(*), 1) AS chose_field_pct,
    ROUND(100.0 * SUM(CASE WHEN result = 'normal' AND won_by = 'chasing' THEN 1 ELSE 0 END) /
          NULLIF(SUM(CASE WHEN result = 'normal' THEN 1 ELSE 0 END), 0), 1) AS chase_win_pct
FROM ipl_matches
GROUP BY season
ORDER BY season;

-- Q6: Overall Franchise Leaderboard (Matches Played, Wins, Win %)
WITH all_appearances AS (
    SELECT team1 AS team, winner FROM ipl_matches WHERE winner IS NOT NULL
    UNION ALL
    SELECT team2 AS team, winner FROM ipl_matches WHERE winner IS NOT NULL
)
SELECT
    team,
    COUNT(*) AS matches_played,
    SUM(CASE WHEN team = winner THEN 1 ELSE 0 END) AS wins,
    ROUND(100.0 * SUM(CASE WHEN team = winner THEN 1 ELSE 0 END) / COUNT(*), 1) AS win_pct
FROM all_appearances
GROUP BY team
ORDER BY wins DESC;

-- Q7: Top 10 Man of the Match Winners
SELECT
    player_of_match,
    COUNT(*) AS mom_awards
FROM ipl_matches
WHERE player_of_match IS NOT NULL
GROUP BY player_of_match
ORDER BY mom_awards DESC
LIMIT 10;

-- Q8: Match Closeness Distribution (Non-DLS Normal Matches)
SELECT
    match_closeness,
    COUNT(*) AS match_count,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_share
FROM ipl_matches
WHERE result = 'normal' AND dl_applied = 0
GROUP BY match_closeness
ORDER BY match_count DESC;
