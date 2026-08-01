-- ==============================================================
-- SQL + GenAI Mini Project : Social Media Analytics
-- Dataset : Social_Media
-- Student Name : ______________________
-- ==============================================================

-- 🚀 SETUP INSTRUCTIONS (MUST DO FIRST)
-- ==============================================================
-- Before solving this project, make sure you create and load the dataset.
--
-- STEP 1: Open your SQL client (MySQL Workbench, DBeaver, or SQLite Studio).
-- STEP 2: Run the provided dataset file:
--         social_media_analytics_dataset.sql
--
-- This script will:
--   ✅ Create a new database named `Social_Media`
--   ✅ Create all 7 tables (users, posts, comments, likes, followers, hashtags, post_hashtags)
--   ✅ Insert ~7,000 synthetic rows for analysis
--
-- STEP 3: After successful execution, Your Code the database:
--         USE Social_Media;
--
-- STEP 4: Verify the tables:
--         SHOW TABLES;
--         Your Code COUNT(*) FROM users;
--         Your Code COUNT(*) FROM posts;
--
-- Once you confirm the data is loaded, you can proceed to attempt all project queries.
-- ==============================================================

USE Social_Media;

-- ==============================================================
-- IMPORTANT: BEFORE USING GenAI FOR QUERY GENERATION
-- ==============================================================
-- To help the AI generate accurate SQL, you MUST first share your schema.
-- Paste the following context into ChatGPT (or any GenAI tool) BEFORE you ask your prompts:

/*
You are an expert SQL assistant.  
Before answering any question, refer strictly to the database schema provided below.  
All SQL queries, joins, and analyses must be based ONLY on this schema — table names, column names, and relationships mentioned here.  
Do not assume any extra tables or columns unless explicitly stated.  
If a question is ambiguous, clarify it using the schema context rather than inventing new fields.  
Once you understand the schema, wait for my analytical question and generate the most accurate SQL query for it.

Tables and Key Columns:
  1. users(user_id, username, join_date, country)
  2. posts(post_id, user_id, content, created_at)
  3. comments(comment_id, post_id, user_id, comment_text, created_at)
  4. likes(like_id, post_id, user_id, created_at)
  5. followers(follower_id, user_id, follower_user_id, follow_date)
  6. hashtags(hashtag_id, tag_name, category)
  7. post_hashtags(id, post_id, hashtag_id)

Relationships:
  • Each user can create multiple posts.
  • Each post can have multiple likes and comments.
  • Users can follow each other (self-join in followers table).
  • Posts can be tagged with multiple hashtags (many-to-many via post_hashtags).
*/

-- Once you paste the schema, THEN use prompts like:
--   "Generate SQL to find top 10 active users combining posts and comments."
--   "Find trending hashtags used in more than 20 posts."
-- ==============================================================




-- ==============================================================
-- Q1. Most Active Users (Posts + Comments)
-- ==============================================================
-- Objective : Find top 10 users based on combined number of posts and comments.
-- Example GenAI Prompt :
--   "Write SQL to find top 10 active users combining posts and comments count."
-- Write your query below 👇
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    u.user_id,
    u.username,
    COALESCE(p.post_count,0) AS total_posts,
    COALESCE(c.comment_count,0) AS total_comments,
    COALESCE(p.post_count,0) + COALESCE(c.comment_count,0) AS total_activity
FROM users u
LEFT JOIN (
    SELECT user_id, COUNT(*) AS post_count
    FROM posts
    GROUP BY user_id
) p ON u.user_id = p.user_id
LEFT JOIN (
    SELECT user_id, COUNT(*) AS comment_count
    FROM comments
    GROUP BY user_id
) c ON u.user_id = c.user_id
ORDER BY total_activity DESC
LIMIT 10;

-- Solution Summary -- 


-- ==============================================================
-- Q2. Most Liked Posts and Creators
-- ==============================================================
-- Objective : Identify posts with maximum likes along with their creator.
-- Example GenAI Prompt :
--   "Show top 10 posts with most likes and username."
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    p.post_id,
    u.username,
    p.content,
    COUNT(l.like_id) AS total_likes
