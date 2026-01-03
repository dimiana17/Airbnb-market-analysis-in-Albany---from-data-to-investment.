use AirbnbDB
SELECT * FROM listings_cleaned

--what number of hosts in data
select count(DISTINCT host_name) as unique_host_names_count
from listings_cleaned;

/* Question1: Does host responsiveness impact listing performance in terms of ratings and booking frequency? */

SELECT 
    host_response_time, 
    COUNT(id) AS listing_count,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(reviews_per_month), 2) AS avg_popularity
FROM listings_cleaned
WHERE host_response_time IS NOT NULL
GROUP BY host_response_time
ORDER BY avg_rating DESC;




/* Question2: Is the Superhost status justified by higher ratings and increased booking demand despite price differences? */

SELECT 
    host_is_superhost, 
    COUNT(id) AS total_listings,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(AVG(reviews_per_month), 2) AS avg_monthly_reviews
FROM listings_cleaned
WHERE host_is_superhost IS NOT NULL
GROUP BY host_is_superhost
ORDER BY avg_price DESC;

/* Question3: Which neighborhoods represent the most stable and high-performing markets, excluding outliers with low listing counts? */

SELECT 
    neighbourhood_cleansed, -- Using the 'cleansed' version is more accurate for GIS mapping
    COUNT(id) AS listing_count,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_rating,
    ROUND(SUM(estimated_revenue_l365d), 0) AS total_est_neighborhood_revenue
FROM listings_cleaned
GROUP BY neighbourhood_cleansed
HAVING COUNT(id) > 5 
ORDER BY listing_count DESC, avg_price DESC;

/* Question4: What is the average price for each room type available in the market? */
SELECT 
    room_type, 
    ROUND(AVG(price), 2) AS avg_price,
    COUNT(*) AS total_listings
FROM listings_cleaned
GROUP BY room_type
ORDER BY avg_price DESC;

/* Question5: How many bedrooms and bathrooms do the most expensive listings typically have? */
SELECT 
    bedrooms, 
    bathrooms_qty, 
    ROUND(AVG(price), 2) AS avg_price
FROM listings_cleaned
GROUP BY bedrooms, bathrooms_qty
ORDER BY avg_price DESC;

/* Question6: Which room types offer the best balance between high daily rates and consistent booking demand (popularity)? */
SELECT 
    room_type, 
    COUNT(id) AS listing_count,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(reviews_per_month), 2) AS demand_index,
    ROUND(AVG(price * 30 * (reviews_per_month / 10)), 2) AS est_monthly_income 
FROM listings_cleaned
GROUP BY room_type
HAVING COUNT(id) > 10
ORDER BY est_monthly_income DESC;

/* Question7: Does the number of bathrooms have a higher correlation with price than the number of bedrooms? */

SELECT 
    bedrooms,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_cleanliness), 2) AS avg_cleanliness,
    COUNT(id) AS supply_volume
FROM listings_cleaned
WHERE bedrooms IS NOT NULL
GROUP BY bedrooms
ORDER BY AVG(price) DESC;

/* Question8: How many listings are managed by "Professional" hosts with multiple properties? */

SELECT 
    calculated_host_listings_count, 
    COUNT(id) AS total_listings
FROM listings_cleaned
GROUP BY calculated_host_listings_count
ORDER BY calculated_host_listings_count DESC;


/* Question9: Is the market dominated by single-listing individuals or professional property management companies? */

SELECT 
    CASE 
        WHEN calculated_host_listings_count = 1 THEN '1. Individual Host (1)'
        WHEN calculated_host_listings_count BETWEEN 2 AND 5 THEN '2. Small Portfolio (2-5)'
        WHEN calculated_host_listings_count BETWEEN 6 AND 15 THEN '3. Medium Management (6-15)'
        ELSE '4. Large Management (+16)' 
    END AS host_tier,
    COUNT(id) AS total_listings,
    ROUND(AVG(price), 2) AS avg_price,
    ROUND(AVG(review_scores_rating), 2) AS avg_satisfaction
