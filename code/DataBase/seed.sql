-- ============================================================================
-- EcoRide seed data (roadmap Phase 4). Run after schema.sql:
--   npm run db:reset -- ecoride_test --seed
-- Every account uses the password  Test@1234  (one bcrypt hash, reused below).
-- Historic rows use fixed UTC dates (Sep-Nov 2026). Live rows use UTC_TIMESTAMP().
-- Money: wallet_balance / held_balance are exactly what the ledger rows give
-- (see the ledger rules in the roadmap, Phase 8). D = 1.00 deposit.
-- Coordinates are (lng lat) in Amman and its surroundings.
-- ============================================================================
USE ecoride;
SET time_zone = '+00:00';

SET @pw = '$2b$10$4J.wrSuxTSOnA.4yCjj9eOOQ55CrO.5agcPzY7SObb5XVxvW2k87S';
SET @now = UTC_TIMESTAMP();

-- ---------------------------------------------------------------------------
-- 1. Admins: one per role, plus one inactive support admin
-- ---------------------------------------------------------------------------
INSERT INTO `admin` (id, full_name, username, password_hash, role, is_active) VALUES
  (1, 'Super Admin',        'super',        @pw, 'super_admin',  TRUE),
  (2, 'Support Admin',      'support',      @pw, 'support',      TRUE),
  (3, 'Finance Admin',      'finance',      @pw, 'finance',      TRUE),
  (4, 'Verification Admin', 'verification', @pw, 'verification', TRUE),
  (5, 'Former Support',     'support_old',  @pw, 'support',      FALSE);

-- ---------------------------------------------------------------------------
-- 2. Users. Balances are filled in to match the ledger in section 6.
-- ---------------------------------------------------------------------------
INSERT INTO `user` (id, full_name, phone, password_hash, status, last_mode, wallet_balance, held_balance, token_version, created_at) VALUES
  (1, 'Layla Haddad',  '+962791000001', @pw, 'active',    'driver',    12.10, 0.00, 0, '2026-09-01 08:00:00'),
  (2, 'Omar Nasser',   '+962791000002', @pw, 'active',    'driver',    10.85, 0.00, 0, '2026-09-01 08:10:00'),
  (3, 'Sara Khalil',   '+962791000003', @pw, 'active',    'passenger', 20.15, 6.00, 0, '2026-09-02 09:00:00'),
  (4, 'Khaled Mansour','+962791000004', @pw, 'active',    'passenger', 16.40, 3.00, 0, '2026-09-02 09:30:00'),
  (5, 'Nour Saleh',    '+962791000005', @pw, 'active',    'passenger',  9.00, 1.00, 0, '2026-09-03 10:00:00'),
  (6, 'Rami Odeh',     '+962791000006', @pw, 'suspended', 'passenger',  1.00, 1.00, 1, '2026-09-04 10:00:00'),
  (7, 'Dana Fakhouri', '+962791000007', @pw, 'banned',    'passenger', -0.40, 0.00, 1, '2026-09-05 11:00:00'),
  (8, NULL,            NULL,            @pw, 'deleted',   'passenger',  0.00, 0.00, 1, '2026-09-06 11:00:00'),
  (9, 'Lina Barakat',  '+962791000009', @pw, 'inactive',  'passenger',  0.00, 0.00, 0, @now - INTERVAL 30 MINUTE),
  (10, 'Yousef Tahan', '+962791000010', @pw, 'active',    'passenger',  0.00, 0.00, 0, '2026-11-10 09:00:00');

-- ---------------------------------------------------------------------------
-- Driver profiles (one registered vehicle each)
-- ---------------------------------------------------------------------------
INSERT INTO driver_profile (user_id, driver_status, plate_number, vehicle_model, vehicle_color, vehicle_type, seat_capacity, reverification_date, pending_vehicle) VALUES
  (1, 'approved',  '12-34567', 'Nissan Leaf',   'White',  'electric', 4, '2033-12-31', NULL),
  (2, 'approved',  '23-45678', 'Toyota Prius',  'Silver', 'hybrid',   4, '2033-12-31',
      '{"plate_number":"34-56789","vehicle_model":"Hyundai Ioniq 5","vehicle_color":"Blue","vehicle_type":"electric","seat_capacity":5}'),
  (5, 'pending',   '45-67890', 'Kia Niro',      'Grey',   'hybrid',   4, NULL, NULL),
  (6, 'suspended', '56-78901', 'Tesla Model 3', 'Black',  'electric', 4, '2033-12-31', NULL),
  (10, 'rejected', '67-89012', 'BYD Dolphin',   'Red',    'electric', 4, NULL, NULL);