FROM posts p
JOIN users u
    ON p.user_id = u.user_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
GROUP BY p.post_id, u.username, p.content
ORDER BY total_likes DESC
LIMIT 10;

-- Solution Summary -- 


-- ==============================================================
-- Q3. Top Countries by Average Engagement
-- ==============================================================
-- Objective : Find countries with the highest average likes per post.
-- Example GenAI Prompt :
--   "Which countries have highest average likes per post?"
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    u.country,
    ROUND(AVG(post_likes.total_likes),2) AS avg_likes_per_post
FROM (
    SELECT
        p.post_id,
        p.user_id,
        COUNT(l.like_id) AS total_likes
    FROM posts p
    LEFT JOIN likes l
        ON p.post_id = l.post_id
    GROUP BY p.post_id, p.user_id
) post_likes
JOIN users u
    ON post_likes.user_id = u.user_id
GROUP BY u.country
ORDER BY avg_likes_per_post DESC;

-- Solution Summary -- 


-- ==============================================================
-- Q4. Trending Hashtags (Used in >20 Posts)
-- ==============================================================
-- Objective : Find hashtags that appear in more than 20 posts.
-- Example GenAI Prompt :
--   "Find hashtags used in more than 20 posts."
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    h.tag_name,
    COUNT(ph.post_id) AS total_posts
FROM hashtags h
JOIN post_hashtags ph
    ON h.hashtag_id = ph.hashtag_id
GROUP BY h.hashtag_id, h.tag_name
HAVING COUNT(ph.post_id) > 20
ORDER BY total_posts DESC;

-- Solution Summary -- 


-- ==============================================================
-- Q5. Top Influencers (Users with Most Followers)
-- ==============================================================
-- Objective : List users with the highest follower count.
-- Example GenAI Prompt :
--   "Find users with maximum followers."
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    u.user_id,
    u.username,
    COUNT(f.follower_user_id) AS follower_count
FROM users u
LEFT JOIN followers f
    ON u.user_id = f.user_id
GROUP BY u.user_id, u.username
ORDER BY follower_count DESC
LIMIT 10;

-- Solution Summary -- 


-- ==============================================================
-- Q6. Followers Who Never Interacted
-- ==============================================================
-- Objective : Identify users who follow others but have never liked or commented.
-- Example GenAI Prompt :
--   "Show users who follow others but never interacted."
-- --------------------------------------------------------------
-- Your Code ...

SELECT DISTINCT
    u.user_id,
    u.username
FROM users u
JOIN followers f
    ON u.user_id = f.follower_user_id
LEFT JOIN likes l
    ON u.user_id = l.user_id
LEFT JOIN comments c
    ON u.user_id = c.user_id
WHERE l.user_id IS NULL
  AND c.user_id IS NULL;

-- Solution Summary -- 


-- ==============================================================
-- Q7. Hashtags with Highest Engagement
-- ==============================================================
-- Objective : Calculate total engagement (likes + comments) for each hashtag.
-- Example GenAI Prompt :
--   "Calculate engagement score per hashtag."
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    h.tag_name,
    COUNT(DISTINCT l.like_id) +
    COUNT(DISTINCT c.comment_id) AS total_engagement
FROM hashtags h
JOIN post_hashtags ph
    ON h.hashtag_id = ph.hashtag_id
JOIN posts p
    ON ph.post_id = p.post_id
LEFT JOIN likes l
    ON p.post_id = l.post_id
LEFT JOIN comments c
    ON p.post_id = c.post_id
GROUP BY h.hashtag_id, h.tag_name
ORDER BY total_engagement DESC;

-- Solution Summary -- 


-- ==============================================================
-- Q8. Busiest Posting Hours or Days
-- ==============================================================
-- Objective : Find which hour/day sees most posting activity.
-- Example GenAI Prompt :
--   "Write SQL to show which hour or weekday sees most posts."
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    DAYNAME(created_at) AS weekday,
    COUNT(*) AS total_posts
