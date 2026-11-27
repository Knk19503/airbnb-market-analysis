-- F1 licence field inside each room type
SELECT room_type, licence_status,
       COUNT(*) AS active_listings, SUM(has_price) AS priced_listings,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue
FROM listings_clean
WHERE is_active = 1 AND room_type IN ('Entire home/apt','Private room')
GROUP BY room_type, licence_status ORDER BY room_type, active_listings DESC;

-- F2 host type inside each room type
SELECT room_type, host_type,
       COUNT(*) AS active_listings, SUM(has_price) AS priced_listings,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue
FROM listings_clean
WHERE is_active = 1 AND room_type IN ('Entire home/apt','Private room')
GROUP BY room_type, host_type ORDER BY room_type, active_listings DESC;

-- F3 what kinds of private rooms are there
SELECT property_type,
       COUNT(*) AS active_listings, SUM(has_price) AS priced_listings,
       ROUND(MEDIAN(price),0) AS median_price,
       ROUND(MEDIAN(est_occupancy_365),0) AS median_est_occupancy,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue
FROM listings_clean
WHERE is_active = 1 AND room_type = 'Private room'
GROUP BY property_type ORDER BY active_listings DESC LIMIT 10