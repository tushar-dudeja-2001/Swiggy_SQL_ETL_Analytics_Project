CREATE DATABASE swiggy_db;
USE swiggy_db;

SELECT * FROM swiggy_data;

-- Data Validation & Cleaning -------------------
-- Null Check 

SELECT
    SUM(CASE WHEN State IS NULL THEN 1 ELSE 0 END) AS null_state,
    SUM(CASE WHEN City IS NULL THEN 1 ELSE 0 END) AS null_city,
    SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS null_order_date,
    SUM(CASE WHEN Restaurant_Name IS NULL THEN 1 ELSE 0 END) AS null_restaurant,
    SUM(CASE WHEN Location IS NULL THEN 1 ELSE 0 END) AS null_location,
    SUM(CASE WHEN Category IS NULL THEN 1 ELSE 0 END) AS null_category,
    SUM(CASE WHEN Dish_Name IS NULL THEN 1 ELSE 0 END) AS null_dish,
    SUM(CASE WHEN Price_INR IS NULL THEN 1 ELSE 0 END) AS null_price,
    SUM(CASE WHEN Rating IS NULL THEN 1 ELSE 0 END) AS null_rating,
    SUM(CASE WHEN Rating_Count IS NULL THEN 1 ELSE 0 END) AS null_rating_count
FROM swiggy_data;

-- Blank or Empty Strings
SELECT * FROM swiggy_data
WHERE 
	State = '' OR City = '' OR Restaurant_Name = '' OR Location = '' OR Category = '' OR Dish_Name = '' ;
    
-- DUPLICATES DETECTION
SELECT 
    State, City, Order_Date, Restaurant_Name, Location, Category, Dish_Name, Price_INR, Rating, Rating_Count,
    COUNT(*) as duplicate_count
FROM swiggy_data
GROUP BY 
    State, City, Order_Date, Restaurant_Name, Location, Category, Dish_Name, Price_INR, Rating, Rating_Count
HAVING COUNT(*) > 1;

-- DELETE DUPLICATES
WITH cte AS (
    SELECT 
        *,
        ROW_NUMBER() OVER (
            PARTITION BY State, City, Order_Date, Restaurant_Name, Location,
                         Category, Dish_Name, Price_INR, Rating, Rating_Count
            ORDER BY State
        ) AS rn
    FROM swiggy_data
)
DELETE sd
FROM swiggy_data sd
JOIN cte
  ON sd.State = cte.State
 AND sd.City = cte.City
 AND sd.Order_Date = cte.Order_Date
 AND sd.Restaurant_Name = cte.Restaurant_Name
 AND sd.Location = cte.Location
 AND sd.Category = cte.Category
 AND sd.Dish_Name = cte.Dish_Name
 AND sd.Price_INR = cte.Price_INR
 AND sd.Rating = cte.Rating
 AND sd.Rating_Count = cte.Rating_Count
WHERE cte.rn > 1;

SET SQL_SAFE_UPDATES = 0;

-- Creating Schema, Dimension Table, Fact Table -----------------------------------------------------

-- Date Table
CREATE TABLE dim_date (
    date_id INT AUTO_INCREMENT PRIMARY KEY,
    Full_Date DATE,
    Year INT,
    Month INT,
    Month_Name VARCHAR(20),
    Quarter INT,
    Day INT,
    Week INT
);

-- Location Table
CREATE TABLE dim_location (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    State VARCHAR(100),
    City VARCHAR(100),
    Location VARCHAR(200)
);

-- Restaurant Table
CREATE TABLE dim_restaurant (
    restaurant_id INT AUTO_INCREMENT PRIMARY KEY,
    Restaurant_Name VARCHAR(200)
);

-- Category Table 
CREATE TABLE dim_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    Category VARCHAR(200)
);

-- Dish Table
CREATE TABLE dim_dish (
    dish_id INT AUTO_INCREMENT PRIMARY KEY,
    Dish_Name VARCHAR(200)
);

-- Fact Table 
CREATE TABLE fact_swiggy_orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,

    date_id INT,
    Price_INR DECIMAL(10,2),
    Rating DECIMAL(4,2),
    Rating_Count INT,

    location_id INT,
    restaurant_id INT,
    category_id INT,
    dish_id INT,

    FOREIGN KEY (date_id) REFERENCES dim_date(date_id),
    FOREIGN KEY (location_id) REFERENCES dim_location(location_id),
    FOREIGN KEY (restaurant_id) REFERENCES dim_restaurant(restaurant_id),
    FOREIGN KEY (category_id) REFERENCES dim_category(category_id),
    FOREIGN KEY (dish_id) REFERENCES dim_dish(dish_id)
);