FROM posts
GROUP BY weekday
ORDER BY total_posts DESC;

-- Solution Summary -- 


-- ==============================================================
-- Q9. Inactive Users
-- ==============================================================
-- Objective : Find users who have never posted, liked, or commented.
-- Example GenAI Prompt :
--   "Find users who have never posted, liked, or commented."
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    u.user_id,
    u.username
FROM users u
LEFT JOIN posts p
    ON u.user_id = p.user_id
LEFT JOIN likes l
    ON u.user_id = l.user_id
LEFT JOIN comments c
    ON u.user_id = c.user_id
WHERE p.user_id IS NULL
  AND l.user_id IS NULL
  AND c.user_id IS NULL;

-- Solution Summary -- 


-- ==============================================================
-- Q10. Top Countries with Most Influencers
-- ==============================================================
-- Objective : Identify countries with the highest number of influencers.
-- Example GenAI Prompt :
--   "Generate SQL to find countries that have the most followed users."
-- --------------------------------------------------------------
-- Your Code ...

SELECT
    country,
    COUNT(*) AS influencer_count
FROM (
    SELECT
        u.user_id,
        u.country,
        COUNT(f.follower_user_id) AS followers
    FROM users u
    LEFT JOIN followers f
        ON u.user_id = f.user_id
    GROUP BY u.user_id, u.country
    HAVING COUNT(f.follower_user_id) >= 10
) influencers
GROUP BY country
ORDER BY influencer_count DESC;

-- Solution Summary -- 
###Insight 1: Day with the Highest Number of Accidents
##The analysis of accident frequency by day of the week shows that Friday recorded the highest number of accidents,This suggests that increased traffic volume, end-of-week travel, and higher road congestion may contribute to a greater likelihood of accidents on this day. Road safety campaigns and traffic monitoring should be strengthened during peak days.
##Insight 2: Age Group Most Involved in Accidents
##The 18–30 years age group was involved in the largest number of accidents. This indicates that younger drivers are more frequently exposed to accident risks, possibly due to limited driving experience, higher mobility, and risk-taking behavior. Driver awareness and training programs targeting young drivers could help reduce accident rates.
##Insight 3: Most Common Cause of Accidents
##The most frequently reported cause of accidents was No Distancing, which refers to drivers failing to maintain a safe distance from other vehicles. This finding highlights the importance of defensive driving practices and stricter enforcement of traffic regulations regarding safe following distances.
##Insight 4: Weather Condition Associated with Most Accidents
##Most accidents occurred under Normal weather conditions, while rainy weather accounted for the second-highest number of accidents. This suggests that human factors such as careless driving, speeding, and failure to follow traffic rules may have a greater impact on accident occurrence than weather conditions alone.
##Insight 5: Most Frequent Accident Severity Level
##The majority of accidents resulted in Slight Injuries, followed by Serious Injuries, while Fatal Injuries were comparatively fewer. This indicates that although accidents are common, most do not result in loss of life. However, the significant number of serious injuries emphasizes the need for continued road safety improvements.
##Overall Insight
##The analysis reveals that driver behavior is the primary contributor to road accidents. Young drivers, inadequate vehicle distancing, and increased traffic activity on Fridays were identified as key factors associated with accident occurrence. Strengthening driver education, enforcing traffic regulations, and promoting road safety awareness can significantly reduce accident frequency and severity.

-- ==============================================================
-- BONUS CHALLENGES
-- ==============================================================
-- 1. Engagement rate = (likes + comments) / posts
-- 2. Mutual followers
-- 3. Most used hashtags by top 5 influencers
-- 4. Country-wise engagement leaderboard
-- --------------------------------------------------------------

-- ==============================================================
-- REFLECTION
-- ==============================================================
-- 1. How did GenAI assist you in solving these queries?
-- 2. What optimization tips did you learn?
-- 3. What business insights stood out to you?
-- ==============================================================
