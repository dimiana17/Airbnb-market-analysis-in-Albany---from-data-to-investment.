SELECT * FROM reviews_cleaned

/* Query: Reviews Trend Over Years
   Shows the growth of Airbnb popularity in this city.
*/
SELECT 
    YEAR(CAST(date AS DATE)) AS review_year, 
    COUNT(id) AS number_of_reviews
FROM reviews_cleaned
GROUP BY YEAR(CAST(date AS DATE))
ORDER BY review_year;


/* Query: Top 10 Listings by Review Count
   Identifies the most popular/booked properties historically.
*/
SELECT 
    R.listing_id, 
    L.name,
    COUNT(R.id) AS total_reviews
FROM reviews_cleaned R
join listings_cleaned L
    ON CAST(CAST(R.listing_id AS FLOAT) AS BIGINT) = CAST(CAST(L.id AS FLOAT) AS BIGINT)
GROUP BY R.listing_id, L.name
ORDER BY total_reviews DESC;



/* Linking Reviews with Neighborhoods to see where the "Happiest" guests are */
SELECT 
    L.neighbourhood_cleansed,
    COUNT(R.id) AS total_reviews
FROM listings_cleaned L
JOIN reviews_cleaned R 
    ON CAST(CAST(L.id AS FLOAT) AS BIGINT) = CAST(CAST(R.listing_id AS FLOAT) AS BIGINT)
GROUP BY L.neighbourhood_cleansed
ORDER BY total_reviews DESC;

