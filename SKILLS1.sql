/* =====================================================
   TASK 3: ADVANCED SQL SKILLS
   Showcasing: Joins, Aggregates, CASE, Window Functions,
   ACID Transactions, and Role-Based Security
===================================================== */

/* =====================================================
   1️⃣ FULL HOLIDAY DETAILS JOIN
   - Join 6 tables to show detailed booking info
===================================================== */
SELECT 
    u.first_name || ' ' || u.last_name AS customer_name,
    d.name AS destination_city,
    f.airline,
    fs.seat_class,
    a.name AS hotel_name,
    b.total_price
FROM Bookings b
JOIN Users u ON b.user_id = u.user_id
JOIN Booking_Flights bf ON b.booking_id = bf.booking_id
JOIN FlightSeats fs ON bf.seat_id = fs.seat_id
JOIN Flights f ON fs.flight_id = f.flight_id
JOIN Booking_Accommodations ba ON b.booking_id = ba.booking_id
JOIN Accommodations a ON ba.acc_id = a.acc_id
JOIN Destinations d ON a.destination_id = d.destination_id -- اصلاح شد
ORDER BY b.total_price DESC;
/* =====================================================
   2️⃣ DERIVED BOOKING STATUS USING CASE
   - Show friendly payment status from Payments table
===================================================== */
SELECT 
    b.booking_id,
    u.first_name || ' ' || u.last_name AS customer,
    CASE 
        WHEN p.payment_status = 'Completed' THEN '✅ FULLY PAID'
        WHEN p.payment_status = 'Refunded' THEN '💸 REFUNDED'
        WHEN p.payment_status = 'Pending' THEN '⏳ PENDING'
        ELSE '❌ UNKNOWN'
    END AS payment_status
FROM Bookings b
JOIN Users u ON b.user_id = u.user_id
LEFT JOIN Payments p ON b.booking_id = p.booking_id
ORDER BY b.booking_id;

/* =====================================================
   3️⃣ WINDOW FUNCTION: RANK CUSTOMERS BY LOYALTY POINTS
   - Shows customer ranking within the company
===================================================== */
SELECT 
    u.first_name || ' ' || u.last_name AS customer,
    c.loyalty_points,
    RANK() OVER (ORDER BY c.loyalty_points DESC) AS loyalty_rank
FROM Users u
JOIN Customers c ON u.user_id = c.user_id -- این خط اضافه شد
WHERE u.user_role = 'Customer';

/* =====================================================
   4️⃣ AGGREGATE ANALYSIS: Flight Seats Pricing
   - MIN, MAX, AVG by seat class
===================================================== */
SELECT 
    seat_class,
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    ROUND(AVG(price), 2) AS avg_price,
    SUM(available_seats) AS total_available_seats
FROM FlightSeats
GROUP BY seat_class;

/* =====================================================
   5️⃣ LEFT JOIN EXAMPLE: Show bookings without services
===================================================== */
SELECT 
    b.booking_id,
    u.first_name || ' ' || u.last_name AS customer,
    s.service_name
FROM Bookings b
JOIN Users u ON b.user_id = u.user_id
LEFT JOIN Booking_Services bs ON b.booking_id = bs.booking_id
LEFT JOIN ServiceCatalog s ON bs.service_id = s.service_id
ORDER BY b.booking_id;

/* =====================================================
   6️⃣ RIGHT JOIN EXAMPLE: Show all services, even if not booked
===================================================== */
SELECT 
    s.service_name,
    b.booking_id,
    u.first_name || ' ' || u.last_name AS customer
FROM ServiceCatalog s
RIGHT JOIN Booking_Services bs ON s.service_id = bs.service_id
RIGHT JOIN Bookings b ON bs.booking_id = b.booking_id
RIGHT JOIN Users u ON b.user_id = u.user_id
ORDER BY s.service_name;

SQL
/* =====================================================
   7️⃣ ACID TRANSACTION DEMO
   Scenario: Atomically booking a flight and processing payment.
   
   A - Atomicity: All steps must succeed, or none are applied.
   C - Consistency: Ensures Foreign Keys (user_id, seat_id) are valid.
   I - Isolation: Other users won't see this booking until COMMIT.
   D - Durability: Once committed, the data is safe even if the system crashes.
===================================================== */

-- Step 0: Ensure any previous failed transaction is cleared
ROLLBACK; 
SELECT count(*) FROM FlightSeats; -- اگر این عدد 0 باشد، تراکنش شما قطعاً ارور می‌دهد.
ROLLBACK; -- برای اطمینان از پاک شدن وضعیت خطای قبلی
/* =====================================================
   7️⃣ ACID TRANSACTION DEMO (Fixed & Verified)
===================================================== */
ROLLBACK; -- اول وضعیت خطا را پاک کن
COMMIT; 

BEGIN;

    -- ثبت رزرو
    INSERT INTO Bookings (user_id, total_price, booking_status)
    VALUES ((SELECT user_id FROM Users LIMIT 1), 1200.00, 'Confirmed');

    -- ثبت صندلی (حالا چون در مرحله قبل صندلی ساختیم، این بخش حتماً ردیف پیدا می‌کند)
    INSERT INTO Booking_Flights (booking_id, seat_id)
    SELECT currval('bookings_booking_id_seq'), seat_id 
    FROM FlightSeats 
    ORDER BY seat_id DESC LIMIT 1; 

    -- ثبت پرداخت
    INSERT INTO Payments (booking_id, amount, payment_method, payment_status)
    VALUES (currval('bookings_booking_id_seq'), 1200.00, 'Credit Card', 'Completed');

