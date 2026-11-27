-- Convert raw text columns into usable types and rename for clarity
CREATE OR REPLACE TABLE listings_stage AS
SELECT
  id AS listing_id,
  host_id,
  neighbourhood_cleansed AS neighbourhood,
  latitude, longitude,
  property_type, room_type, accommodates, bedrooms,
  TRY_CAST(REPLACE(REPLACE(price,'$',''),',','') AS DOUBLE) AS price,
  minimum_nights, availability_365,
  number_of_reviews, number_of_reviews_ltm,
  review_scores_rating,
  (host_is_superhost = 't') AS is_superhost,
  (instant_bookable = 't') AS instant_bookable,
  license,
  calculated_host_listings_count AS host_listings_count,
  estimated_occupancy_l365d, estimated_revenue_l365d
FROM raw_listings