FROM listings_cleaned
GROUP BY 
    CASE 
        WHEN calculated_host_listings_count = 1 THEN '1. Individual Host (1)'
        WHEN calculated_host_listings_count BETWEEN 2 AND 5 THEN '2. Small Portfolio (2-5)'
        WHEN calculated_host_listings_count BETWEEN 6 AND 15 THEN '3. Medium Management (6-15)'
        ELSE '4. Large Management (+16)'
    END

SELECT * FROM listings_cleaned

/* Question 10: Activity Analysis
   Calculates the total operational lifespan of the listing and tracks how long it has been since the last guest interaction.
*/
SELECT 
    id, 
    first_review, 
    last_review,
    DATEDIFF(day, first_review, last_review) AS days_active,
    DATEDIFF(day, last_review, GETDATE()) AS days_since_last_review
FROM listings_cleaned
WHERE first_review IS NOT NULL;

/* Question11: Market Seniority Segmentation
   Categorizes listings into tiers (Newcomer, Established, Veteran) based on their tenure on the platform to analyze market maturity.
*/
SELECT 
    id,
    name,
    first_review,
    DATEDIFF(YEAR, first_review, GETDATE()) AS years_on_platform,
    CASE 
        WHEN DATEDIFF(YEAR, first_review, GETDATE()) <= 1 THEN 'Newcomer (0-1 year)'
        WHEN DATEDIFF(YEAR, first_review, GETDATE()) BETWEEN 2 AND 5 THEN 'Established (2-5 years)'
        ELSE 'Veteran (5+ years)'
    END AS listing_seniority
FROM listings_cleaned
WHERE first_review IS NOT NULL
ORDER BY years_on_platform DESC;
/*Question12 Converts the estimated occupancy days into a percentage based on a 360-day calendar year.
   The result is rounded to 2 decimal places and formatted with a '%' symbol for reporting.*/
SELECT 
    id,
    host_id,
    host_listings_count AS global_total,
    calculated_host_listings_count AS local_total,
    (host_listings_count - calculated_host_listings_count) AS global_listings_diff,
    CASE 
        WHEN (host_listings_count - calculated_host_listings_count) = 0 THEN 'Pure Local Host'
        WHEN (host_listings_count - calculated_host_listings_count) BETWEEN 1 AND 5 THEN 'Regional Host'
        ELSE 'Global Management Company'
    END AS host_type
FROM listings_cleaned
ORDER BY global_listings_diff DESC;
/*Question13 Impact of having a Pool on Price */
SELECT 
    CASE WHEN amenities LIKE '%Pool%' THEN 'Has Pool' ELSE 'No Pool' END AS Pool_Availability,
    ROUND(AVG(price), 2) AS avg_price,
    COUNT(id) AS listing_count
FROM listings_cleaned
GROUP BY CASE WHEN amenities LIKE '%Pool%' THEN 'Has Pool' ELSE 'No Pool' END;
/*Question14 Impact of having a Pool on Price */
SELECT TOP 10
    id,
    name,
    price,
    review_scores_rating,
    number_of_reviews,
    ROUND((NULLIF(review_scores_rating,0) / NULLIF(price, 0)), 4) AS value_index
FROM listings_cleaned
WHERE number_of_reviews >= 10 -- Ensuring the rating is credible
  AND price > 0
ORDER BY value_index DESC;

/*Question14: Do reviews affect both bookings and financial return?*/
/* Using CTEs (Common Table Expressions) to summarize Calendar and Reviews 
BEFORE joining them to Listings. This prevents data duplication.
*/

WITH CalendarSummary AS (
    SELECT 
        listing_id,
        AVG(CAST(available AS FLOAT)) AS availability_rate,
        COUNT(*) AS total_days
    FROM calendar_cleaned
    GROUP BY listing_id
),
ReviewSummary AS (
    SELECT 
        listing_id,
        COUNT(id) AS total_reviews,
        MAX(date) AS last_review_date
    FROM reviews_cleaned
    GROUP BY listing_id
)

SELECT 
    L.id,
    L.name,
    L.estimated_occupancy_l365d,
    RS.total_reviews,
    RS.last_review_date,
    CS.availability_rate
FROM listings_cleaned L
LEFT JOIN CalendarSummary CS 
    ON CAST(CAST(L.id AS FLOAT) AS BIGINT) = CAST(CAST(CS.listing_id AS FLOAT) AS BIGINT)
