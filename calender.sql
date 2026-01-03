USE AirbnbDB

/* Query: Monthly Occupancy Forecast
   Calculates the percentage of booked days (available=0) for each month 
   to identify high-demand seasons in the upcoming year.
*/
SELECT 
    FORMAT(date, 'MM-yyyy') AS Month_Year,
    COUNT(*) AS Total_Days_Offered,
    SUM(CASE WHEN available = 0 THEN 1 ELSE 0 END) AS Days_Booked,
    ROUND(CAST(SUM(CASE WHEN available = 0 THEN 1 ELSE 0 END) AS FLOAT) / COUNT(*) * 100, 2) AS Occupancy_Rate_Percentage
FROM calendar_cleaned
GROUP BY FORMAT(date, 'MM-yyyy'), MONTH(date)
ORDER BY MONTH(date);

/* Query: Summer Demand by Neighborhood (June - August 2026)
   Joins Calendar and Listings tables to identify which neighborhoods 
   have the highest forecasted occupancy during the summer season.
*/
/* Final Market Analysis: 
   Combining Listings and Calendar by fixing the ID format issues.
   This query calculates future occupancy and average price per neighborhood.
*/
SELECT 
    L.neighbourhood_cleansed,
    COUNT(C.listing_id) AS total_future_days,
    SUM(CASE WHEN C.available = 0 THEN 1 ELSE 0 END) AS booked_days,
    ROUND(
        (CAST(SUM(CASE WHEN C.available = 0 THEN 1 ELSE 0 END) AS FLOAT) / COUNT(C.listing_id)) * 100, 
    2) AS occupancy_rate_pct,
    ROUND(AVG(CAST(L.price AS FLOAT)), 2) AS avg_future_price
FROM listings_cleaned L
JOIN calendar_cleaned C 
    ON CAST(CAST(L.id AS FLOAT) AS BIGINT) = CAST(CAST(C.listing_id AS FLOAT) AS BIGINT)
WHERE C.date BETWEEN '2025-10-05' AND '2026-10-05'
GROUP BY L.neighbourhood_cleansed
ORDER BY occupancy_rate_pct DESC;

/* Query: Weekend vs Weekday Occupancy
   Helps hosts decide if they should charge more for weekends.
*/
SELECT 
    CASE 
        WHEN DATEPART(WEEKDAY, date) IN (1, 7) THEN 'Weekend' -- Sunday and Saturday
        ELSE 'Weekday' 
    END AS Day_Type,
    +
    COUNT(*) AS Total_Days,
    ROUND(AVG(CASE WHEN available = 0 THEN 1.0 ELSE 0.0 END) * 100, 2) AS Occupancy_Rate
FROM calendar_cleaned
GROUP BY CASE WHEN DATEPART(WEEKDAY, date) IN (1, 7) THEN 'Weekend' ELSE 'Weekday' END;

/* Query: Estimated Revenue by Neighborhood
   Calculates the total money generated (Booked Days * Price).
*/
SELECT 
    L.neighbourhood_cleansed,
    COUNT(DISTINCT L.id) AS Number_of_Listings,
    SUM(CASE WHEN C.available = 0 THEN L.price ELSE 0 END) / COUNT(DISTINCT L.id) AS Avg_Revenue_Per_Host,
    SUM(CASE WHEN C.available = 0 THEN L.price ELSE 0 END) AS Estimated_Revenue
FROM listings_cleaned L
JOIN calendar_cleaned C ON CAST(CAST(L.id AS FLOAT) AS BIGINT) = CAST(CAST(C.listing_id AS FLOAT) AS BIGINT)
GROUP BY L.neighbourhood_cleansed
ORDER BY Estimated_Revenue DESC;

/* Query: Average Price of Booked vs. Available rooms
   If Booked_Avg_Price is much lower than Available_Avg_Price, 
   it means the market is price-sensitive (People only book cheap stuff).
*/
SELECT 
    L.neighbourhood_cleansed,
    AVG(CASE WHEN C.available = 0 THEN L.price END) AS Booked_Avg_Price,
    AVG(CASE WHEN C.available = 1 THEN L.price END) AS Available_Avg_Price
FROM listings_cleaned L
JOIN calendar_cleaned C ON CAST(CAST(L.id AS FLOAT) AS BIGINT) = CAST(CAST(C.listing_id AS FLOAT) AS BIGINT)
GROUP BY L.neighbourhood_cleansed;


/* Query: Inactive Listings Identification
   Listings that are unavailable (available=0) for the next 365 days.
   These are usually blocked or inactive accounts.
*/
SELECT 
    L.id, 
    L.name, 
    L.host_name
FROM listings_cleaned L
JOIN calendar_cleaned C ON CAST(CAST(L.id AS FLOAT) AS BIGINT) = CAST(CAST(C.listing_id AS FLOAT) AS BIGINT)
GROUP BY L.id, L.name, L.host_name
HAVING SUM(C.available) = 0;

