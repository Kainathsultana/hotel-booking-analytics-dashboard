USE hotel_analytics;



-- Bookings & Cancellation Rate by Hotel Type
SELECT 
    hotel,
    COUNT(*) AS total_bookings,
    SUM(is_canceled) AS total_cancellations,
    COUNT(*) - SUM(is_canceled) AS confirmed_bookings,
    ROUND(SUM(is_canceled) * 100.0 / COUNT(*), 2) AS cancellation_rate_pct,
    ROUND(AVG(adr), 2) AS avg_daily_rate
FROM hotel_cleaned
GROUP BY hotel
ORDER BY total_bookings DESC;






-- Monthly Revenue Trends
SELECT 
    arrival_date_year AS year,
    arrival_date_month AS month,
    hotel,
    COUNT(*) AS confirmed_bookings,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(adr), 2) AS avg_daily_rate
FROM hotel_cleaned
WHERE is_canceled = 0
GROUP BY arrival_date_year, arrival_date_month, hotel
ORDER BY 
    arrival_date_year,
    FIELD(arrival_date_month,
        'January','February','March','April','May','June',
        'July','August','September','October','November','December'
    );




    
    -- Top 10 Countries by Guest Arrivals
    SELECT 
    country,
    COUNT(*) AS total_bookings,
    COUNT(*) - SUM(is_canceled) AS confirmed_bookings,
    ROUND(SUM(is_canceled) * 100.0 / COUNT(*), 2) AS cancellation_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM hotel_cleaned
WHERE country IS NOT NULL 
  AND country != ''
GROUP BY country
ORDER BY total_bookings DESC
LIMIT 10;





 -- Average Daily Rate by Room Type
 SELECT 
    reserved_room_type,
    hotel,
    COUNT(*) AS total_bookings,
    ROUND(AVG(adr), 2) AS avg_daily_rate,
    ROUND(MIN(adr), 2) AS min_daily_rate,
    ROUND(MAX(adr), 2) AS max_daily_rate,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM hotel_cleaned
WHERE is_canceled = 0 
  AND adr > 0
GROUP BY reserved_room_type, hotel
ORDER BY avg_daily_rate DESC;





 -- Market Segment Performance
 SELECT 
    market_segment,
    COUNT(*) AS total_bookings,
    ROUND(SUM(is_canceled) * 100.0 / COUNT(*), 2) AS cancellation_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(adr), 2) AS avg_daily_rate,
    ROUND(AVG(total_nights), 2) AS avg_stay_nights
FROM hotel_cleaned
GROUP BY market_segment
ORDER BY total_revenue DESC;






-- Lead Time Analysis
SELECT 
    hotel,
    CASE 
        WHEN lead_time BETWEEN 0 AND 7    THEN '1 — Last minute (0-7 days)'
        WHEN lead_time BETWEEN 8 AND 30   THEN '2 — Short (8-30 days)'
        WHEN lead_time BETWEEN 31 AND 90  THEN '3 — Medium (31-90 days)'
        WHEN lead_time BETWEEN 91 AND 180 THEN '4 — Long (91-180 days)'
        ELSE                                   '5 — Very long (180+ days)'
    END AS booking_window,
    COUNT(*) AS total_bookings,
    ROUND(SUM(is_canceled) * 100.0 / COUNT(*), 2) AS cancellation_rate_pct,
    ROUND(AVG(adr), 2) AS avg_daily_rate
FROM hotel_cleaned
GROUP BY hotel, booking_window
ORDER BY hotel, booking_window;





-- Repeat vs New Guest Behaviour
SELECT 
    hotel,
    CASE 
        WHEN reserved_room_type = assigned_room_type THEN 'Same room'
        ELSE 'Upgraded'
    END AS room_upgraded,
    COUNT(*) AS total_bookings,
    ROUND(AVG(adr), 2) AS avg_daily_rate,
    ROUND(AVG(total_nights), 2) AS avg_stay_nights,
    ROUND(AVG(total_guests), 2) AS avg_guests,
    ROUND(SUM(is_canceled) * 100.0 / COUNT(*), 2) AS cancellation_rate_pct
FROM hotel_cleaned
GROUP BY 
    hotel,
    CASE 
        WHEN reserved_room_type = assigned_room_type THEN 'Same room'
        ELSE 'Upgraded'
    END
ORDER BY hotel, room_upgraded;






--  Room Upgrade Impact
SELECT 
    hotel,
    room_upgraded,
    COUNT(*) AS total_bookings,
    ROUND(AVG(adr), 2) AS avg_daily_rate,
    ROUND(AVG(total_nights), 2) AS avg_stay_nights,
    ROUND(AVG(total_guests), 2) AS avg_guests,
    ROUND(SUM(is_canceled) * 100.0 / COUNT(*), 2) AS cancellation_rate_pct
FROM hotel_cleaned
GROUP BY hotel, room_upgraded
ORDER BY hotel, room_upgraded;
