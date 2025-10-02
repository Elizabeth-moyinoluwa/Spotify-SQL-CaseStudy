#Cleaning our dataset
#Let us look for NULLs, duplicates, inconsistent text or weird values
#Removing duplicates
SELECT COUNT(*) 
FROM spotify_tracks_clean;

#Keep only unique track ID values which keeps the most popular record if a track appears more than once.
CREATE TABLE spotify_new AS 
SELECT * 
FROM (
      SELECT *, 
             ROW_NUMBER() OVER(PARTITION BY track_id ORDER BY track_popularity DESC) AS row_num
	  FROM spotify_tracks_clean
)t
WHERE row_num =1;

#Handling Missing Values
SELECT 
     COUNT(*) AS total_rows,
     SUM(CASE WHEN track_name IS NULL THEN 1 ELSE 0 END) AS missing_track_name,
     SUM(CASE WHEN track_artist IS NULL THEN 1 ELSE 0 END) AS missing_track_artist,
     SUM(CASE WHEN track_album_release_date IS NULL THEN 1 ELSE 0 END) AS missing_release_date,
     SUM(CASE WHEN track_popularity IS NULL THEN 1 ELSE 0 END) AS missing_popularity
FROM spotify_new;

DELETE FROM spotify_new
WHERE track_name IS NULL OR track_artist IS NULL
       AND track_album_id IS NOT NULL;

UPDATE spotify_new
SET track_album_release_date = '1900-01-01'
WHERE track_album_release_date IS NULL;

UPDATE spotify_new
SET track_popularity = 0
WHERE track_popularity IS NULL;

     
#Standadizing our data type
#Convert release date to DATE and extract year
SELECT DISTINCT track_album_release_date
FROM spotify_new
LIMIT 115;

#Let us temporary diable safe mode
SET SQL_SAFE_UPDATES =0;

UPDATE spotify_new
SET track_album_release_date = CONCAT(track_album_release_date, '-01-01')
WHERE track_album_release_date REGEXP '[0-9]{4}$';

#Let us enable it back
SET SQL_SAFE_UPDATES =1;

ALTER TABLE spotify_new
MODIFY  track_album_release_date DATE;

ALTER TABLE spotify_new
ADD COLUMN release_year INT;

UPDATE spotify_new
SET release_year  = YEAR(track_album_release_date);

# Convert duration to minute
ALTER TABLE spotify_new
ADD COLUMN duration_minutes DECIMAL(6, 2);

UPDATE spotify_new
set duration_min = duration_ms / 60000.0;

SHOW COLUMNS FROM spotify_new LIKE 'duration_min';
DESCRIBE spotify_new;


SELECT track_name, duration_ms, duration_min
FROM spotify_new
LIMIT 10;


#convert popularity to TINYINT
ALTER TABLE spotify_new
MODIFY COLUMN track_popularity TINYINT UNSIGNED;


#Convert audio features to decimal(0-1)
ALTER TABLE spotify_new
MODIFY COLUMN danceability DECIMAL(4,3),
MODIFY COLUMN energy DECIMAL(4,3),
MODIFY COLUMN valence DECIMAL(4,3),
MODIFY COLUMN speechiness DECIMAL(4,3),
MODIFY COLUMN acousticness DECIMAL(4,3),
MODIFY COLUMN instrumentalness DECIMAL(4,3),
MODIFY COLUMN liveness DECIMAL(4,3);

#Convert numeric music features
ALTER TABLE spotify_new
MODIFY COLUMN tempo DECIMAL(6,2),
MODIFY COLUMN loudness DECIMAL(6,2),
MODIFY COLUMN `key` TINYINT,
MODIFY COLUMN mode TINYINT,
MODIFY COLUMN time_signature TINYINT;

SELECT track_name, danceability, energy, valence
FROM spotify_new
LIMIT 10;

# Clean the text columns
UPDATE spotify_new
SET track_artist = CONCAT(UPPER(SUBSTRING(track_artist, 1,1)),
                          LOWER(SUBSTRING(track_artist, 2))),
	track_name = CONCAT(UPPER(SUBSTRING(track_name, 1,1)),
                          LOWER(SUBSTRING(track_name, 2))),
	track_album_name = CONCAT(UPPER(SUBSTRING(track_album_name, 1,1)),
                          LOWER(SUBSTRING(track_album_name, 2)));
                          
#create a final clean table
CREATE TABLE spotify_clean AS
                           SELECT * 
						   FROM spotify_new;
                    