-- ---------------------------------------------------------------------------
-- 3. Driver documents (insurance has no expiry date; the others do)
-- ---------------------------------------------------------------------------
INSERT INTO driver_document (id, driver_id, type, file_path, expiry_date, status, reviewed_by, reject_reason, submitted_at) VALUES
  -- approved sets for drivers 1, 2 and 6
  ( 1, 1, 'driving_licence', 'documents/1/driving_licence.jpg', '2035-05-01', 'approved', 4, NULL, '2026-09-01 09:00:00'),
  ( 2, 1, 'vehicle_licence', 'documents/1/vehicle_licence.jpg', '2033-12-31', 'approved', 4, NULL, '2026-09-01 09:01:00'),
  ( 3, 1, 'insurance',       'documents/1/insurance.jpg',       NULL,         'approved', 4, NULL, '2026-09-01 09:02:00'),
  ( 4, 2, 'driving_licence', 'documents/2/driving_licence.jpg', '2034-03-01', 'approved', 4, NULL, '2026-09-01 09:10:00'),
  ( 5, 2, 'vehicle_licence', 'documents/2/vehicle_licence.jpg', '2033-12-31', 'approved', 4, NULL, '2026-09-01 09:11:00'),
  ( 6, 2, 'insurance',       'documents/2/insurance.jpg',       NULL,         'approved', 4, NULL, '2026-09-01 09:12:00'),
  ( 7, 6, 'driving_licence', 'documents/6/driving_licence.jpg', '2034-01-01', 'approved', 4, NULL, '2026-09-04 11:00:00'),
  ( 8, 6, 'vehicle_licence', 'documents/6/vehicle_licence.jpg', '2033-12-31', 'approved', 4, NULL, '2026-09-04 11:01:00'),
  ( 9, 6, 'insurance',       'documents/6/insurance.jpg',       NULL,         'approved', 4, NULL, '2026-09-04 11:02:00'),
  -- driver 2: the two pending documents of the pending_vehicle change
  (10, 2, 'vehicle_licence', 'documents/2/vehicle_licence_new.jpg', '2028-06-01', 'pending', NULL, NULL, '2026-11-27 09:00:00'),
  (11, 2, 'insurance',       'documents/2/insurance_new.jpg',       NULL,         'pending', NULL, NULL, '2026-11-27 09:01:00'),
  -- driver 5: one rejected vehicle licence, then a full pending set
  (12, 5, 'vehicle_licence', 'documents/5/vehicle_licence_old.jpg', '2027-12-01', 'rejected', 4, 'Photo is blurry, the plate number cannot be read', '2026-11-20 10:00:00'),
  (13, 5, 'driving_licence', 'documents/5/driving_licence.jpg',     '2029-08-01', 'pending',  NULL, NULL, '2026-11-24 10:00:00'),
  (14, 5, 'vehicle_licence', 'documents/5/vehicle_licence.jpg',     '2027-12-01', 'pending',  NULL, NULL, '2026-11-24 10:01:00'),
  (15, 5, 'insurance',       'documents/5/insurance.jpg',           NULL,         'pending',  NULL, NULL, '2026-11-24 10:02:00'),
  -- driver 10: application rejected (expired driving licence)
  (16, 10, 'driving_licence', 'documents/10/driving_licence.jpg',   '2026-10-01', 'rejected', 4, 'The driving licence has expired', '2026-11-11 09:00:00');

