CREATE DATABASE spotify_db;
USE spotify_db;
SHOW TABLES IN spotify_db;

#Writing our first query
SELECT *
FROM high_popularity_spotify_data
LIMIT 5;

DESCRIBE high_popularity_spotify_data;
DESCRIBE low_popularity_spotify_data;

SELECT *
FROM low_popularity_spotify_data
LIMIT 5;

#Our datset is a mess right now. let us start with the basic cleaning
#The positions of the columns are different in the two tables, so let us start with corrrecting that
#Let us create a clean new table
CREATE TABLE spotify_tracks_clean AS 
SELECT id, `type`, track_id, duration_ms, track_artist, track_name, track_album_name, 
	   track_album_id, track_album_release_date, track_popularity, track_href,
	   playlist_id, playlist_name, playlist_genre, playlist_subgenre, `key`,
	   loudness, liveness, energy, tempo, danceability, valence, time_signature,
       speechiness, uri, analysis_url, instrumentalness, `mode`,  acousticness  
FROM high_popularity_spotify_data
WHERE 1 =0; #This create an empty table with structures only

#Then we insert from high_popularity_spotify_data
INSERT INTO spotify_tracks_clean
(id, `type`, track_id, duration_ms, track_artist, track_name, track_album_name, 
	   track_album_id, track_album_release_date, track_popularity, track_href,
	   playlist_id, playlist_name, playlist_genre, playlist_subgenre, `key`,
	   loudness, liveness, energy, tempo, danceability, valence, time_signature,
       speechiness, uri, analysis_url, instrumentalness, `mode`,  acousticness)
SELECT id, `type`, track_id, duration_ms, track_artist, track_name, track_album_name, 
	   track_album_id, track_album_release_date, track_popularity, track_href,
	   playlist_id, playlist_name, playlist_genre, playlist_subgenre, `key`,
	   loudness, liveness, energy, tempo, danceability, valence, time_signature,
       speechiness, uri, analysis_url, instrumentalness, `mode`,  acousticness
FROM high_popularity_spotify_data;

# We then insert same thing  into low_popularity_spotify_data even if the column order is originally different
INSERT INTO spotify_tracks_clean
(id, `type`, track_id, duration_ms, track_artist, track_name, track_album_name, 
	   track_album_id, track_album_release_date, track_popularity, track_href,
	   playlist_id, playlist_name, playlist_genre, playlist_subgenre, `key`,
	   loudness, liveness, energy, tempo, danceability, valence, time_signature,
       speechiness, uri, analysis_url, instrumentalness, `mode`,  acousticness)
SELECT id, `type`, track_id, duration_ms, track_artist, track_name, track_album_name, 
	   track_album_id, track_album_release_date, track_popularity, track_href,
	   playlist_id, playlist_name, playlist_genre, playlist_subgenre, `key`,
	   loudness, liveness, energy, tempo, danceability, valence, time_signature,
       speechiness, uri, analysis_url, instrumentalness, `mode`,  acousticness
FROM low_popularity_spotify_data;


#Now thaat our two tables is now in acleaned new one, let us explore our  datasets and check out what we have
#Selectng all coolumns
SELECT  * 
FROM spotify_tracks_clean 
LIMIT 10;
#this see everything but with the limit, help to return selected numbers of rows you have requested

#Selecting specific columns
SELECT track_artist, track_name, track_album_name, track_album_release_date, track_popularity
FROM spotify_tracks_clean
LIMIT  10;
#This helps you focus on the information or columns you  need

#Let us select unique/ distinct values
SELECT DISTINCT track_artist
FROM spotify_tracks_clean
LIMIT 10;
#This heps to avoid duplicate

#Combining columns(Concatenation)
# We can use either CONCAT()  This doesnt ignore null values and will give errors when there is a null value in the data OR 
#CONCAT_WS() This ignores NULL values automatically and just return the other colums so itis best used for report
SELECT CONCAT_WS(' - ', track_artist, playlist_genre) AS track_artist_and_genre
FROM spotify_tracks_clean
LIMIT 10;