-- Inserting Data in Tables -----------------------------------------------------------------------------

-- Date Table 
INSERT INTO dim_date (Full_Date, Year, Month, Month_Name, Quarter, Day, Week)
SELECT DISTINCT
    Order_Date,
    YEAR(Order_Date),
    MONTH(Order_Date),
    MONTHNAME(Order_Date),
    QUARTER(Order_Date),
    DAY(Order_Date),
    WEEK(Order_Date)
FROM swiggy_data
WHERE Order_Date IS NOT NULL;

-- To change date type in MYSQL
ALTER TABLE swiggy_data
ADD COLUMN Order_Date_new DATE;
UPDATE swiggy_data
SET Order_Date_new = STR_TO_DATE(Order_Date, '%d-%m-%Y');
SELECT Order_Date, Order_Date_new
FROM swiggy_data
LIMIT 10;

ALTER TABLE swiggy_data
DROP COLUMN Order_Date;
ALTER TABLE swiggy_data
CHANGE COLUMN Order_Date_new Order_Date DATE;

SELECT * FROM dim_date;

-- Location Table 
INSERT INTO dim_location (State, City, Location)
SELECT DISTINCT
    State,
    City,
    Location
FROM swiggy_data;

-- Restaurant Table
INSERT INTO dim_restaurant (Restaurant_Name)
SELECT DISTINCT
    Restaurant_Name
FROM swiggy_data;

-- Category Table 
INSERT INTO dim_category (Category)
SELECT DISTINCT
    Category
FROM swiggy_data;

-- Dish Table
INSERT INTO dim_dish (Dish_Name)
SELECT DISTINCT
    Dish_Name
FROM swiggy_data;

-- Fact table
INSERT INTO fact_swiggy_orders
(
    date_id,
    Price_INR,
    Rating,
    Rating_Count,
    location_id,
    restaurant_id,
    category_id,
    dish_id
)
SELECT
    dd.date_id,
    s.Price_INR,
    s.Rating,
    s.Rating_Count,
    dl.location_id,
    dr.restaurant_id,
    dc.category_id,
    dsh.dish_id
FROM swiggy_data s

-- DATE JOIN                              
JOIN dim_date dd
    ON dd.Full_Date = s.Order_Date

JOIN dim_location dl
    ON dl.State = s.State
   AND dl.City = s.City
   AND dl.Location = s.Location

JOIN dim_restaurant dr
    ON dr.Restaurant_Name = s.Restaurant_Name

JOIN dim_category dc
    ON dc.Category = s.Category

JOIN dim_dish dsh
    ON dsh.Dish_Name = s.Dish_Name;
    
SELECT * 
FROM fact_swiggy_orders f
JOIN dim_date d ON f.date_id = d.date_id
JOIN dim_location l ON f.location_id = l.location_id
JOIN dim_restaurant r ON f.restaurant_id = r.restaurant_id
JOIN dim_category c ON f.category_id = c.category_id
JOIN dim_dish di ON f.dish_id = di.dish_id;

-- KPI's -------------

-- Total Orders
SELECT COUNT(*) AS Total_Orders 
FROM fact_swiggy_orders;

-- Total Revenue
SELECT 
    CONCAT(ROUND(SUM(Price_INR) / 1000000, 2), ' INR Million') AS Total_Revenue
FROM fact_swiggy_orders;

-- Avg Dish Price
SELECT 
    CONCAT(ROUND(AVG(Price_INR) , 2), 'INR') AS Avg_Dish_Price
FROM fact_swiggy_orders;

-- Avg Ratings
SELECT AVG(rating)
FROM fact_swiggy_orders;

-- Business Analysis ----------------------------------------------------------

-- Monthly Order Trends 
SELECT 
    d.year, d.month, d.month_name,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d 
    ON f.date_id = d.date_id
GROUP BY 
    d.year, d.month, d.month_name
ORDER BY 
    Total_Orders DESC;

-- Quarterly Trend 
SELECT 
    d.year, d.quarter,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d 
    ON f.date_id = d.date_id
GROUP BY 
    d.year, d.quarter
ORDER BY 
    Total_Orders DESC;

-- Yearly Trends
SELECT 
    d.year,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_date d 
    ON f.date_id = d.date_id
GROUP BY 
    d.year
ORDER BY 
    Total_Orders DESC;
   
-- Orders by Day of Week
SELECT
    DAYNAME(d.Full_Date) AS day_name,
    COUNT(*) AS total_orders,
    WEEKDAY(d.Full_Date) AS day_number
FROM fact_swiggy_orders f
JOIN dim_date d 
    ON f.date_id = d.date_id