LEFT JOIN ReviewSummary RS 
    ON CAST(CAST(L.id AS FLOAT) AS BIGINT) = CAST(CAST(RS.listing_id AS FLOAT) AS BIGINT)
ORDER BY RS.total_reviews DESC;

/* Testing the impact of Reviews on Financial Returns & Occupancy.
   Comparing total reviews vs. average price and occupancy per neighborhood.
*/
/* - Fixed "Divide by Zero" using NULLIF.
   - Summarizing Calendar and Reviews in CTEs FIRST to avoid data explosion.
   - Linking to Listings to get Neighborhood and Price.
*/

WITH CalendarAgg AS (
    SELECT 
        listing_id,
        COUNT(listing_id) as total_days,
        SUM(CASE WHEN available = 0 THEN 1 ELSE 0 END) as booked_days
    FROM calendar_cleaned
    GROUP BY listing_id
),
ReviewAgg AS (
    SELECT 
        listing_id,
        COUNT(id) as total_reviews
    FROM reviews_cleaned
    GROUP BY listing_id
)

SELECT 
    L.neighbourhood_cleansed,
    SUM(RA.total_reviews) AS total_reviews_count,
    ROUND(AVG(CAST(L.price AS FLOAT)), 2) AS avg_listing_price,
    -- «” Œœ«„ NULLIF ·„‰⁄ Œÿ√ «·ﬁ”„… ⁄·Ï ’›—
    ROUND(
        (CAST(SUM(CA.booked_days) AS FLOAT) / NULLIF(SUM(CA.total_days), 0)) * 100, 
    2) AS future_occupancy_rate
FROM listings_cleaned L
LEFT JOIN ReviewAgg RA 
    ON CAST(CAST(L.id AS FLOAT) AS BIGINT) = CAST(CAST(RA.listing_id AS FLOAT) AS BIGINT)
LEFT JOIN CalendarAgg CA 
    ON CAST(CAST(L.id AS FLOAT) AS BIGINT) = CAST(CAST(CA.listing_id AS FLOAT) AS BIGINT)
GROUP BY L.neighbourhood_cleansed
ORDER BY total_reviews_count DESC;


/*kpis*/
/*kpi1: Average acceptance rate*/

SELECT 
    ROUND(AVG(host_acceptance_rate), 2) AS avg_acceptance_rate
FROM listings_cleaned;

/*KPI2: Percentage of homes run by Superhosts*/
SELECT 
    ROUND(
        CAST(SUM(host_is_superhost) AS FLOAT) / COUNT(id) * 100, 
    2) AS Superhost_Percentage
FROM listings_cleaned;

/*KPI3: Average host portfolio size*/
SELECT 
    ROUND(AVG(host_listings), 2) AS Actual_Avg_Per_Host
FROM (
    SELECT 
        host_id, 
        MAX(calculated_host_listings_count) AS host_listings
    FROM listings_cleaned
    GROUP BY host_id
) AS UniqueHosts;




/*KPI4: Average response rate*/
SELECT 
    ROUND(AVG(host_response_rate), 2) AS Avg_response_rate
FROM listings_cleaned;

/*KPI5: Average response time*/
SELECT TOP 1
    host_response_time,             
    COUNT(*) AS repetition_count 
FROM listings_cleaned
GROUP BY host_response_time       
ORDER BY COUNT(*) DESC

/*KPI6: Average price*/
SELECT ROUND(AVG(price), 2) AS avg_price FROM listings_cleaned;


/*KPI7: Total units offered*/
SELECT COUNT(id) AS total_listings FROM listings_cleaned;

/*KPI8: Total number of reviews*/
SELECT SUM(number_of_reviews) AS total_reviews FROM listings_cleaned;


/*KPI9: AVG score rating*/
SELECT ROUND(AVG(review_scores_rating),2) AS AVG_scores_rating FROM listings_cleaned;

/**KPI9: Average Occupancy Rate across all listings */
SELECT 
    ROUND(AVG(estimated_occupancy_l365d), 2) AS Avg_Occupancy_Percentage
FROM listings_cleaned;

/* KPI10: Total Estimated Market Revenue (Annual) */
SELECT 
    FORMAT(SUM(estimated_revenue_l365d), 'N0') AS Total_Market_Revenue
FROM listings_cleaned;