#Aggregation Functions. These functions helps us to summarise data. they include
#COUNT()
SELECT COUNT(*) AS total_tracks
FROM spotify_tracks_clean;
#SUM(), MIN(), MAX(), AVG()
SELECT MIN(duration_ms) AS shortest, 
       MAX(duration_ms) AS longest,
       SUM(duration_ms) AS all_duration_ms,
	   AVG(danceability) AS avg_danceability
FROM spotify_tracks_clean;

#GROUP BY is used to split data into group before aggregating
SELECT track_artist, COUNT(*)  AS track_count
FROM spotify_tracks_clean
GROUP BY track_artist;

#WHERE filters individual rows
#HAVING filters group after aggregation
SELECT track_artist, COUNT(*)  AS track_count
FROM spotify_tracks_clean
GROUP BY track_artist
HAVING COUNT(*) > 2;

SELECT track_name, track_artist, track_album_release_date
FROM spotify_tracks_clean
WHERE track_album_release_date >= '2021-01-01'
;

SELECT DISTINCT `type`, track_album_name, track_artist, track_popularity
FROM spotify_tracks_clean
WHERE track_popularity >70;


SELECT track_artist, track_name, track_album_name, SUM(duration_ms) AS  total_duration_ms
FROM spotify_tracks_clean
GROUP BY track_artist, track_name, track_album_name
HAVING  SUM(duration_ms) > 500000; 




#JOINS
#Let us create a unique list of all artist
CREATE TABLE artists AS
SELECT DISTINCT track_artist AS artist_name
FROM spotify_tracks_clean;

SELECT * 
FROM artists;

# Let us create a track table  to link the song to the artist
CREATE TABLE tracks AS
SELECT track_name, track_artist, track_album_name, duration_ms
FROM spotify_tracks_clean;

SELECT * 
FROM tracks;


#Now, let us practice our joins
#INNER JOIN
SELECT a.artist_name, t.track_name, t.track_album_name, t.duration_ms
FROM artists a 
INNER JOIN tracks t 
         ON a.artist_name =  t.track_artist;
         

#LEFT JOIN
SELECT a.artist_name, t.track_name
FROM artists a
LEFT JOIN tracks t
        ON a.artist_name = t.track_artist;

#More practive on inner join anf left join
SELECT a.artist_name, t.track_album_name, t.duration_ms
FROM artists a
INNER JOIN tracks t 
        ON a.artist_name = t.track_album_name;

SELECT a.artist_name, t.track_album_name, t.duration_ms
FROM artists a
LEFT JOIN tracks t 
        ON a.artist_name = t.track_album_name;

SELECT t.track_name, a.artist_name
FROM tracks t
LEFT JOIN artists a
       ON t.track_artist = a.artist_name
       ;
#List each tracks with his artist name
SELECT t.track_name, t.track_artist, t.track_album_name, a.artist_name
FROM tracks t
INNER JOIN artists a
          ON t.track_artist = a.artist_name;
          
#Find tracks that doesnt have a matching artist in the artist table
SELECT t.track_name, t.track_artist, a.artist_name
FROM tracks t
LEFT JOIN artists a 
        ON t.track_artist = a.artist_name
WHERE a.artist_name IS NULL;

#Count how mant tracks each artist has
SELECT t.track_artist, a.artist_name, COUNT(t.track_name) AS total_track
FROM artists a 
INNER JOIN tracks t
          ON a.artist_name = t.track_artist
GROUP BY a.artist_name
ORDER BY total_track DESC;

#Find artists who have more than 3 tracks
SELECT a.artist_name, t.track_artist, COUNT(t.track_name) AS total_tracks
FROM tracks t 
INNER JOIN artists a 
         ON t.track_artist = a.artist_name
GROUP BY t.track_artist
HAVING  total_tracks > 3;

#Find the average track duration per artist but only for artists with at least 3 songs
SELECT a.artist_name, t.track_artist, 
       AVG(t.duration_ms) /60000 AS avg_duration_minutes
FROM artists a
INNER JOIN tracks t
        ON a.artist_name = t.track_artist
GROUP BY a.artist_name
HAVING COUNT(t.track_name) >=3
ORDER BY avg_duration_minutes DESC;



