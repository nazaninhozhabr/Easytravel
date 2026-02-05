/* =====================================================
   SECTION 0: CLEANUP (IMPORTANT)
===================================================== */

DO $$
BEGIN
    -- Reassign and drop owned objects
    IF EXISTS (SELECT FROM pg_roles WHERE rolname = 'admin_role') THEN
        EXECUTE 'REASSIGN OWNED BY admin_role TO ' || quote_ident(current_user);
        EXECUTE 'DROP OWNED BY admin_role';
    END IF;

    IF EXISTS (SELECT FROM pg_roles WHERE rolname LIKE 'agent_%') THEN
        EXECUTE 'REASSIGN OWNED BY agent_read_only TO ' || quote_ident(current_user);
        EXECUTE 'REASSIGN OWNED BY agent_read_update TO ' || quote_ident(current_user);
        EXECUTE 'REASSIGN OWNED BY agent_read_delete TO ' || quote_ident(current_user);
    END IF;

    IF EXISTS (SELECT FROM pg_roles WHERE rolname LIKE 'customer_%') THEN
        EXECUTE 'REASSIGN OWNED BY customer_loyal TO ' || quote_ident(current_user);
        EXECUTE 'REASSIGN OWNED BY customer_basic TO ' || quote_ident(current_user);
    END IF;
END $$;

-- Drop users
DROP USER IF EXISTS main_admin;
DROP USER IF EXISTS agent_ro;
DROP USER IF EXISTS agent_ru;
DROP USER IF EXISTS agent_rd;
DROP USER IF EXISTS loyal_customer;
DROP USER IF EXISTS normal_customer;

-- Drop roles
DROP ROLE IF EXISTS admin_role;
DROP ROLE IF EXISTS agent_read_only;
DROP ROLE IF EXISTS agent_read_update;
DROP ROLE IF EXISTS agent_read_delete;
DROP ROLE IF EXISTS customer_loyal;
DROP ROLE IF EXISTS customer_basic;


/* =====================================================
   SECTION 1: ROLES & USERS
===================================================== */

CREATE ROLE admin_role;
CREATE ROLE agent_read_only;
CREATE ROLE agent_read_update;
CREATE ROLE agent_read_delete;
CREATE ROLE customer_loyal;
CREATE ROLE customer_basic;

CREATE USER main_admin WITH PASSWORD 'admin123';
GRANT admin_role TO main_admin;

CREATE USER agent_ro WITH PASSWORD 'agent123';
GRANT agent_read_only TO agent_ro;

CREATE USER agent_ru WITH PASSWORD 'agent123';
GRANT agent_read_update TO agent_ru;

CREATE USER agent_rd WITH PASSWORD 'agent123';
GRANT agent_read_delete TO agent_rd;

CREATE USER loyal_customer WITH PASSWORD 'cust123';
GRANT customer_loyal TO loyal_customer;

CREATE USER normal_customer WITH PASSWORD 'cust123';
GRANT customer_basic TO normal_customer;


/* =====================================================
   SECTION 2: BUSINESS TABLES
===================================================== */

-- Loyalty tiers
CREATE TABLE LoyaltyTiers (
    tier_id SERIAL PRIMARY KEY,
    tier_name VARCHAR(20) UNIQUE NOT NULL,
    discount_percent NUMERIC(5,2) DEFAULT 0.00
);

-- Users (shared attributes only)
CREATE TABLE Users (
    user_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    user_role VARCHAR(20) CHECK (user_role IN ('Admin','TravelAgent','Customer')) NOT NULL
);

-- Customers (customer-specific info, including loyalty)
CREATE TABLE Customers (
    customer_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES Users(user_id),
    loyalty_points INT DEFAULT 0,
    tier_id INT REFERENCES LoyaltyTiers(tier_id)
);

-- Destinations
CREATE TABLE Destinations (
    destination_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    region VARCHAR(50) NOT NULL,
    country VARCHAR(50) NOT NULL
);

-- Flights
CREATE TABLE Flights (
    flight_id SERIAL PRIMARY KEY,
    airline VARCHAR(100) NOT NULL,
    flight_number VARCHAR(10) NOT NULL,
    origin VARCHAR(100) NOT NULL,
    destination_id INT NOT NULL REFERENCES Destinations(destination_id),
    capacity INT NOT NULL   -- moved from FlightSeats
);