GROUP BY 
    day_name,
    day_number
ORDER BY 
    day_number;   -- 0 = Monday, 6 = Sunday


-- Top 10 & Bottom 10 cities by order volume 
SELECT                                      -- TOP 10
    l.city,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_location l 
    ON l.location_id = f.location_id
GROUP BY 
    l.city
ORDER BY 
    Total_Orders DESC
LIMIT 10;

SELECT                                      -- Bottom 10  
    l.city,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_location l 
    ON l.location_id = f.location_id
GROUP BY 
    l.city
ORDER BY 
    Total_Orders ASC
LIMIT 10;


-- Top 10 cities by Revenue
SELECT 
    l.city,
    CONCAT(ROUND(SUM(f.Price_INR) / 1000000, 2), ' M') AS Revenue_Million
FROM fact_swiggy_orders f
JOIN dim_location l 
    ON l.location_id = f.location_id
GROUP BY 
    l.city
ORDER BY 
    SUM(f.Price_INR) DESC
LIMIT 10;

-- Revenue Contribution by States
SELECT 
    l.state,
    ROUND(SUM(f.Price_INR) / 1000000, 2) AS Total_Revenue_Million
FROM fact_swiggy_orders f
JOIN dim_location l 
    ON l.location_id = f.location_id
GROUP BY 
    l.state
ORDER BY 
    Total_Revenue_Million DESC;
    
-- Top 10 restaurants by orders
SELECT 
    r.restaurant_name,
    COUNT(*) AS Total_Orders
FROM fact_swiggy_orders f
JOIN dim_restaurant r 
    ON r.restaurant_id = f.restaurant_id
GROUP BY 
    r.restaurant_name
ORDER BY 
    Total_Orders DESC
LIMIT 10;

-- Top 10 restaurants by Revenue
SELECT 
    r.restaurant_name,
    SUM(f.Price_INR) AS Revenue_Million
FROM fact_swiggy_orders f
JOIN dim_restaurant r 
    ON r.restaurant_id = f.restaurant_id
GROUP BY 
    r.restaurant_name
ORDER BY 
    SUM(f.Price_INR) DESC
LIMIT 10;

-- Top Categories by Order Volume 
SELECT 
    c.category,
    COUNT(*) AS total_orders
FROM fact_swiggy_orders f
JOIN dim_category c 
    ON f.category_id = c.category_id
GROUP BY 
    c.category
ORDER BY 
    total_orders DESC;

-- Most Ordered Dishes 
SELECT 
    d.dish_name,
    COUNT(*) AS order_count
FROM fact_swiggy_orders f
JOIN dim_dish d 
    ON f.dish_id = d.dish_id
GROUP BY 
    d.dish_name
ORDER BY 
    order_count DESC
LIMIT 10;

-- Cuisine Performance
SELECT 
    c.category,
    COUNT(*) AS total_orders,
    ROUND(AVG(f.rating), 2) AS avg_rating
FROM fact_swiggy_orders f
JOIN dim_category c 
    ON f.category_id = c.category_id
GROUP BY 
    c.category
ORDER BY 
    total_orders DESC;
    
-- Total Orders by Price Range 
SELECT
    CASE
        WHEN price_inr < 100 THEN 'Under 100'
        WHEN price_inr BETWEEN 100 AND 199 THEN '100 - 199'
        WHEN price_inr BETWEEN 200 AND 299 THEN '200 - 299'
        WHEN price_inr BETWEEN 300 AND 499 THEN '300 - 499'
        ELSE '500+'
    END AS price_range,
    COUNT(*) AS total_orders
FROM fact_swiggy_orders
GROUP BY price_range
ORDER BY total_orders DESC;

-- Rating Count Distribution
SELECT
    rating,
    COUNT(*) AS rating_count
FROM fact_swiggy_orders
GROUP BY rating
ORDER BY rating DESC;

-- Average Order value
SELECT ROUND(SUM(Price_INR)/COUNT(*),2) AS Average_Order_Value
FROM fact_swiggy_orders;



-- Business Problem:
-- Identify cities with high order demand but low restaurant supply.
-- These demand–supply imbalance cities represent potential opportunities 
-- for launching cloud kitchens or onboarding more restaurants.

-- City Demand Score (CDS) -- Measures total demand in a city.
SELECT 
    city,
    COUNT(*) AS total_orders
FROM fact_swiggy_orders f
JOIN dim_location l ON f.location_id = l.location_id
GROUP BY city
ORDER BY total_orders DESC;

-- Restaurant Supply Score (RSS) -- Number of unique restaurants available in each city.
SELECT 
    city,
    COUNT(DISTINCT restaurant_id) AS total_restaurants