#Find the longest track for earh artists
SELECT a.artist_name, MAX(t.duration_ms)/60000 AS longest_duration_minutes
FROM artists a 
INNER JOIN tracks t
        ON a.artist_name = t.track_artist
GROUP BY a.artist_name
ORDER BY longest_duration_minutes DESC;

#Find the shortest track for each artist
SELECT a.artist_name, MIN(t.duration_ms)/60000 AS shortest_track_duration
FROM artists a 
INNER JOIN tracks t
          ON a.artist_name = t.track_artist
GROUP BY a.artist_name
ORDER BY shortest_track_duration;



#More pratice
#List all the tracks with their artist name
SELECT t.track_name, a.artist_name
FROM tracks t 
INNER JOIN artists a
        ON t.track_artist = a.artist_name;

#Show all tracks that do not have a matching artist in the artists table
SELECT t.track_name, a.artist_name
FROM tracks t
LEFT JOIN artists a 
        ON t.track_artist = a.artist_name
WHERE a.artist_name IS NULL;

#COUNT HOW MANY TRACKS EACH ARTIST  HAS
SELECT  a.artist_name, COUNT(t.track_name) AS total_track
FROM artists a 
INNER JOIN tracks t
        ON a.artist_name = t.track_artist
GROUP BY a.artist_name
ORDER BY total_track DESC;

#Find all the artist who have more than 3 tracks
SELECT a.artist_name, COUNT(t.track_name) AS total_tracks
FROM artists a 
INNER JOIN tracks t 
        ON a.artist_name = t.track_artist
GROUP BY a.artist_name
HAVING total_tracks >3;

#Get the average track duration(in minutes) for each artists
SELECT a.artist_name, AVG(duration_ms)/60000 AS avg_track_duration
FROM artists a 
INNER JOIN tracks t
		ON a.artist_name = t.track_artist
GROUP BY a.artist_name
ORDER BY avg_track_duration DESC;


#Find artist who have at least 3 tracks and order them by average duration(highest first)
SELECT a.artist_name, COUNT(t.track_name) AS total_tracks, AVG(t.duration_ms)/60000 AS  avg_duration
FROM artists a 
INNER JOIN tracks t 
        ON a.artist_name = t.track_artist
GROUP BY a.artist_name
HAVING total_tracks >=3
ORDER BY avg_duration DESC;

#For each artist, find their longest track
SELECT a.artist_name, MAX(t.duration_ms) AS long_track
FROM artists a 
INNER JOIN tracks t 
          ON a.artist_name =  t.track_artist
GROUP BY a.artist_name
ORDER BY long_track DESC;

#Find all tracks that belong to albums containing the word "live"
SELECT a.artist_name, t.track_album_name, t.track_name
FROM tracks t
INNER JOIN artists a
          ON t.track_artist = a.artist_name
WHERE t.track_album_name LIKE '%Live%'; 



#List the top 5 artists with the most tracks
SELECT  a.artist_name, COUNT(t.track_name) AS total_track
FROM artists a
INNER JOIN tracks t  
        ON a.artist_name = t.track_artist
GROUP BY a.artist_name
ORDER BY total_track DESC
LIMIT 5;

#list all artists even if they do not have tracks. for this we wre using tthe rigt joins
SELECT a.artist_name, t.track_name
FROM tracks t
RIGHT JOIN artists a 
         ON t.track_artist = a.artist_name;
         
#List all tracks and artists even if they are unnmarched( we would be using union to do this because mysql doesnt support fullouter join)
SELECT a.artist_name, t.track_name
FROM tracks t
LEFT JOIN artists a
	ON t.track_artist = a.artist_name
UNION
SELECT a.artist_name, t.track_name
FROM tracks t 
RIGHT JOIN artists a 
         ON a.artist_name = t.track_artist;
         
#Find all artists who dont have tracks and all tracks who dont have artists
SELECT COALESCE(a.artist_name, t.track_artist) AS artist,
        t.track_name
FROM artists a 
LEFT JOIN tracks t
         ON a.artist_name = t.track_artist
WHERE a.artist_name IS NULL  #artists with no tracks
UNION
SELECT COALESCE(a.artist_name, t.track_artist) AS artist,
       t.track_name