-- Flight seats
CREATE TABLE FlightSeats (
    seat_id SERIAL PRIMARY KEY,
    flight_id INT NOT NULL REFERENCES Flights(flight_id) ON DELETE CASCADE,
    seat_class VARCHAR(20) CHECK (seat_class IN ('Economy','Business','First Class')) NOT NULL,
    price NUMERIC(10,2) NOT NULL,
    available_seats INT NOT NULL,
    departure_date TIMESTAMP NOT NULL,
    arrival_date TIMESTAMP NOT NULL
);

-- Accommodations
CREATE TABLE Accommodations (
    acc_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    destination_id INT NOT NULL REFERENCES Destinations(destination_id),
    price_per_night NUMERIC(10,2) NOT NULL
);

-- Bookings
CREATE TABLE Bookings (
    booking_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES Users(user_id),
    booking_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_price NUMERIC(10,2) NOT NULL,
    booking_status VARCHAR(20) CHECK (booking_status IN ('Pending','Confirmed','Cancelled')) DEFAULT 'Pending'
);

-- Booking associative tables
CREATE TABLE Booking_Flights (
    booking_id INT NOT NULL REFERENCES Bookings(booking_id) ON DELETE CASCADE,
    seat_id INT NOT NULL REFERENCES FlightSeats(seat_id),
    PRIMARY KEY (booking_id, seat_id)
);

CREATE TABLE Booking_Accommodations (
    booking_id INT NOT NULL REFERENCES Bookings(booking_id) ON DELETE CASCADE,
    acc_id INT NOT NULL REFERENCES Accommodations(acc_id),
    stay_nights INT DEFAULT 1,
    PRIMARY KEY (booking_id, acc_id)
);

-- Service catalog and booking-services junction table
CREATE TABLE ServiceCatalog (
    service_id SERIAL PRIMARY KEY,
    service_name VARCHAR(100) UNIQUE NOT NULL,
    base_price NUMERIC(10,2) NOT NULL
);

CREATE TABLE Booking_Services (
    booking_id INT NOT NULL REFERENCES Bookings(booking_id) ON DELETE CASCADE,
    service_id INT NOT NULL REFERENCES ServiceCatalog(service_id),
    quantity INT DEFAULT 1,
    PRIMARY KEY (booking_id, service_id)
);

-- Payments
CREATE TABLE Payments (
    payment_id SERIAL PRIMARY KEY,
    booking_id INT NOT NULL REFERENCES Bookings(booking_id),
    payment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    amount NUMERIC(10,2) NOT NULL,
    payment_method VARCHAR(30),
    payment_status VARCHAR(20) CHECK (payment_status IN ('Pending','Completed','Refunded'))
);


/* =====================================================
   SECTION 3: GRANTS
===================================================== */

GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO admin_role;

GRANT SELECT ON
Users, Flights, FlightSeats, Destinations, Accommodations,
Bookings, Booking_Flights, Booking_Accommodations,
ServiceCatalog, Booking_Services
TO agent_read_only;

GRANT SELECT, UPDATE ON
Bookings, Booking_Flights, Booking_Accommodations, Booking_Services
TO agent_read_update;

GRANT SELECT, DELETE ON
Bookings, Booking_Flights, Booking_Accommodations, Booking_Services
TO agent_read_delete;

GRANT SELECT, UPDATE ON
Bookings, Booking_Flights, Booking_Accommodations, Booking_Services
TO customer_loyal;

GRANT SELECT ON
Flights, Destinations, Accommodations, ServiceCatalog
TO customer_basic;
-- Granting usage on the sequence to specific roles
GRANT USAGE, SELECT, UPDATE ON SEQUENCE bookings_booking_id_seq TO admin_role;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE bookings_booking_id_seq TO agent_read_update;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA public TO admin_role;
GRANT USAGE, SELECT, UPDATE ON ALL SEQUENCES IN SCHEMA public TO agent_read_update;

-- اگر می‌خواهید همه نقش‌ها بتوانند رزرو ثبت کنند، این را اجرا کنید
GRANT USAGE, SELECT, UPDATE ON SEQUENCE bookings_booking_id_seq TO public;

GRANT USAGE, SELECT, UPDATE ON SEQUENCE bookings_booking_id_seq TO main_admin;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE bookings_booking_id_seq TO agent_ru;
GRANT USAGE, SELECT, UPDATE ON SEQUENCE bookings_booking_id_seq TO agent_ru;
