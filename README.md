# Spotify-SQL-CaseStudy 
 SQL Portfolio Project exploring the evolution of music overtime and Identification of hidden gems using SQL
 This project is part of my **#30DaysSQL challenge** where I practiced SQL from the basics to advanced concepts and applied them to a real dataset.

 #Project Objectives
 -Explore how music has evolved over time (song duration, popularity)
 -Identify 'hidden gems' that is songs that are highly popular but belong to low popularity genres
 -Highlights artists who consistently outperform their genre peers
 -Showcase my SQL skills from cleaning, exploration to analysis

 #Dataset Description
 The dataset comes from Kaggle and it contained information on tracks, albums and playlists including the following key columns
 -track information:track_id, track_name, track_artist, track_album_name
 ,track_album_release_date,  
 -popularity metrics: track_popularity, duration_ms, playlist_genre, playlist_subgenre
 -audio features: danceability, energy, valence, tempo, acousticness, instrumentalness, etc

#Methodology
This project was built as the final outcome of my 30 Days of SQL challenge where i gradually learned and applied SQL concepts to transform raw spotify data into meaningful business insights.
*Database Setup and structuring
-Created a new database in MYSQL and designed the initial Spotify table
-Defined appropriate data types for each column (ID, dates, text, numerical features)
-Practiced adding new columns and modifying existing ones.
*Data Cleaning and Standardization
-Converted release dates into proper DATE format and extracted release years
-Transformed track duration from miliseconds into minutes for easy interpretation
-Cleaned text fields(artist names, track_artists)
*Wrote queries using fundamental SQL concepts such as filtering, joins, aggregatiom and grouping for the exploratory data analysis
*Applied advanced SQL which include window functions, subqueries, and CTEs to extract business questions and insights which include.
-Top artists by average poularity
-Songs outperforming their artist's average
-Albums with the most tracks
-Yearly trends in song duration
-Hidden gems:popular songs in less popular genres

#Key Insights
-Modern songs are shorter and this is as a result of the average duration of songs declining over the years. 
-Some artists has consistently outperform their genre peers and this demonstrated listener choice beyond their categories. 
-Albums with the most tracks reveals the artist that release more songs per album
-Some songs gain huge popularity despite being in genre with low overall popularity and this shows the diversity of listeners preferences and the potential for hidden gems.  


#Conclusion
This project was built during my 30Days SQL learning challenge. It reflect my ability to clean, explore and analyse real world datasets using SQL while turning raw data into actionable insights.
