FROM artists a 
RIGHT JOIN tracks t 
        ON a.artist_name = t.track_artist
WHERE t.track_name IS NULL;  #tracks with no artists


#Show all artists with their track counts but  also include artists with zero tracks and tracks without valid artists
SELECT COALESCE(a.artist_name, t.track_artist) AS artist,
	           COUNT(t.track_name) AS track_count
FROM artists a 
LEFT JOIN tracks t 
        ON a.artist_name = t.track_artist
GROUP BY a.artist_name
UNION 
SELECT COALESCE(a.artist_name, t.track_artist) AS artist,
               COUNT(t.track_name) AS track_count
FROM tracks t  
LEFT JOIN artists a 
        ON a.artist_name = t.track_artist
WHERE a.artist_name IS NULL
GROUP BY t.track_artist;

#Get a list of all unique artist names coming from both tables(artists and tracks) even if they dont appear in one of them
SELECT DISTINCT a.artist_name, t.track_name
FROM artists a 
LEFT JOIN tracks t 
        ON a.artist_name = t.track_artist
UNION 
SELECT DISTINCT a.artist_name, t.track_name
FROM artists a 
LEFT JOIN tracks t 
        ON a.artist_name = t.track_artist;
        
SELECT artist_name
FROM artists

UNION 
SELECT track_artist AS artist_name
FROM tracks;
      
#Find tracks that are longer than the average track duration of their artist
SELECT a.artist_name, t.track_name, t.duration_ms
FROM tracks t
INNER JOIN artists a
         ON a.artist_name = t.track_artist
WHERE t.duration_ms > (
      SELECT AVG(t2.duration_ms)
      FROM tracks t2
      WHERE t2.track_artist = t.track_artist
);
          
#SUBQUERIES
#Subquery in WHERE (filter with an aggregate)
#Find tracks longer than the averaage track duration
SELECT track_name, duration_ms
FROM tracks 
WHERE duration_ms > (
      SELECT AVG(duration_ms)
      FROM tracks
      );

#Subquery in WHERE with correlation(row by row check)
#Find tracks that are longer than their artist average durattion
SELECT t.track_name, t.track_artist, t.duration_ms
FROM tracks t 
WHERE t.duration_ms > (
      SELECT AVG(t.duration_ms)
      FROM tracks t2
      WHERE t2.track_artist = t.track_artist
);

#Subquery in FROM (inline view/ derived table)
#The subquery creates a temporary table  then the outer query filters it
#Find the average duration per artist, then show only artists above three minutes
SELECT sub.track_artist, sub.avg_duration
FROM (
     SELECT track_artist, AVG(duration_ms)/60000 AS avg_duration
     FROM tracks
     GROUP BY track_artist
     
) sub
WHERE sub.avg_duration > 3;

#Subquery in SELECT (extra column)
#Show each track with its artist's average duration
SELECT t.track_name, 
	   t.track_artist,
       t.duration_ms,
       (SELECT AVG(t2.duration_ms)
       FROM tracks t2
       WHERE t2.track_artist = t.track_artist)  AS artist_avg
FROM tracks t;

#Subquery with  IN
#Find all tracks that belong to artists who have more than 1 track in their database
SELECT track_name, track_artist
FROM tracks
WHERE track_artist IN (
      SELECT track_artist 
      FROM tracks
      GROUP BY track_artist
      HAVING COUNT(*) >1
);

#Practice question with subqueries
#Find all tracks that are shorter than the average track duration
SELECT track_name, duration_ms
FROM tracks
WHERE duration_ms <
      (SELECT AVG(duration_ms)
       FROM tracks
);

#Show each artist and their average track duration
SELECT sub.track_artist, sub.avg_duration_ms
FROM (
	  SELECT track_artist, AVG(duration_ms) AS avg_duration_ms 
      FROM tracks
      GROUP BY track_artist
      ) sub;
      
#Show each tracks with the total number of songs by the same artist
SELECT t.track_artist, t.track_name, 
       (SELECT COUNT(t2.track_name)
        FROM tracks t2
        WHERE t2.track_artist = t.track_artist)  AS track_count
