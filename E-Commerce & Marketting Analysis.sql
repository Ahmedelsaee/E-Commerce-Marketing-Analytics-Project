Create Database Ecommerce_Marketing_Analytics;
Use Ecommerce_Marketing_Analytics;

CREATE TABLE dim_customers (
    customer_id BIGINT PRIMARY KEY,
    signup_date DATE,
    country NVARCHAR(100),
    age INT,
    gender NVARCHAR(50),
    loyalty_tier NVARCHAR(100),
    acquisition_channel NVARCHAR(100)
);

CREATE TABLE dim_products (
    product_id BIGINT PRIMARY KEY,
    category NVARCHAR(150),
    brand NVARCHAR(150),
    base_price FLOAT,
    launch_date DATE,
    is_premium TINYINT
        CHECK (is_premium IN (0, 1))
);

CREATE TABLE dim_campaigns (
    campaign_id BIGINT PRIMARY KEY,
    channel NVARCHAR(100),
    objective NVARCHAR(150),
    start_date DATE,
    end_date DATE,
    target_segment NVARCHAR(150),
    expected_uplift FLOAT
);

CREATE TABLE fact_events (
    event_id BIGINT PRIMARY KEY,
    [timestamp] DATETIME2(7),
    customer_id BIGINT NOT NULL,
    session_id BIGINT,
    event_type NVARCHAR(100),
    product_id BIGINT NULL,
    device_type NVARCHAR(100),
    traffic_source NVARCHAR(100),
    campaign_id BIGINT NOT NULL,
    page_category NVARCHAR(150),
    session_duration_sec FLOAT,
    experiment_group NVARCHAR(100),

    CONSTRAINT FK_Events_Customers
        FOREIGN KEY (customer_id)
        REFERENCES Dim_Customers(customer_id),

    CONSTRAINT FK_Events_Products
        FOREIGN KEY (product_id)
        REFERENCES Dim_Products(product_id),

    CONSTRAINT FK_Events_Campaigns
        FOREIGN KEY (campaign_id)
        REFERENCES Dim_Campaigns(campaign_id)
);

CREATE TABLE fact_transactions (
    transaction_id BIGINT PRIMARY KEY,
    [timestamp] DATETIME2(7),
    customer_id BIGINT NOT NULL,
    product_id BIGINT NULL,
    quantity INT,
    discount_applied FLOAT,
    gross_revenue FLOAT,
    campaign_id BIGINT NOT NULL,
    refund_flag TINYINT
        CHECK (refund_flag IN (0, 1)),

    CONSTRAINT FK_Transactions_Customers
        FOREIGN KEY (customer_id)
        REFERENCES Dim_Customers(customer_id),

    CONSTRAINT FK_Transactions_Products
        FOREIGN KEY (product_id)
        REFERENCES Dim_Products(product_id),

    CONSTRAINT FK_Transactions_Campaigns
        FOREIGN KEY (campaign_id)
        REFERENCES Dim_Campaigns(campaign_id)
);


-- Total Revenue (After Discount)
SELECT ROUND(SUM(gross_revenue),3) AS Total_Revenue
FROM fact_transactions
WHERE refund_flag=0;

-- Total Revenue (Before Discounts)
SELECT ROUND(SUM((t.quantity * p.base_price)),3) As Revenue_Before_Discount
FROM fact_transactions AS t
JOIN dim_products AS p
ON t.product_id=p.product_id;

-- Total Refunds
SELECT ROUND(SUM(gross_revenue),3) AS Total_Refunds
FROM fact_transactions
WHERE refund_flag=1;

-- Net Revenue
SELECT ROUND(SUM(gross_revenue),3) AS Net_Revenue
FROM fact_transactions;

-- Total Orders
SELECT COUNT(*) AS Orders
FROM fact_transactions
WHERE refund_flag=0;

-- Average Order Value (AOV)
SELECT ROUND(SUM(t.gross_revenue) * 1 / 
       COUNT(DISTINCT T.transaction_id) ,2) AS AOV
FROM fact_transactions AS t
WHERE t.refund_flag=0;

-- Total Clicks
SELECT COUNT(*) As Total_Clicks
FROM fact_events
WHERE event_type='Click';

-- Conversion Rate
SELECT
    ROUND(
        (SELECT COUNT(DISTINCT transaction_id)
         FROM fact_transactions
         WHERE refund_flag = 0) * 100.0
        /
        NULLIF(
            (SELECT COUNT(*)
             FROM fact_events
             WHERE event_type = 'click'), 0
        ), 2 ) AS Conversion_Rate;


-- Refund Rate
SELECT  ROUND(
        COUNT(CASE WHEN refund_flag = 1 THEN 1 END) * 100.0
        / NULLIF(COUNT(*), 0),2) AS Refund_Rate
FROM fact_transactions;

-- Active Customers
SELECT COUNT(DISTINCT customer_id) AS Active_Customers
FROM fact_transactions;

-- Sessions
SELECT COUNT(DISTINCT session_id) AS Sessions
FROM fact_events;

-- Bounce Rate
SELECT ROUND(COUNT(DISTINCT CASE WHEN event_type='Bounce' THEN session_id End) * 100
       / NULLIF(COUNT(DISTINCT session_id),0),2) AS Bounce_Rate
From fact_events
WHERE session_id IS NOT NULL;

-- Total Categories
SELECT COUNT(DISTINCT category) As Total_Categories
FROM dim_products;

-- Total Products
SELECT COUNT(DISTINCT product_id) As Total_Products
FROM dim_products;

-- Total Acquisition Channel
SELECT COUNT(DISTINCT acquisition_channel) As Total_Acquisition_Channel
FROM dim_customers;

-- Average Customers Age
SELECT AVG(age) As Average_Customers_Age
FROM dim_customers;

-- Total Countries
SELECT COUNT(DISTINCT country) As Total_Countries
FROM dim_customers;

-- Units Sold
SELECT SUM(quantity) As UNits_Sold
FROM fact_transactions
WHERE refund_flag=0;