-- ---------------------------------------------------------------------------
-- 4. Rides. rate_per_km and vehicle_type are copies taken at creation.
--    Each stop is a vertex of its route, so it lies on the route.
-- ---------------------------------------------------------------------------
INSERT INTO ride (id, driver_id, start_address, start_point, end_address, end_point, route, stops, departure_at, est_duration_min,
                  rate_per_km, vehicle_type, seats_total, seats_available, actual_km, status, started_at, ended_at, ended_by,
                  cancelled_by, cancel_reason, cancelled_at) VALUES
  -- R1 completed, Layla, one stop: the FR21 example (rate 0.100, 20 km)
  (1, 1, 'Zarqa City Center', ST_GeomFromText('POINT(36.0880 32.0728)', 4326, 'axis-order=long-lat'),
         'Abdali, Amman',     ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
         ST_GeomFromText('LINESTRING(36.0880 32.0728, 36.0460 32.0160, 35.9800 31.9900, 35.9066 31.9640)', 4326, 'axis-order=long-lat'),
         '[{"seq":1,"address":"Rusaifa Roundabout","lng":36.0460,"lat":32.0160}]',
         '2026-10-12 07:30:00', 45, 0.100, 'electric', 3, 1, 20.00, 'completed',
         '2026-10-12 07:35:00', '2026-10-12 08:20:00', 'driver', NULL, NULL, NULL),
  -- R2 completed, ended by the system, Omar (GPS fallback booking)
  (2, 2, 'University of Jordan', ST_GeomFromText('POINT(35.8730 32.0140)', 4326, 'axis-order=long-lat'),
         'Downtown Amman',       ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
         ST_GeomFromText('LINESTRING(35.8730 32.0140, 35.9000 31.9900, 35.9370 31.9520)', 4326, 'axis-order=long-lat'),
         NULL, '2026-10-20 08:00:00', 30, 0.050, 'hybrid', 3, 2, 10.00, 'completed',
         '2026-10-20 08:05:00', '2026-10-20 09:30:00', 'system', NULL, NULL, NULL),
  -- R3 in progress, Layla (started 25 minutes ago)
  (3, 1, 'Sweileh', ST_GeomFromText('POINT(35.8450 32.0170)', 4326, 'axis-order=long-lat'),
         'Abdali, Amman', ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
         ST_GeomFromText('LINESTRING(35.8450 32.0170, 35.8800 31.9900, 35.9066 31.9640)', 4326, 'axis-order=long-lat'),
         NULL, @now - INTERVAL 30 MINUTE, 25, 0.040, 'electric', 3, 1, NULL, 'in_progress',
         @now - INTERVAL 25 MINUTE, NULL, NULL, NULL, NULL, NULL),
  -- R4 available, Layla, two stops, departing in one day: one accepted and one pending booking
  (4, 1, 'Abdali, Amman', ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
         'University of Jordan', ST_GeomFromText('POINT(35.8730 32.0140)', 4326, 'axis-order=long-lat'),
         ST_GeomFromText('LINESTRING(35.9066 31.9640, 35.8950 31.9900, 35.8880 32.0190, 35.8730 32.0140)', 4326, 'axis-order=long-lat'),
         '[{"seq":1,"address":"Shmeisani","lng":35.8950,"lat":31.9900},{"seq":2,"address":"Jubeiha","lng":35.8880,"lat":32.0190}]',
         @now + INTERVAL 1 DAY, 40, 0.040, 'electric', 3, 2, NULL, 'available', NULL, NULL, NULL, NULL, NULL, NULL),
  -- R5 full, Omar, two seats, one stop, departing in two days
  (5, 2, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
         'Khalda',         ST_GeomFromText('POINT(35.8250 31.9900)', 4326, 'axis-order=long-lat'),
         ST_GeomFromText('LINESTRING(35.9370 31.9520, 35.8500 31.9560, 35.8250 31.9900)', 4326, 'axis-order=long-lat'),
         '[{"seq":1,"address":"7th Circle","lng":35.8500,"lat":31.9560}]',
         @now + INTERVAL 2 DAY, 35, 0.050, 'hybrid', 2, 0, NULL, 'full', NULL, NULL, NULL, NULL, NULL, NULL),
  -- R6 cancelled by the driver (late), Omar
  (6, 2, 'Abdali, Amman', ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
         'Sweileh',       ST_GeomFromText('POINT(35.8450 32.0170)', 4326, 'axis-order=long-lat'),
         ST_GeomFromText('LINESTRING(35.9066 31.9640, 35.8800 31.9900, 35.8450 32.0170)', 4326, 'axis-order=long-lat'),
         NULL, '2026-11-10 08:00:00', 25, 0.050, 'hybrid', 3, 1, NULL, 'cancelled',
         NULL, NULL, NULL, 'driver', 'Vehicle problem', '2026-11-10 02:00:00'),
  -- R7 expired (never started), Layla
  (7, 1, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
         'Marka',          ST_GeomFromText('POINT(35.9900 31.9800)', 4326, 'axis-order=long-lat'),
         ST_GeomFromText('LINESTRING(35.9370 31.9520, 35.9900 31.9800)', 4326, 'axis-order=long-lat'),
         NULL, '2026-11-05 08:00:00', 20, 0.040, 'electric', 3, 3, NULL, 'expired',
         NULL, NULL, NULL, NULL, NULL, NULL),
  -- R8 completed, Omar, 24 km (cash dispute)
  (8, 2, 'Sweileh', ST_GeomFromText('POINT(35.8450 32.0170)', 4326, 'axis-order=long-lat'),
         'Zarqa',   ST_GeomFromText('POINT(36.0880 32.0728)', 4326, 'axis-order=long-lat'),
         ST_GeomFromText('LINESTRING(35.8450 32.0170, 35.9500 32.0400, 36.0880 32.0728)', 4326, 'axis-order=long-lat'),
         NULL, '2026-11-15 09:00:00', 45, 0.050, 'hybrid', 3, 2, 24.00, 'completed',
         '2026-11-15 09:03:00', '2026-11-15 10:10:00', 'driver', NULL, NULL, NULL),
  -- R9 completed, Omar, 50 km (wallet booking left unpaid)
  (9, 2, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
         'Dead Sea',       ST_GeomFromText('POINT(35.5800 31.7140)', 4326, 'axis-order=long-lat'),
         ST_GeomFromText('LINESTRING(35.9370 31.9520, 35.7500 31.8500, 35.5800 31.7140)', 4326, 'axis-order=long-lat'),
         NULL, '2026-11-18 08:00:00', 60, 0.050, 'hybrid', 3, 2, 50.00, 'completed',
         '2026-11-18 08:02:00', '2026-11-18 09:05:00', 'driver', NULL, NULL, NULL),
  -- R10 completed, Omar, 96 km (cash booking that defaulted)
  (10, 2, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
          'Ramtha',         ST_GeomFromText('POINT(36.0000 32.5600)', 4326, 'axis-order=long-lat'),
          ST_GeomFromText('LINESTRING(35.9370 31.9520, 35.9500 32.2500, 36.0000 32.5600)', 4326, 'axis-order=long-lat'),
          NULL, '2026-11-22 07:00:00', 90, 0.050, 'hybrid', 3, 2, 96.00, 'completed',
          '2026-11-22 07:05:00', '2026-11-22 08:40:00', 'driver', NULL, NULL, NULL);