FROM tracks t;

#Find all artists who have exactly 1 track in the dataset
SELECT track_artist, track_name
FROM tracks
WHERE track_artist IN 
                  (SELECT track_artist
                   FROM tracks
                   GROUP BY track_artist
                   HAVING COUNT(*) = 1
                   
);

#Find the longest tracks in the whole dataset
SELECT track_name, duration_ms
FROM tracks
WHERE duration_ms =
     (SELECT MAX(duration_ms)
      FROM tracks
);

#More Busness quewstions to answer
#Find the top three artists with tthe hiighest number of tracks in the dataset
SELECT track_artist, COUNT(track_name) AS total_count
FROM tracks
GROUP BY track_artist
ORDER BY total_count DESC
LIMIT 3;

#using a sub query
SELECT *
FROM (
      SELECT track_artist, COUNT(*) AS total_tracks
             FROM tracks
             GROUP BY track_artist
)sub
ORDER BY total_tracks DESC
LIMIT 3;

#Show all tracks that are longer than the average duration of all tracks
SELECT 	track_name, duration_ms
FROM tracks
WHERE duration_ms > (
        SELECT AVG(duration_ms) AS avg_duration
		FROM tracks)
;

#For each artist, show their average song duration alongside the overall average duration
SELECT t.track_artist, AVG(t.duration_ms) AS artist_avg,
      (SELECT AVG(t2.duration_ms) 
		FROM tracks t2) AS overall_avg
FROM tracks t 
GROUP BY track_artist
;
			
#Find all artists who have only one track in the dataset
SELECT track_artist
FROM tracks
WHERE  track_artist IN 
       (SELECT track_artist
        FROM tracks
        GROUP BY track_artist
        HAVING COUNT(*) =1
);

#For each artist, show their longest track
SELECT t.track_artist, t.track_name, t.duration_ms
FROM tracks t
JOIN (SELECT track_artist, 
             MAX(duration_ms) AS long_track
	         FROM tracks
             GROUP BY track_artist
)sub
ON t.track_artist = sub.track_artist
AND t.duration_ms = sub.long_track
;
      
#Find all artists who have more tracks than the average number of tracks per artist
SELECT track_artist, COUNT(track_name) AS track_count
FROM tracks
GROUP BY track_artist
HAVING track_count > (
       SELECT AVG(track_count) 
       FROM (
             SELECT COUNT(*) AS track_count
             FROM tracks 
             GROUP BY track_artist
		) sub
);
	
#Find all tracks that are longer than the average traack duration of their  artist songs
SELECT t.track_artist, t.track_name, t.duration_ms
FROM tracks t 
WHERE t.duration_ms>=(
      SELECT AVG(t.duration_ms) AS avg_track_duration
      FROM tracks t2
      WHERE  t2.track_artist = t.track_artist
);
#Find the shortest track for each artist
SELECT t.track_artist, t.track_name, t.duration_ms                 
FROM tracks t
JOIN  (SELECT track_artist,
			  MIN(duration_ms) AS short_track
		      FROM tracks 
              GROUP BY track_artist) sub
ON t.track_artist = sub.track_artist
AND t.duration_ms = sub.short_track
;
 
#Find  all artists who have at least one track longer than the average track duration accross all tracks
SELECT t.track_artist
FROM tracks t 
GROUP BY t.track_artist
HAVING MAX(t.duration_ms) >
      (SELECT AVG(duration_ms)
       FROM tracks 
);
SELECT t.track_artist, t.track_name, t.duration_ms
FROM tracks t 
WHERE t.duration_ms > (
                        SELECT AVG(duration_ms) AS avg_track
                        FROM tracks
);

#Find the tracks with the highest duration for each artist
SELECT t.track_artist, t.track_name, t.duration_ms
FROM  tracks t 
WHERE t.duration_ms = (
      SELECT MAX(t2.duration_ms) 
      FROM tracks t2
      WHERE t2.track_artist = t.track_artist
);

#CASE STATEMENT
#Basic Case structues
#Categorise tracks based on popularity(labelling rows)
SELECT *
FROM spotify_tracks_clean;