FROM fact_swiggy_orders f
JOIN dim_location l ON f.location_id = l.location_id
GROUP BY city
ORDER BY total_restaurants;

-- Cuisine Gap Index (CGI) -- Identifies cuisines in high demand but low supply.
SELECT 
    city,
    category,
    COUNT(*) AS order_count,   -- Demand
    COUNT(DISTINCT restaurant_id) AS restaurant_supply,  -- Supply
    ROUND(COUNT(*) / COUNT(DISTINCT restaurant_id), 2) AS cuisine_gap_index
FROM fact_swiggy_orders f
JOIN dim_location l ON f.location_id = l.location_id
JOIN dim_category c ON f.category_id = c.category_id
GROUP BY city, category
ORDER BY cuisine_gap_index DESC;

-- Identify Top Cloud Kitchen Candidate Cities
WITH city_demand AS (
    SELECT 
        l.city,
        COUNT(*) AS total_orders
    FROM fact_swiggy_orders f
    JOIN dim_location l ON f.location_id = l.location_id
    GROUP BY l.city
),

city_supply AS (
    SELECT 
        l.city,
        COUNT(DISTINCT r.restaurant_id) AS restaurant_count
    FROM fact_swiggy_orders f
    JOIN dim_location l ON f.location_id = l.location_id
    JOIN dim_restaurant r ON f.restaurant_id = r.restaurant_id
    GROUP BY l.city
),

city_rating AS (
    SELECT
        l.city,
        ROUND(AVG(f.rating), 2) AS avg_rating
    FROM fact_swiggy_orders f
    JOIN dim_location l ON f.location_id = l.location_id
    GROUP BY l.city
)

SELECT
    d.city,
    d.total_orders,
    s.restaurant_count,
    r.avg_rating,
    ROUND(d.total_orders / s.restaurant_count, 2) AS demand_supply_ratio
FROM city_demand d
JOIN city_supply s ON d.city = s.city
JOIN city_rating r ON d.city = r.city
WHERE s.restaurant_count > 0 
ORDER BY demand_supply_ratio DESC;

-- Business Problem:
-- Identify restaurants that receive high order volume but maintain low ratings.
-- These restaurants pose a risk to customer satisfaction and may require quality review.

SELECT
    r.restaurant_name,
    COUNT(*) AS total_orders,
    ROUND(AVG(f.rating), 2) AS avg_rating,
    SUM(f.rating_count) AS total_rating_count,
    ROUND(COUNT(*) * (5 - AVG(f.rating)), 2) AS restaurant_risk_score
FROM fact_swiggy_orders f
JOIN dim_restaurant r 
    ON f.restaurant_id = r.restaurant_id
GROUP BY r.restaurant_name
HAVING AVG(f.rating) < 3.8  -- low satisfaction threshold
   AND COUNT(*) > 200       -- ensures the restaurant is popular
ORDER BY restaurant_risk_score DESC;

-- Business Problem:
-- Identify cities and restaurants with high-value/premium orders (300+ and 500+).
-- Helps target premium customers and optimize restaurant partnerships.

SELECT
    l.city,
    COUNT(*) AS total_orders,
    SUM(CASE WHEN f.price_inr >= 300 THEN 1 ELSE 0 END) AS premium_orders,
    SUM(CASE WHEN f.price_inr >= 500 THEN 1 ELSE 0 END) AS high_premium_orders,
    ROUND(SUM(CASE WHEN f.price_inr >= 300 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS premium_share_pct,
    ROUND(SUM(CASE WHEN f.price_inr >= 500 THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS high_premium_share_pct
FROM fact_swiggy_orders f
JOIN dim_location l ON f.location_id = l.location_id
GROUP BY l.city
ORDER BY high_premium_share_pct DESC;

-- Business Problem:
-- Identify underperforming cuisines based on low orders, low ratings, and limited supply.
-- Helps optimize menu strategy and focus on high-impact cuisines.

SELECT 
    c.category AS cuisine,
    COUNT(*) AS total_orders,
    ROUND(AVG(f.rating), 2) AS avg_rating,
    COUNT(DISTINCT r.restaurant_id) AS restaurant_supply,
    ROUND((COUNT(*) * AVG(f.rating)) / COUNT(DISTINCT r.restaurant_id), 2) AS cuisine_performance_score
FROM fact_swiggy_orders f
JOIN dim_category c ON f.category_id = c.category_id
JOIN dim_restaurant r ON f.restaurant_id = r.restaurant_id
GROUP BY cuisine
ORDER BY cuisine_performance_score ASC;   -- lowest performers at top









