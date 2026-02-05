/* =====================================================
   SECTION 1: LOYALTY TIERS
===================================================== */
INSERT INTO LoyaltyTiers (tier_name, discount_percent) VALUES
('Basic', 0.00),
('Silver', 5.00),
('Gold', 10.00),
('Platinum', 15.00);
/* =====================================================
   SECTION 2: USERS
===================================================== */
INSERT INTO Users (first_name, last_name, email, user_role, loyalty_points, tier_id) VALUES
('Admin', 'One', 'main_admin@example.com', 'Admin', 0, 1),
('Agent', 'ReadOnly', 'agent_ro@example.com', 'TravelAgent', 0, 1),
('Agent', 'ReadUpdate', 'agent_ru@example.com', 'TravelAgent', 0, 1),
('Agent', 'ReadDelete', 'agent_rd@example.com', 'TravelAgent', 0, 1),
('Loyal', 'Customer', 'loyal_customer@example.com', 'Customer', 120, 3),
('Normal', 'Customer', 'normal_customer@example.com', 'Customer', 20, 1),
('Alice', 'Smith', 'alice@example.com', 'Customer', 50, 2),
('Bob', 'Johnson', 'bob@example.com', 'Customer', 10, 1),
('Charlie', 'Brown', 'charlie@example.com', 'Customer', 0, 1),
('Diana', 'Prince', 'diana@example.com', 'Customer', 80, 3),
('Evan', 'Taylor', 'evan@example.com', 'Customer', 30, 2),
('Fiona', 'Lee', 'fiona@example.com', 'Customer', 5, 1),
('George', 'King', 'george@example.com', 'Customer', 60, 2),
('Hannah', 'Scott', 'hannah@example.com', 'Customer', 15, 1),
('Ian', 'Wright', 'ian@example.com', 'Customer', 40, 2),
('Jane', 'Doe', 'jane@example.com', 'Customer', 100, 4),
('Kevin', 'White', 'kevin@example.com', 'Customer', 25, 2),
('Laura', 'Green', 'laura@example.com', 'Customer', 0, 1),
('Mike', 'Adams', 'mike@example.com', 'Customer', 70, 3),
('Nina', 'Hall', 'nina@example.com', 'Customer', 10, 1),
('Oscar', 'Perez', 'oscar@example.com', 'Customer', 35, 2),
('Paula', 'Rivera', 'paula@example.com', 'Customer', 0, 1),
('Quentin', 'Bell', 'quentin@example.com', 'Customer', 55, 2),
('Rachel', 'Cooper', 'rachel@example.com', 'Customer', 20, 2),
('Steve', 'Martinez', 'steve@example.com', 'Customer', 90, 3),
('Tina', 'Nguyen', 'tina@example.com', 'Customer', 5, 1),
('Uma', 'Lopez', 'uma@example.com', 'Customer', 0, 1),
('Victor', 'Clark', 'victor@example.com', 'Customer', 60, 2),
('Wendy', 'Hughes', 'wendy@example.com', 'Customer', 10, 1),
('Xander', 'Reed', 'xander@example.com', 'Customer', 30, 2),
('Yara', 'Diaz', 'yara@example.com', 'Customer', 0, 1);


/* =====================================================
   SECTION 3: DESTINATIONS
===================================================== */
INSERT INTO Destinations (name, region, country) VALUES
('Singapore', 'Asia', 'Singapore'),
('Zurich', 'Europe', 'Switzerland'),
('Helsinki', 'Europe', 'Finland'),
('Amsterdam', 'Europe', 'Netherlands'),
('Vienna', 'Europe', 'Austria'),
('Brussels', 'Europe', 'Belgium'),
('Lisbon', 'Europe', 'Portugal'),
('Mumbai', 'Asia', 'India'),
('Beijing', 'Asia', 'China'),
('Moscow', 'Europe', 'Russia'),
('Santiago', 'South America', 'Chile'),
('Johannesburg', 'Africa', 'South Africa'),
('Tehran', 'Asia', 'Iran'),
('Doha', 'Asia', 'Qatar'),
('London', 'Europe', 'UK'),
('Paris', 'Europe', 'France'),
('Rome', 'Europe', 'Italy'),
('Athens', 'Europe', 'Greece'),
('Cairo', 'Africa', 'Egypt'),
('Bangkok', 'Asia', 'Thailand'),
('Tokyo', 'Asia', 'Japan'),
('Sydney', 'Australia', 'Australia'),
('New York', 'North America', 'USA'),
('Los Angeles', 'North America', 'USA'),
('Chicago', 'North America', 'USA'),
('Toronto', 'North America', 'Canada'),
('Rio de Janeiro', 'South America', 'Brazil'),
('Cape Town', 'Africa', 'South Africa'),
('Beirut', 'Asia', 'Lebanon'),
('Lisbon', 'Europe', 'Portugal');