SELECT track_name, 
       track_popularity,
       CASE 
          WHEN track_popularity >= 80 THEN 'Hit'
          WHEN track_popularity BETWEEN 50 AND 79 THEN 'Moderate'
          ELSE 'Low'
	   END AS popularity_category
FROM spotify_tracks_clean;

#Classift tracks by duration
SELECT 
      track_name, 
      duration_ms/60000 AS minute_duration,
      CASE
          WHEN duration_ms < 180000 THEN 'Short'
          WHEN duration_ms BETWEEN 180000 AND 300000 THEN 'Medium'
          ELSE 'Long'
	  END AS Length_category
FROM spotify_tracks_clean;

#CASE inside Aggregation
#Count how many tracks fall into each popularity bucket
SELECT 
     CASE 
         WHEN track_popularity >=80 THEN 'Hit'
         WHEN track_popularity BETWEEN 50 AND 79 THEN 'Moderate'
         ELSE 'LOW'
	 END AS popularity_category,
     COUNT(*) AS track_count
FROM spotify_tracks_clean
GROUP BY popularity_category;

#Categorise artists based on their total number of tracks
SELECT 
      track_artist,
      COUNT(*) as total_tracks,
      CASE 
          WHEN COUNT(*) BETWEEN 1 AND 3 THEN 'low output'
          WHEN COUNT(*) BETWEEN 4 AND 6 THEN 'Medium output'
          WHEN COUNT(*) >=7 THEN 'High output'
	  END AS Artist_category
FROM spotify_tracks_clean
GROUP BY track_artist;

#Classify tracks by loudness
SELECT track_name, track_artist, loudness,
       CASE
            WHEN loudness <-10 THEN 'very quiet'
			WHEN loudness BETWEEN -10 AND -5 THEN 'moderate'
            ELSE 'loud'
       END AS loud_category
FROM spotify_tracks_clean;

#Classifying tracks according to their release year and popularity
SELECT track_name, track_album_name,
       track_album_release_date,
       CASE 
           WHEN track_album_release_date < '2010-01-01' AND track_popularity >70 THEN 'Old but Gold'
           WHEN track_album_release_date >= '2010-01-01' AND track_popularity >70 THEN 'Recent Hit'
           ELSE 'Other'
		END AS Recent_hit_category
FROM spotify_tracks_clean; 

#More CASE practice on our datasets
#Classify tracks by energy and danceqabiliity
SELECT track_name, energy, danceability,
      CASE 
          WHEN energy >=0.75 AND danceability >=0.75 THEN 'High Energy and Dance floor ready'
          WHEN energy BETWEEN 0.4 AND 0.69 AND danceability BETWEEN 0.4 AND 0.69  THEN 'Moderate Energy'
          ELSE 'Low Energy and Chill'
      END AS Energy_and_Danceability_Category
FROM spotify_tracks_clean
;
    
#Categorise artists by their average track popularity
SELECT track_artist, 
       CASE
           WHEN AVG(track_popularity) >=70 THEN 'Mainstream Artist'
           WHEN AVG(track_popularity) BETWEEN 40 AND 69 THEN 'Emerging Artist'
           ELSE 'Underground Artist'
	   END AS artist_category
FROM spotify_tracks_clean
GROUP BY track_artist;

#Classify album by release period
SELECT track_album_name, track_album_release_date, 
       CASE
           WHEN  track_album_release_date < 2000 THEN 'Classic'
           WHEN  track_album_release_date BETWEEN 2000 AND 2015 THEN 'Modern'
           WHEN track_album_release_date > 2015 THEN 'Contemporary'
           ELSE 'Others'
	   END AS album_release_category
FROM spotify_tracks_clean
;

#Advance CASE usage
#For each artist, classify output volume
SELECT track_artist, COUNT(track_name) AS total_tracks,
      CASE
          WHEN  COUNT(track_name) >=5 THEN 'Prolific Artist'
          WHEN  COUNT(track_name) BETWEEN 2  AND 4 THEN 'Active Artist'
          WHEN  COUNT(track_name) <=1 THEN 'Occasional Artist'
          ELSE 'Others'
	  END AS artist_category
