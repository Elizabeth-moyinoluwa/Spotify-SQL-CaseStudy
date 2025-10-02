# Project :Spotify Portfolio Analysis
#Theme: The Evolution of Music & hidden gems
#Author: Omotoso Elizabeth Moyinoluwa
#Date: 27th September, 2025.

#Are songs getting shorter overtime?
SELECT release_year,
	   ROUND(AVG(duration_min),0) AS duration
FROM spotify_new
WHERE release_year IS NOT NULL
GROUP BY release_year
ORDER BY release_year;

#Which years saw the highest number of releases?
SELECT release_year,
       COUNT(*) AS total_songs
FROM spotify_new
WHERE release_year IS NOT NULL 
GROUP BY release_year
ORDER BY total_songs DESC
LIMIT 10;

#Which genres rose and fell in popularity across decades
SELECT playlist_genre,
       release_year, 
       ROUND(AVG(track_popularity),2) AS avg_popularity
FROM spotify_new
GROUP BY playlist_genre, release_year
ORDER BY release_year,  avg_popularity DESC;

#The hidden gems (songs that are more popular than their genre average)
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

#Which artists consistently outperform their genre peers
WITH genre_avg_performance AS (
           SELECT 
			     playlist_genre,
				 ROUND(AVG(track_popularity),2) AS avg_genre_popularity
		   FROM spotify_new
		   GROUP BY playlist_genre
), 
artist_avg_performance AS  (
			SELECT 
                   track_artist, 
			       playlist_genre,
			       ROUND(AVG(track_popularity), 0) AS avg_artist_popularity
			FROM spotify_new
			GROUP BY track_artist, playlist_genre
)
SELECT a.track_artist,
        a.playlist_genre,
        a.avg_artist_popularity,
        g.avg_genre_popularity
FROM artist_avg_performance a
JOIN genre_avg_performance g 
     ON a.playlist_genre = g.playlist_genre
WHERE a.avg_artist_popularity > g.avg_genre_popularity
ORDER BY a.avg_artist_popularity DESC;

SELECT VERSION();