/* =====================================================
   SECTION 4: FLIGHTS
===================================================== */
INSERT INTO Flights (airline, flight_number, origin, destination_id) VALUES
('SQ Airlines', 'SQ-101', 'Singapore', 1),
('Swiss Air', 'LX-101', 'Zurich', 2),
('Finnair', 'AY-101', 'Helsinki', 3),
('KLM', 'KL-101', 'Amsterdam', 4),
('Austrian', 'OS-101', 'Vienna', 5),
('Brussels Air', 'SN-101', 'Brussels', 6),
('TAP Air', 'TP-101', 'Lisbon', 7),
('Air India', 'AI-101', 'Mumbai', 8),
('China Air', 'CA-101', 'Beijing', 9),
('Aeroflot', 'SU-101', 'Moscow', 10),
('Latam', 'LA-101', 'Santiago', 11),
('South African', 'SA-101', 'Johannesburg', 12),
('Mahan Air', 'W5-102', 'Tehran', 13),
('Qatar Airways', 'QR-102', 'Doha', 14),
('British Airways', 'BA-101', 'London', 15),
('Air France', 'AF-101', 'Paris', 16),
('Alitalia', 'AZ-101', 'Rome', 17),
('Aegean', 'A3-101', 'Athens', 18),
('Egypt Air', 'MS-101', 'Cairo', 19),
('Thai Airways', 'TG-101', 'Bangkok', 20),
('Japan Airlines', 'JL-101', 'Tokyo', 21),
('Qantas', 'QF-101', 'Sydney', 22),
('Delta', 'DL-101', 'New York', 23),
('American Airlines', 'AA-101', 'Los Angeles', 24),
('United', 'UA-101', 'Chicago', 25),
('Air Canada', 'AC-101', 'Toronto', 26),
('China Southern', 'CZ-101', 'Beijing', 27),
('Aeroflot', 'SU-102', 'Moscow', 28),
('LATAM', 'LA-102', 'Rio de Janeiro', 29),
('Table Bay Airways', 'TB-101', 'Cape Town', 30);


/* =====================================================
   SECTION 5: FLIGHT SEATS
===================================================== */
INSERT INTO FlightSeats (flight_id, seat_class, price, capacity, available_seats, departure_date, arrival_date)
SELECT flight_id, 'Economy', 450, 200, 180, TIMESTAMP '2026-08-01 10:00', TIMESTAMP '2026-08-01 14:00' FROM Flights
UNION ALL
SELECT flight_id, 'Business', 800, 50, 50, TIMESTAMP '2026-08-01 10:00', TIMESTAMP '2026-08-01 14:00' FROM Flights
UNION ALL
SELECT flight_id, 'First Class', 1500, 20, 20, TIMESTAMP '2026-08-01 10:00', TIMESTAMP '2026-08-01 14:00' FROM Flights;

/* =====================================================
   SECTION 6: ACCOMMODATIONS
===================================================== */
INSERT INTO Accommodations (name, destination_id, price_per_night) VALUES
('Espinas Palace', 1, 350), ('Abbasi Hotel', 2, 210), ('Zandiyeh', 3, 175), ('Ghasr Al-Ziafat', 4, 240),
('Dariush Grand', 5, 290), ('Kaya Laleh', 6, 160), ('The Ritz', 7, 500), ('Armani Hotel', 8, 550),
('Hotel de Russie', 9, 480), ('Park Hyatt Tokyo', 10, 650), ('The Shilla', 11, 420), ('Burj Al Arab', 12, 1100),
('W Doha', 13, 380), ('The Savoy', 14, 600), ('Pera Palace', 15, 280), ('Palace Hotel', 16, 320),
('Majestic Hotel', 17, 270), ('Adlon Kempinski', 18, 490), ('Grande Bretagne', 19, 400), ('Mena House', 20, 360),
('Mandarin Oriental', 21, 520), ('Park Hyatt Sydney', 22, 800), ('The Plaza', 23, 750), ('Beverly Hills Hotel', 24, 900),
('Fairmont Royal', 25, 410), ('Taj Mahal Palace', 26, 480), ('Peninsula Beijing', 27, 500), ('Metropol Moscow', 28, 330),
('Copacabana Palace', 29, 580), ('Table Bay Hotel', 30, 390);


/* =====================================================
   SECTION 7: SERVICE CATALOG
===================================================== */
INSERT INTO ServiceCatalog (service_name, base_price) VALUES
('Extra Baggage', 50), ('In-Flight Meal', 20), ('Airport Lounge', 40), ('Guided Tour', 100),
('Breakfast Included', 30), ('Taxi Transfer', 60), ('Adventure Activity', 120), ('Spa Package', 80);



/* =====================================================
   SECTION 8: BOOKINGS
===================================================== */
INSERT INTO Bookings (user_id, total_price)
SELECT (i % 30) + 1, 900 FROM generate_series(1,30) i;


/* Booking_Flights (assign Economy seat per booking) */
INSERT INTO Booking_Flights (booking_id, seat_id)
SELECT b.booking_id, fs.seat_id
FROM Bookings b
JOIN FlightSeats fs ON fs.flight_id = b.booking_id AND fs.seat_class = 'Economy';

/* Booking_Accommodations (2-night stay per booking) */
INSERT INTO Booking_Accommodations (booking_id, acc_id, stay_nights)
SELECT b.booking_id, a.acc_id, 2
FROM Bookings b
JOIN Accommodations a ON a.acc_id = b.booking_id;

/* Booking_Services (1 service per booking) */
INSERT INTO Booking_Services (booking_id, service_id, quantity)
SELECT b.booking_id, ((b.booking_id - 1) % 8) + 1, 1
FROM Bookings b;



/* =====================================================
   SECTION 9: PAYMENTS
===================================================== */
INSERT INTO Payments (booking_id, amount, payment_method, payment_status)
SELECT b.booking_id, 900, 'Credit Card',
CASE WHEN (b.booking_id % 3) = 0 THEN 'Pending'
     WHEN (b.booking_id % 3) = 1 THEN 'Completed'
     ELSE 'Refunded' END
FROM Bookings b;


