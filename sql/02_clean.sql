CREATE OR REPLACE TABLE listings_clean AS
SELECT
  listing_id, host_id, neighbourhood, latitude, longitude,
  room_type, property_type, accommodates, bedrooms, price,
  CASE WHEN price IS NOT NULL THEN 1 ELSE 0 END AS has_price,
  minimum_nights, availability_365, number_of_reviews,
  number_of_reviews_ltm AS reviews_ltm,
  review_scores_rating,
  CAST(is_superhost AS INTEGER) AS is_superhost,
  host_listings_count,
  CASE WHEN host_listings_count = 1 THEN '1 listing'
       WHEN host_listings_count BETWEEN 2 AND 4 THEN '2-4 listings'
       WHEN host_listings_count >= 5 THEN '5+ listings'
       ELSE 'Unknown' END AS host_type,
  CASE WHEN review_scores_rating IS NULL THEN 'No rating'
       WHEN review_scores_rating >= 4.8 THEN '4.8 and above'
       WHEN review_scores_rating >= 4.5 THEN '4.5 to 4.79'
       ELSE 'Below 4.5' END AS rating_band,
  CASE WHEN accommodates <= 2 THEN '1-2 guests'
       WHEN accommodates <= 4 THEN '3-4 guests'
       WHEN accommodates <= 6 THEN '5-6 guests'
       ELSE '7+ guests' END AS capacity_band,
  CASE WHEN license IS NULL OR TRIM(license) = '' THEN 'Licence field empty'
       WHEN LOWER(TRIM(license)) = 'exempt' THEN 'Exempt'
       ELSE 'Licence number entered' END AS licence_status,
  estimated_occupancy_l365d AS est_occupancy_365,
  estimated_revenue_l365d AS est_revenue_365,
  CASE WHEN number_of_reviews_ltm >= 1 THEN 1 ELSE 0 END AS is_active
FROM listings_stage
WHERE (price IS NULL OR price BETWEEN 10 AND 2000)
  AND minimum_nights <= 29