COMMIT;


SELECT b.booking_id, u.first_name, fs.seat_class, p.payment_status
FROM Bookings b
JOIN Users u ON b.user_id = u.user_id
JOIN Booking_Flights bf ON b.booking_id = bf.booking_id
JOIN FlightSeats fs ON bf.seat_id = fs.seat_id
JOIN Payments p ON b.booking_id = p.booking_id
WHERE b.booking_id = currval('bookings_booking_id_seq');

/* =====================================================
   8️⃣ CASE + AGGREGATE: Revenue by Payment Status
===================================================== */
SELECT 
    payment_status,
    COUNT(*) AS total_bookings,
    SUM(amount) AS total_revenue,
    ROUND(AVG(amount), 2) AS avg_payment
FROM Payments
GROUP BY payment_status;



-- public.view_customer_loyalty source

CREATE OR REPLACE VIEW public.view_customer_loyalty
AS SELECT u.first_name,
    u.last_name,
    c.loyalty_points,
    lt.tier_name,
    lt.discount_percent
   FROM customers c
     JOIN users u ON c.user_id = u.user_id
     JOIN loyaltytiers lt ON c.tier_id = lt.tier_id;

-- public.view_hotel_locations source

CREATE OR REPLACE VIEW public.view_hotel_locations
AS SELECT a.name AS hotel_name,
    d.name AS city,
    d.country,
    a.price_per_night
   FROM accommodations a
     JOIN destinations d ON a.destination_id = d.destination_id; 


/* =====================================================
   9️⃣ SHOW ACCESS LEVELS BY ROLE
   - Simulate role-based permissions
===================================================== */
/* ============================================================
   1. TESTING: Main Admin Role (Full Access)
   Goal: Confirm admin_role can access everything, including Payments.
   ============================================================ */
SET ROLE admin_role;
SELECT 'TESTING ADMIN' AS status;

-- Admin can see sensitive financial data
SELECT * FROM Payments LIMIT 1; 

-- Admin can see the main system users table
SELECT COUNT(*) AS total_users FROM Users;

RESET ROLE;


/* ============================================================
   2. TESTING: Agent Read-Only (agent_read_only)
   Goal: Verify viewing rights for catalogs, but no modification.
   ============================================================ */
SET ROLE agent_read_only;
SELECT 'TESTING AGENT READ ONLY' AS status;

-- SUCCESS: Can view flights and destinations
SELECT airline, flight_number FROM Flights LIMIT 1;

-- FAILURE: Attempting to update a booking (Should be BLOCKED)
-- UPDATE Bookings SET total_price = 1000 WHERE booking_id = 1;

RESET ROLE;


/* ============================================================
   3. TESTING: Agent Read/Update (agent_read_update)
   Goal: Verify ability to edit bookings but not delete them.
   ============================================================ */
SET ROLE agent_read_update;
SELECT 'TESTING AGENT READ UPDATE' AS status;

-- SUCCESS: Updating an existing booking total
UPDATE Bookings SET total_price = 999.99 WHERE booking_id = 1;

-- FAILURE: Attempting to delete a booking (Should be BLOCKED)
-- DELETE FROM Bookings WHERE booking_id = 1;

RESET ROLE;


/* ============================================================
   4. TESTING: Agent Read/Delete (agent_read_delete)
   Goal: Verify ability to delete records but not update them.
   ============================================================ */
SET ROLE agent_read_delete;
SELECT 'TESTING AGENT READ DELETE' AS status;

-- SUCCESS: Deleting a service entry
DELETE FROM Booking_Services WHERE booking_id = 30;

-- FAILURE: Attempting to update a booking price (Should be BLOCKED)
-- UPDATE Bookings SET total_price = 100.00 WHERE booking_id = 1;

RESET ROLE;


/* ============================================================
   5. TESTING: Loyal Customer (customer_loyal)
   Goal: Can manage their own bookings (Select/Update).
   ============================================================ */
SET ROLE customer_loyal;
SELECT 'TESTING LOYAL CUSTOMER' AS status;

-- SUCCESS: Loyal customer can see and update booking info
SELECT * FROM Booking_Flights LIMIT 1;
UPDATE Bookings SET total_price = 850.00 WHERE user_id = 5 AND booking_id = 5;

-- FAILURE: Attempting to see the full Users table
-- SELECT * FROM Users;

RESET ROLE;


/* ============================================================
   6. TESTING: Basic Customer (customer_basic)
   Goal: Restricted access to public catalogs only.
   ============================================================ */
SET ROLE customer_basic;
SELECT 'TESTING BASIC CUSTOMER' AS status;

-- SUCCESS: Viewing public travel data
SELECT name, country FROM Destinations LIMIT 5;
SELECT service_name, base_price FROM ServiceCatalog;

-- FAILURE: Attempting to view bookings or payments
-- SELECT * FROM Bookings;
-- SELECT * FROM Payments;

RESET ROLE;


/* ============================================================
   7. TESTING: Sequence Permissions
   Goal: Verify the admin and agent can generate new IDs.
   ============================================================ */
SET ROLE admin_role; 
SELECT 'TESTING SEQUENCE ACCESS' AS status;

-- SUCCESS: Should return the next ID (31+ if you ran your inserts)
SELECT nextval('bookings_booking_id_seq') AS next_id;

RESET ROLE;

/* =====================================================
   🔹 END OF ADVANCED SQL SKILLS FILE
===================================================== */
