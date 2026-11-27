-- Q1 market overview (active listings only, medians use only listings that have a price)
SELECT COUNT(*) AS active_listings,
       SUM(has_price) AS active_with_price,
       ROUND(MEDIAN(price),0) AS median_price,
       ROUND(MEDIAN(est_occupancy_365),0) AS median_est_occupancy_nights,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue,
       ROUND(AVG(review_scores_rating),2) AS avg_rating
FROM listings_clean WHERE is_active = 1;

-- Q2 neighbourhood scorecard (needs at least 30 priced listings so tiny samples do not win)
SELECT neighbourhood,
       COUNT(*) AS active_listings,
       SUM(has_price) AS priced_listings,
       ROUND(MEDIAN(price),0) AS median_price,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue,
       ROUND(100.0*SUM(CASE WHEN host_type = '5+ listings' THEN 1 ELSE 0 END)/COUNT(*),1) AS pct_hosts_5plus
FROM listings_clean WHERE is_active = 1
GROUP BY neighbourhood HAVING SUM(has_price) >= 50
ORDER BY median_est_revenue DESC;

-- Q3 room type mix and revenue
SELECT room_type,
       COUNT(*) AS active_listings,
       SUM(has_price) AS priced_listings,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),1) AS pct_of_active,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue
FROM listings_clean WHERE is_active = 1
GROUP BY room_type ORDER BY active_listings DESC;

-- Q4 capacity, entire homes only so we compare like with like
SELECT capacity_band,
       COUNT(*) AS active_listings,
       SUM(has_price) AS priced_listings,
       ROUND(MEDIAN(price),0) AS median_price,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue
FROM listings_clean WHERE is_active = 1 AND room_type = 'Entire home/apt'
GROUP BY capacity_band ORDER BY capacity_band;

-- Q5 host type
SELECT host_type,
       COUNT(*) AS active_listings,
       SUM(has_price) AS priced_listings,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),1) AS pct_of_active,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue
FROM listings_clean WHERE is_active = 1
GROUP BY host_type ORDER BY active_listings DESC;

-- Q6 rating band, entire homes only
SELECT rating_band,
       COUNT(*) AS active_listings,
       SUM(has_price) AS priced_listings,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue
FROM listings_clean WHERE is_active = 1 AND room_type = 'Entire home/apt'
GROUP BY rating_band ORDER BY active_listings DESC;

-- Q7 licence field
SELECT licence_status,
       COUNT(*) AS active_listings,
       SUM(has_price) AS priced_listings,
       ROUND(100.0*COUNT(*)/SUM(COUNT(*)) OVER (),1) AS pct_of_active,
       ROUND(MEDIAN(est_revenue_365),0) AS median_est_revenue
FROM listings_clean WHERE is_active = 1
GROUP BY licence_status ORDER BY active_listings DESC;

-- Q8 seasonality from review dates, last 36 full months (a proxy for guest activity, not bookings)
CREATE OR REPLACE TABLE seasonality_monthly AS
SELECT DATE_TRUNC('month', r.review_date) AS month,
       EXTRACT(year FROM r.review_date) AS year,
       EXTRACT(month FROM r.review_date) AS month_num,
       COUNT(*) AS reviews
FROM raw_reviews r JOIN listings_clean l ON r.listing_id = l.listing_id
WHERE r.review_date >= DATE '2023-09-01' AND r.review_date < DATE '2026-09-01'
GROUP BY 1,2,3 ORDER BY 1;

SELECT * FROM seasonality_monthly ORDER BY month