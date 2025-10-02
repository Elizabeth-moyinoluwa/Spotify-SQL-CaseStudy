####Exploratory Data Analysis
#Count how many unique artists, albums, and track exist
SELECT 
      COUNT(DISTINCT track_artist) AS unique_artist,
      COUNT(DISTINCT track_album_name) AS unique_album,
      COUNT(DISTINCT track_name) AS unique_track
FROM spotify_new;

#Distributions of songs by release year
SELECT track_album_release_date, 
       COUNT(*) AS song_count
FROM spotify_new
GROUP BY track_album_release_date
ORDER BY track_album_release_date;

#playlist/genre that has the most song
SELECT playlist_genre, 
       COUNT(track_name) AS total_song
FROM spotify_new
GROUP BY playlist_genre
ORDER BY total_song DESC;

SELECT playlist_subgenre,
       COUNT(track_name) AS total_song
FROM spotify_new
GROUP BY playlist_subgenre
ORDER BY total_song DESC;

#Top 10 most popular song
SELECT track_name,track_artist, track_popularity
FROM spotify_new
ORDER BY track_popularity DESC
LIMIT 10;

#Top 10 artists with the highest average popularity 
SELECT track_artist, 
       AVG(track_popularity) AS average_popularity
FROM spotify_new
GROUP BY track_artist
ORDER BY AVG(track_popularity)  DESC
LIMIT 10;

#Songs that are above their artist average popularity
#Using correlated subquery
SELECT s.track_name, s.track_artist, s.track_popularity
FROM spotify_new s
WHERE s.track_popularity > 
                         (SELECT AVG(s2.track_popularity) AS avg_popularity
						   FROM spotify_new s2
                           WHERE s2.track_artist = s.track_artist
)
ORDER BY s.track_artist, s.track_popularity DESC;
                           
#Using CTE
WITH artist_average_popularity AS
                                 (SELECT track_artist,
                                         AVG(track_popularity) AS avg_popularity
								  FROM spotify_new
                                  GROUP BY track_artist
)
SELECT s.track_name,
       s.track_artist,
       s.track_popularity,
       a.avg_popularity
FROM spotify_new s
JOIN artist_average_popularity a 
    ON s.track_artist = a.track_artist
WHERE s.track_popularity > a.avg_popularity
ORDER BY s.track_artist, s.track_popularity DESC;

                                         
                                 
#Find albums with the most songs
SELECT track_album_name, 
       track_artist,
       COUNT(track_name) AS song_count
FROM spotify_new
GROUP BY track_album_name, track_artist
ORDER BY song_count DESC;

#Find the longest average duration by artist
SELECT track_artist,  track_name,
       ROUND(AVG(duration_min),1) AS duration
FROM spotify_new
GROUP BY track_artist, track_name
ORDER BY AVG(duration_min) DESC
LIMIT 10;


#Yearly trends in average song duration
SELECT release_year,
	   ROUND(AVG(duration_min),0) AS duration
FROM spotify_new
WHERE release_year IS NOT NULL
GROUP BY release_year
ORDER BY release_year;


#Which genre has the longest track length
SELECT playlist_genre, 
       ROUND(MAX(duration_min),1) AS long_duration
FROM spotify_new
GROUP BY playlist_genre
ORDER BY long_duration DESC;
        
#Which playlist has the highest average popularity
SELECT playlist_genre, 
       ROUND(AVG(track_popularity),2) AS avg_popularity
FROM spotify_new
GROUP BY playlist_genre
ORDER BY avg_popularity DESC;

#Identify songs with high popularity but in low popularity genres(Hidden gems)
WITH genre_popularity AS
                           (SELECT playlist_genre,
                                   AVG(track_popularity) AS avg_genre_popularity
							FROM spotify_new 
                            GROUP BY playlist_genre
)

SELECT s.track_name, 
       s.track_artist,
       s.playlist_genre,
       s.track_popularity,
       g.avg_genre_popularity
FROM spotify_new s
JOIN genre_popularity g
     ON s.playlist_genre = g.playlist_genre
WHERE s.track_popularity > g.avg_genre_popularity 
ORDER BY s.track_popularity DESC;