FROM spotify_tracks_clean
GROUP BY track_artist;
      

# Window(Ranking)function
#First ranking functions
#Rank tracks inside each playlists by popularity
SELECT playlist_name,
       track_name,
       track_popularity,
       ROW_NUMBER() OVER (PARTITION BY playlist_name ORDER BY track_popularity DESC) AS row_num,
       RANK() OVER (PARTITION BY playlist_name ORDER BY track_popularity DESC) AS rank_num,
       DENSE_RANK() OVER (PARTITION BY playlist_name ORDER BY track_popularity DESC) AS dense_rank_num
FROM spotify_tracks_clean;

#Get top 3 tracks from each playlists
SELECT * 
FROM (
      SELECT 
            playlist_name,
            track_name,
            track_popularity,
            ROW_NUMBER() OVER (PARTITION BY playlist_name ORDER BY track_popularity DESC) AS row_num
	 FROM spotify_tracks_clean
)t
WHERE row_num <=3;

#List the most popular track in each playlist
SELECT playlist_name, 
       MAX(track_popularity) AS most_popular_track,
       ROW_NUMBER() OVER (PARTITION BY playlist_name ORDER BY MAX(track_popularity) DESC) AS row_num
FROM spotify_tracks_clean
GROUP BY playlist_name;

SELECT *
FROM 
    (SELECT 
           playlist_name,
           track_name,
           track_artist,
           track_popularity,
           ROW_NUMBER() OVER (PARTITION BY playlist_name ORDER BY track_popularity DESC) AS row_num
           FROM spotify_tracks_clean
      )t
WHERE row_num=1;


#Find if there are ties in the top 3 tracks for each playlist
SELECT *
FROM 
    (SELECT playlist_name, 
            track_name, 
            track_popularity, 
            RANK() OVER (PARTITION BY playlist_name ORDER BY track_popularity DESC) AS rank_num
	FROM spotify_tracks_clean
    )t
WHERE rank_num <=3;
#Yes multiple tracks share the same rank
           

#Check the top 5 tracks for each artist by popularity
SELECT *
FROM 
    (SELECT 
           track_artist,
           track_name,
           track_popularity,
           DENSE_RANK() OVER (PARTITION BY track_artist ORDER BY track_popularity DESC) AS dense_rank_num
	FROM spotify_tracks_clean
    ) t
WHERE dense_rank_num <=5
;

#Get the longest track per album
SELECT *
FROM 
    (SELECT 
          track_name,
          track_album_name,
          track_popularity,
          ROW_NUMBER() OVER (PARTITION BY track_album_name ORDER BY track_popularity DESC) AS row_num
	FROM spotify_tracks_clean
    )t
WHERE row_num =1
;

#Find the top 2 most danceable tracks in each playlist
SELECT *
FROM
     (SELECT
           playlist_name,
           track_name,
           danceability,
           RANK() OVER (PARTITION BY playlist_name ORDER BY danceability DESC) AS rank_num
	FROM spotify_tracks_clean
    )t
WHERE rank_num <=2
;

#Complex subqueries(EXISTS/NON EXISTS)
#Find playlists that have at least one highly popular track (popularity > 80)
SELECT DISTINCT p.playlist_id, p.playlist_name
FROM  spotify_tracks_clean p 
WHERE EXISTS (
              SELECT 1
              FROM spotify_tracks_clean s
              WHERE s.playlist_id =  p.playlist_id
               AND s.track_popularity > 80
);

#Find playlists with no tracks from 2020
SELECT DISTINCT p.playlist_id, p.playlist_name
FROM spotify_tracks_clean p 
WHERE NOT EXISTS (
                   SELECT 1
                   FROM spotify_tracks_clean s
                   WHERE s.playlist_id = p.playlist_id
                     AND s.track_album_release_date BETWEEN '2020-01-01' AND '2020-12-31'
);

#Correlated subqueries
#Find tracks more popular than the average popularity of their album
SELECT s.track_id, s.track_name, s.track_popularity, s.track_album_name
FROM spotify_tracks_clean s
WHERE s.track_popularity >(
                            SELECT AVG(s2.track_popularity)
                            FROM spotify_tracks_clean s2
                            WHERE s2.track_album_id = s.track_album_id
);