-- ---------------------------------------------------------------------------
-- 5. Bookings: all 8 statuses and all 4 payment statuses
-- ---------------------------------------------------------------------------
INSERT INTO booking (id, ride_id, passenger_id, pickup_address, pickup_point, dropoff_address, dropoff_point, planned_km, payment_method,
                     status, cancelled_by, reason_code, requested_at, accepted_at, cancelled_at, arrived_at, arrived_point,
                     km_at_pickup, km_at_dropoff, completed_at, fare, payment_status,
                     passenger_cash_confirmed_at, driver_cash_confirmed_at,
                     rating_for_driver, review_for_driver, rating_for_passenger, review_for_passenger) VALUES
  -- R1 (FR21 example): A rides km 0-20 and pays 0.85, B rides km 5-15 and pays 0.35; both paid by wallet
  (1, 1, 3, 'Zarqa City Center', ST_GeomFromText('POINT(36.0880 32.0728)', 4326, 'axis-order=long-lat'),
            'Abdali, Amman',     ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
     20.00, 'wallet', 'completed', NULL, NULL, '2026-10-10 18:00:00', '2026-10-10 19:00:00', NULL,
     '2026-10-12 07:33:00', ST_GeomFromText('POINT(36.0880 32.0728)', 4326, 'axis-order=long-lat'),
     0.00, 20.00, '2026-10-12 08:20:00', 0.85, 'paid', NULL, NULL, 5, 'Great ride, very clean car', 5, 'Polite and on time'),
  (2, 1, 4, 'Rusaifa Roundabout', ST_GeomFromText('POINT(36.0460 32.0160)', 4326, 'axis-order=long-lat'),
            'Sweifieh',           ST_GeomFromText('POINT(35.9500 31.9830)', 4326, 'axis-order=long-lat'),
     10.00, 'wallet', 'completed', NULL, NULL, '2026-10-10 20:00:00', '2026-10-11 08:00:00', NULL,
     '2026-10-12 07:48:00', ST_GeomFromText('POINT(36.0460 32.0160)', 4326, 'axis-order=long-lat'),
     5.00, 15.00, '2026-10-12 08:05:00', 0.35, 'paid', NULL, NULL, 4, NULL, NULL, NULL),
  -- R2: km_at_dropoff is NULL (GPS gap), charged by planned_km (O5): 10 km x 0.050 / 2 = 0.25
  (3, 2, 4, 'University of Jordan', ST_GeomFromText('POINT(35.8730 32.0140)', 4326, 'axis-order=long-lat'),
            'Downtown Amman',       ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
     10.00, 'wallet', 'completed', NULL, NULL, '2026-10-19 12:00:00', '2026-10-19 13:00:00', NULL,
     '2026-10-20 08:03:00', ST_GeomFromText('POINT(35.8730 32.0140)', 4326, 'axis-order=long-lat'),
     0.00, NULL, '2026-10-20 09:30:00', 0.25, 'paid', NULL, NULL, NULL, NULL, NULL, NULL),
  -- R3 (in progress): Sara is on board, Nour did not show up (arrived 12 minutes before it was marked)
  (4, 3, 3, 'Sweileh', ST_GeomFromText('POINT(35.8450 32.0170)', 4326, 'axis-order=long-lat'),
            'Abdali, Amman', ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
     8.00, 'wallet', 'on_board', NULL, NULL, @now - INTERVAL 2 DAY, @now - INTERVAL 1 DAY, NULL,
     @now - INTERVAL 28 MINUTE, ST_GeomFromText('POINT(35.8452 32.0171)', 4326, 'axis-order=long-lat'),
     0.00, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  (13, 3, 5, 'Sweileh', ST_GeomFromText('POINT(35.8450 32.0170)', 4326, 'axis-order=long-lat'),
             'Abdali, Amman', ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
     8.00, 'wallet', 'no_show', NULL, NULL, @now - INTERVAL 2 DAY, @now - INTERVAL 1 DAY, NULL,
     @now - INTERVAL 28 MINUTE, ST_GeomFromText('POINT(35.8449 32.0169)', 4326, 'axis-order=long-lat'),
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  -- R4 (available): Khaled accepted, Nour pending
  (5, 4, 4, 'Abdali, Amman', ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
            'Jubeiha',       ST_GeomFromText('POINT(35.8880 32.0190)', 4326, 'axis-order=long-lat'),
     6.00, 'wallet', 'accepted', NULL, NULL, @now - INTERVAL 1 DAY, @now - INTERVAL 20 HOUR, NULL,
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  (6, 4, 5, 'Shmeisani', ST_GeomFromText('POINT(35.8950 31.9900)', 4326, 'axis-order=long-lat'),
            'University of Jordan', ST_GeomFromText('POINT(35.8730 32.0140)', 4326, 'axis-order=long-lat'),
     5.00, 'wallet', 'pending', NULL, NULL, @now - INTERVAL 1 HOUR, NULL, NULL,
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  -- R5 (full): two accepted, one auto-rejected because the ride became full
  (7, 5, 3, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
            'Khalda',          ST_GeomFromText('POINT(35.8250 31.9900)', 4326, 'axis-order=long-lat'),
     14.00, 'wallet', 'accepted', NULL, NULL, @now - INTERVAL 1 DAY, @now - INTERVAL 23 HOUR, NULL,
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  (8, 5, 4, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
            '7th Circle',      ST_GeomFromText('POINT(35.8500 31.9560)', 4326, 'axis-order=long-lat'),
     9.00, 'wallet', 'accepted', NULL, NULL, @now - INTERVAL 1 DAY, @now - INTERVAL 22 HOUR, NULL,
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  (12, 5, 5, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
             'Khalda',          ST_GeomFromText('POINT(35.8250 31.9900)', 4326, 'axis-order=long-lat'),
     14.00, 'wallet', 'rejected', NULL, 'RIDE_FULL', @now - INTERVAL 21 HOUR, NULL, NULL,
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  -- R6 (cancelled by the driver, late): both accepted passengers were cancelled by the driver
  (9, 6, 3, 'Abdali, Amman', ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
            'Sweileh',       ST_GeomFromText('POINT(35.8450 32.0170)', 4326, 'axis-order=long-lat'),
     8.00, 'wallet', 'cancelled', 'driver', 'DRIVER_CANCELLED_RIDE', '2026-11-08 11:00:00', '2026-11-08 12:00:00', '2026-11-10 02:00:00',
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  (10, 6, 4, 'Abdali, Amman', ST_GeomFromText('POINT(35.9066 31.9640)', 4326, 'axis-order=long-lat'),
             'Sweileh',       ST_GeomFromText('POINT(35.8450 32.0170)', 4326, 'axis-order=long-lat'),
     8.00, 'wallet', 'cancelled', 'driver', 'DRIVER_CANCELLED_RIDE', '2026-11-08 11:30:00', '2026-11-08 12:30:00', '2026-11-10 02:00:00',
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  -- R7 (expired): the request was never answered
  (11, 7, 4, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
             'Marka',           ST_GeomFromText('POINT(35.9900 31.9800)', 4326, 'axis-order=long-lat'),
     7.00, 'wallet', 'expired', NULL, NULL, '2026-11-04 09:00:00', NULL, NULL,
     NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL),
  -- R8: cash booking, only the passenger confirmed => disputed, the 1.00 hold stays (D11)
  (14, 8, 4, 'Sweileh', ST_GeomFromText('POINT(35.8450 32.0170)', 4326, 'axis-order=long-lat'),
             'Zarqa',   ST_GeomFromText('POINT(36.0880 32.0728)', 4326, 'axis-order=long-lat'),
     24.00, 'cash', 'completed', NULL, NULL, '2026-11-13 10:00:00', '2026-11-13 11:00:00', NULL,
     '2026-11-15 09:01:00', ST_GeomFromText('POINT(35.8450 32.0170)', 4326, 'axis-order=long-lat'),
     0.00, 24.00, '2026-11-15 10:10:00', 0.60, 'disputed', '2026-11-15 10:12:00', NULL, NULL, NULL, NULL, NULL),
  -- R9: wallet booking, fare 1.25 is more than Rami's 1.00 balance => still unpaid, the hold stays
  (15, 9, 6, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
             'Dead Sea',        ST_GeomFromText('POINT(35.5800 31.7140)', 4326, 'axis-order=long-lat'),
     50.00, 'wallet', 'completed', NULL, NULL, '2026-11-16 09:00:00', '2026-11-16 10:00:00', NULL,
     '2026-11-18 08:00:00', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
     0.00, 50.00, '2026-11-18 09:05:00', 1.25, 'unpaid', NULL, NULL, NULL, NULL, NULL, NULL),
  -- R10: cash booking left unpaid for 24 h => defaulted (deposit forfeited, fare 2.40 - D charged to the wallet)
  (16, 10, 7, 'Downtown Amman', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
              'Ramtha',          ST_GeomFromText('POINT(36.0000 32.5600)', 4326, 'axis-order=long-lat'),
     96.00, 'cash', 'completed', NULL, NULL, '2026-11-20 09:00:00', '2026-11-20 10:00:00', NULL,
     '2026-11-22 07:00:00', ST_GeomFromText('POINT(35.9370 31.9520)', 4326, 'axis-order=long-lat'),
     0.00, 96.00, '2026-11-22 08:40:00', 2.40, 'defaulted', NULL, NULL, NULL, NULL, NULL, NULL);

-- ---------------------------------------------------------------------------
-- 6. Wallet ledger (every type). Completed rows give each user's wallet_balance;
--    pending withdrawals give the extra held_balance.
-- ---------------------------------------------------------------------------
INSERT INTO wallet_transaction (id, user_id, ride_id, booking_id, type, amount, status, cliq_reference, cliq_transfer_at, proof_path,
                                payout_name, payout_alias, reverses_id, processed_by, note, created_at) VALUES
  -- top-ups, completed (approved by Finance)
  ( 1, 1, NULL, NULL, 'topup',  10.00, 'completed', 'CQ-100001', '2026-09-05 09:00:00', 'proofs/topup_1.png', NULL, NULL, NULL, 3, NULL, '2026-09-05 09:10:00'),
  ( 2, 2, NULL, NULL, 'topup',  10.00, 'completed', 'CQ-100002', '2026-09-05 09:20:00', 'proofs/topup_2.png', NULL, NULL, NULL, 3, NULL, '2026-09-05 09:30:00'),
  ( 3, 3, NULL, NULL, 'topup',  20.00, 'completed', 'CQ-100003', '2026-09-06 10:00:00', 'proofs/topup_3.png', NULL, NULL, NULL, 3, NULL, '2026-09-06 10:10:00'),
  ( 4, 4, NULL, NULL, 'topup',  20.00, 'completed', 'CQ-100004', '2026-09-06 10:30:00', 'proofs/topup_4.png', NULL, NULL, NULL, 3, NULL, '2026-09-06 10:40:00'),
  ( 5, 5, NULL, NULL, 'topup',  10.00, 'completed', 'CQ-100005', '2026-09-07 11:00:00', 'proofs/topup_5.png', NULL, NULL, NULL, 3, NULL, '2026-09-07 11:10:00'),
  ( 6, 6, NULL, NULL, 'topup',   1.00, 'completed', 'CQ-100006', '2026-09-08 12:00:00', 'proofs/topup_6.png', NULL, NULL, NULL, 3, NULL, '2026-09-08 12:10:00'),
  ( 7, 7, NULL, NULL, 'topup',   1.00, 'completed', 'CQ-100007', '2026-09-09 12:00:00', 'proofs/topup_7.png', NULL, NULL, NULL, 3, NULL, '2026-09-09 12:10:00'),
  -- R1: the two fares (A 0.85, B 0.35) and the commission
  ( 8, 3, 1,  1, 'fare',        -0.85, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-12 08:20:00'),
  ( 9, 1, 1,  1, 'fare',         0.85, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-12 08:20:00'),
  (10, 4, 1,  2, 'fare',        -0.35, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-12 08:20:00'),
  (11, 1, 1,  2, 'fare',         0.35, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-12 08:20:00'),
  (12, 1, 1, NULL, 'commission', -0.10, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-12 08:20:00'),
  -- R2: fare 0.25 (GPS fallback) and the commission
  (13, 4, 2,  3, 'fare',        -0.25, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-20 09:30:00'),
  (14, 2, 2,  3, 'fare',         0.25, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-20 09:30:00'),
  (15, 2, 2, NULL, 'commission', -0.10, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-20 09:30:00'),
  -- R6: late driver cancel, compensation pairs (the second pair was reversed by Support)
  (16, 2, 6,  9, 'compensation', -1.00, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-10 02:00:00'),
  (17, 3, 6,  9, 'compensation',  1.00, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-10 02:00:00'),
  (18, 2, 6, 10, 'compensation', -1.00, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-10 02:00:00'),
  (19, 4, 6, 10, 'compensation',  1.00, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-10 02:00:00'),
  (20, 2, 6, 10, 'reversal',      1.00, 'completed', NULL, NULL, NULL, NULL, NULL, 18, 2, 'Cancellation was not late, compensation reversed', '2026-11-11 10:00:00'),
  (21, 4, 6, 10, 'reversal',     -1.00, 'completed', NULL, NULL, NULL, NULL, NULL, 19, 2, 'Cancellation was not late, compensation reversed', '2026-11-11 10:00:00'),
  -- R8: commission (the cash fare is disputed, no ledger rows)
  (22, 2, 8, NULL, 'commission', -0.10, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-15 10:10:00'),
  -- R9: commission (the wallet fare is still unpaid, no ledger rows)
  (23, 2, 9, NULL, 'commission', -0.10, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-18 09:05:00'),
  -- R10: default. Deposit forfeit pair, then passenger fare - D (driver not credited), then commission
  (24, 7, 10, 16, 'deposit_forfeit', -1.00, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-23 08:40:00'),
  (25, 2, 10, 16, 'deposit_forfeit',  1.00, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-23 08:40:00'),
  (26, 7, 10, 16, 'fare',            -1.40, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-23 08:40:00'),
  (27, 2, 10, NULL, 'commission',    -0.10, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-22 08:40:00'),
  -- Dana tops up 1.00 (approved) and 1.00 of the 1.40 debt is recovered for the driver
  (28, 7, NULL, NULL, 'topup',        1.00, 'completed', 'CQ-100008', '2026-11-27 12:00:00', 'proofs/topup_8.png', NULL, NULL, NULL, 3, NULL, '2026-11-27 12:10:00'),
  (29, 2, 10, 16, 'debt_recovery',    1.00, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, 3, 'Recovered from the top-up approval', '2026-11-27 12:10:00'),
  -- withdrawals: one completed (Khaled), one pending (Sara, holds 4.00)
  (30, 4, NULL, NULL, 'withdrawal', -3.00, 'completed', NULL, NULL, NULL, 'Khaled Mansour', 'khaled.m@cliq', NULL, 3, NULL, '2026-10-25 14:00:00'),
  (31, 3, NULL, NULL, 'withdrawal', -4.00, 'pending',   NULL, NULL, NULL, 'Sara Khalil',    'sara.k@cliq',   NULL, NULL, NULL, @now - INTERVAL 3 HOUR),
  -- R3 no-show: Nour forfeits the deposit to Layla (marked 16 minutes ago)
  (32, 5, 3, 13, 'deposit_forfeit', -1.00, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, @now - INTERVAL 16 MINUTE),
  (33, 1, 3, 13, 'deposit_forfeit',  1.00, 'completed', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, @now - INTERVAL 16 MINUTE),
  -- top-ups waiting for Finance (pending) and one rejected with a note
  (34, 4, NULL, NULL, 'topup', 10.00, 'pending',  'CQ-100009', @now - INTERVAL 5 HOUR, 'proofs/topup_9.png',  NULL, NULL, NULL, NULL, NULL, @now - INTERVAL 5 HOUR),
  (35, 4, NULL, NULL, 'topup',  5.00, 'rejected', 'CQ-100010', '2026-11-01 15:00:00', 'proofs/topup_10.png', NULL, NULL, NULL, 3, 'Proof does not match the CliQ transfer', '2026-11-01 15:30:00');

-- ---------------------------------------------------------------------------
-- 7. Support tickets: every status
-- ---------------------------------------------------------------------------
INSERT INTO support_ticket (id, user_id, ride_id, booking_id, category, priority, description, evidence_path, location, status,
                            merged_into_id, resolved_by, resolution, created_at) VALUES
  (1, 2, 2, NULL, 'system_review', 'normal',
      'Ride ended by the system. GPS_FALLBACK booking 3: km_at_dropoff missing, charged by planned_km', NULL, NULL, 'open', NULL, NULL, NULL, '2026-10-20 09:30:00'),
  (2, 4, 8, 14, 'cash_dispute', 'normal',
      'I paid the driver in cash but he did not confirm it. The 1.00 deposit is still held.', NULL, NULL, 'open', NULL, NULL, NULL, '2026-11-16 10:20:00'),
  (3, 3, 3, 4, 'sos', 'high',
      'SOS pressed during the ride.', NULL, ST_GeomFromText('POINT(35.8610 32.0030)', 4326, 'axis-order=long-lat'), 'escalated', NULL, NULL, NULL, @now - INTERVAL 10 MINUTE),
  (4, 6, 9, 15, 'payment_issue', 'normal',
      'The fare of 1.25 was not taken from my wallet but my deposit is still held.', NULL, NULL, 'on_hold', NULL, NULL, NULL, '2026-11-19 09:00:00'),
  (5, 9, NULL, NULL, 'account_problem', 'normal',
      'I did not receive my verification code.', NULL, NULL, 'resolved', NULL, 2, 'A new code was sent and the account was verified.', '2026-11-20 08:00:00'),
  (6, 4, 8, 14, 'cash_dispute', 'normal',
      'Same cash dispute as before, sent again by mistake.', NULL, NULL, 'merged', 2, NULL, NULL, '2026-11-17 09:00:00');

-- ---------------------------------------------------------------------------
-- 8. Audit log: one row per admin action the seed implies
-- ---------------------------------------------------------------------------
INSERT INTO audit_log (admin_id, action, target_type, target_id, reason, created_at) VALUES
  (4, 'approve_driver',      'driver',             1,  NULL,                                   '2026-09-01 10:00:00'),
  (4, 'approve_driver',      'driver',             2,  NULL,                                   '2026-09-01 10:10:00'),
  (4, 'approve_driver',      'driver',             6,  NULL,                                   '2026-09-04 12:00:00'),
  (4, 'reject_document',     'driver_document',    12, 'Photo is blurry',                      '2026-11-20 11:00:00'),
  (4, 'reject_driver',       'driver',             10, 'The driving licence has expired',      '2026-11-11 10:00:00'),
  (3, 'approve_topup',       'wallet_transaction', 1,  NULL,                                   '2026-09-05 09:10:00'),
  (3, 'approve_topup',       'wallet_transaction', 2,  NULL,                                   '2026-09-05 09:30:00'),
  (3, 'approve_topup',       'wallet_transaction', 3,  NULL,                                   '2026-09-06 10:10:00'),
  (3, 'approve_topup',       'wallet_transaction', 4,  NULL,                                   '2026-09-06 10:40:00'),
  (3, 'approve_topup',       'wallet_transaction', 5,  NULL,                                   '2026-09-07 11:10:00'),
  (3, 'approve_topup',       'wallet_transaction', 6,  NULL,                                   '2026-09-08 12:10:00'),
  (3, 'approve_topup',       'wallet_transaction', 7,  NULL,                                   '2026-09-09 12:10:00'),
  (3, 'approve_topup',       'wallet_transaction', 28, NULL,                                   '2026-11-27 12:10:00'),
  (3, 'reject_topup',        'wallet_transaction', 35, 'Proof does not match the CliQ transfer', '2026-11-01 15:30:00'),
  (3, 'complete_withdrawal', 'wallet_transaction', 30, NULL,                                   '2026-10-25 14:00:00'),
  (2, 'reverse_transaction', 'wallet_transaction', 18, 'Cancellation was not late',            '2026-11-11 10:00:00'),
  (2, 'reverse_transaction', 'wallet_transaction', 19, 'Cancellation was not late',            '2026-11-11 10:00:00'),
  (2, 'suspend_user',        'user',               6,  'Repeated unpaid fares',                '2026-11-19 10:00:00'),
  (2, 'ban_user',            'user',               7,  'Defaulted on a cash fare',             '2026-11-23 09:00:00'),
  (2, 'resolve_ticket',      'support_ticket',     5,  'A new code was sent',                  '2026-11-20 09:00:00'),
  (2, 'merge_ticket',        'support_ticket',     6,  'Duplicate of ticket 2',                '2026-11-17 09:30:00');

-- ---------------------------------------------------------------------------
-- 9. Chat: the accepted booking 5 (Khaled and Layla), plus one message older than a month (Phase 12)
-- ---------------------------------------------------------------------------
INSERT INTO message (booking_id, sender_id, body, sent_at) VALUES
  (1, 3, 'Good morning, I will wait for you at the Zarqa City Center.', '2026-10-11 09:00:00'),
  (5, 4, 'Hi, can you pick me up in front of the Abdali Mall?', @now - INTERVAL 18 HOUR),
  (5, 1, 'Sure, I will be there five minutes before departure.', @now - INTERVAL 17 HOUR),
  (5, 4, 'Great, thank you!',                                    @now - INTERVAL 16 HOUR);

-- ---------------------------------------------------------------------------
-- 10. OTP codes for Lina's phone: one expired, one still valid (hash of an unused code)
-- ---------------------------------------------------------------------------
INSERT INTO otp_code (phone, purpose, code_hash, attempts, expires_at, created_at) VALUES
  ('+962791000009', 'register', @pw, 1, @now - INTERVAL 10 MINUTE, @now - INTERVAL 20 MINUTE),
  ('+962791000009', 'register', @pw, 0, @now + INTERVAL 8 MINUTE,  @now - INTERVAL 2 MINUTE);