#Common Table Expression(CTE)
#Find the top 5 most popular songs
WITH song_popularity AS (
     SELECT 
          track_name,
          track_artist,
          track_popularity
	FROM spotify_tracks_clean
)
SELECT 
      track_name, 
      track_artist,
      track_popularity
FROM song_popularity
ORDER BY track_popularity DESC
LIMIT 5;

#Find artists with Average popularity above 80
WITH artist_popularity AS
                        (SELECT track_artist, 
                                AVG(track_popularity) AS avg_popularity 
						 FROM spotify_tracks_clean
                         GROUP BY track_artist
)
SELECT track_artist,
       avg_popularity 
FROM artist_popularity
WHERE avg_popularity  >80
ORDER BY avg_popularity DESC;

#Longest songs per album
WITH album_songs AS
                 (SELECT
                        track_album_name,
                        track_name,
                        duration_ms,
                        RANK() OVER (PARTITION BY track_album_name ORDER BY duration_ms DESC) AS song_rank
					FROM spotify_tracks_clean
)
SELECT 
      track_album_name,
      track_name, 
      duration_ms
FROM album_songs
WHERE song_rank =1;

#Songss released before 2010 but still popular
WITH old_but_gold AS 
                  (SELECT track_name,
                          track_artist,
                          track_album_release_date
                          track_popularity
				   FROM spotify_tracks_clean
                   WHERE track_album_release_date < '2010-01-01'
)
SELECT *
FROM old_but_gold
WHERE track_popularity >70
ORDER BY track_popularity DESC;

#Find the average duration of songs per artist
WITH song_duration AS
				     (SELECT 
                             track_artist,
                             AVG(duration_ms) AS avg_duration
					  FROM spotify_tracks_clean
                      GROUP BY track_artist
)
SELECT 
       track_artist,
       avg_duration
FROM song_duration
ORDER BY avg_duration DESC
LIMIT 1;

#Find the top 2 longest song per gennre
WITH genre_longest_song AS
                   (SELECT playlist_genre,
                           track_name, 
                           duration_ms,
                           RANK() OVER(PARTITION BY playlist_genre ORDER BY duration_ms DESC) AS song_rank
					FROM spotify_tracks_clean
)
SELECT *
FROM genre_longest_song
WHERE song_rank <=2
ORDER BY playlist_genre, song_rank;

#Count how may songs were realeased each year the with the year with the most songs
WITH yearly_song_released AS 
                           (SELECT 
                                   EXTRACT(YEAR FROM track_album_release_date) AS release_year,
                                   COUNT(track_name) AS track_count
							FROM spotify_tracks_clean
                            GROUP BY EXTRACT(YEAR FROM track_album_release_date)
)
SELECT *
FROM yearly_song_released
ORDER BY track_count DESC
LIMIT 5;

							
#Show album with more than 3 songs
WITH more_songs AS
                  (SELECT track_album_name,
						  COUNT(track_name) AS song_count
				   FROM spotify_tracks_clean
                   GROUP BY track_album_name
)
SELECT *
FROM more_songs 
WHERE song_count >=3
ORDER BY song_count DESC;

#Find all songs where popularity is higher than their artist average popularity
WITH artist_song_popularity AS
                       (SELECT track_artist, 
                               AVG(track_popularity) AS avg_popularity
						FROM spotify_tracks_clean
                        GROUP BY track_artist
)
SELECT s.track_name,
       s.track_artist,
       s.track_popularity,
       a.avg_popularity
FROM spotify_tracks_clean s
JOIN artist_song_popularity a 
    ON s.track_artist = a.track_artist
WHERE s.track_popularity >  a.avg_popularity
ORDER BY s.track_artist, s.track_popularity DESC;












SELECT *
FROM spotify_new;



#Case Formatting 
SELECT track_name, 
       LOWER(track_name) AS track_name_lower
FROM spotify_tracks_clean;

#Now let us add this column we have created into our datasets
ALTER TABLE spotify_tracks_clean ADD COLUMN 
