/* =====================================================
   FLATMATE FINDER SYSTEM - COMPLETE DATABASE SCRIPT
   ===================================================== */

/* =========================
   1. CREATE DATABASE
   ========================= */

CREATE DATABASE IF NOT EXISTS flatmate_finder;

USE flatmate_finder;


/* =========================
   2. ADMIN TABLE
   Stores system administrators
   ========================= */

CREATE TABLE admin (

    admin_id INT PRIMARY KEY AUTO_INCREMENT,

    full_name VARCHAR(100) NOT NULL,

    email VARCHAR(100) UNIQUE NOT NULL,

    password VARCHAR(255) NOT NULL,

    phone VARCHAR(15),

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);


/* =========================
   3. USERS TABLE
   Stores all user login and profile info
   user_type:
   HAS_FLAT  -> user owns flat
   NEEDS_FLAT -> user needs flat
   BOTH -> open to both options
   ========================= */

CREATE TABLE users (

    user_id INT PRIMARY KEY AUTO_INCREMENT,

    full_name VARCHAR(100) NOT NULL,

    email VARCHAR(100) UNIQUE NOT NULL,

    password VARCHAR(255) NOT NULL,

    phone VARCHAR(15) UNIQUE,

    gender ENUM('MALE','FEMALE','OTHER'),

    age INT,

    occupation VARCHAR(100),

    bio TEXT,

    user_type ENUM('HAS_FLAT','NEEDS_FLAT','BOTH') NOT NULL,

    is_available BOOLEAN DEFAULT TRUE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP

);


/* =========================
   4. PREFERENCES TABLE
   Stores matching preferences
   Used to calculate compatibility score
   ========================= */

CREATE TABLE preferences (

    preference_id INT PRIMARY KEY AUTO_INCREMENT,

    user_id INT UNIQUE NOT NULL,

    preferred_location VARCHAR(100),

    min_budget DECIMAL(10,2),

    max_budget DECIMAL(10,2),

    preferred_gender ENUM('MALE','FEMALE','OTHER','ANY'),

    preferred_occupation VARCHAR(100),

    smoking_allowed BOOLEAN,

    drinking_allowed BOOLEAN,

    pets_allowed BOOLEAN,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
    REFERENCES users(user_id)
    ON DELETE CASCADE

);


/* =========================
   5. FLATS TABLE
   Stores flat listings
   ========================= */

CREATE TABLE flats (

    flat_id INT PRIMARY KEY AUTO_INCREMENT,

    owner_id INT NOT NULL,

    title VARCHAR(150) NOT NULL,

    description TEXT,

    location VARCHAR(100) NOT NULL,

    rent DECIMAL(10,2) NOT NULL,

    deposit DECIMAL(10,2),

    flat_type VARCHAR(50),

    furnishing VARCHAR(50),

    available_from DATE,

    is_available BOOLEAN DEFAULT TRUE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (owner_id)
    REFERENCES users(user_id)
    ON DELETE CASCADE

);


/* =========================
   6. MATCH REQUEST TABLE
   Core table for matching system
   Handles:
   - Match accuracy
   - Accept / Reject
   - Mutual confirmation
   - Contact reveal
   ========================= */

CREATE TABLE match_request (

    match_id INT PRIMARY KEY AUTO_INCREMENT,

    sender_id INT NOT NULL,

    receiver_id INT NOT NULL,

    flat_id INT NULL,

    match_accuracy DECIMAL(5,2),

    sender_status ENUM('PENDING','ACCEPTED','REJECTED')
    DEFAULT 'PENDING',

    receiver_status ENUM('PENDING','ACCEPTED','REJECTED')
    DEFAULT 'PENDING',

    final_status ENUM('PENDING','MATCHED','REJECTED')
    DEFAULT 'PENDING',

    contact_revealed BOOLEAN DEFAULT FALSE,

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (sender_id)
    REFERENCES users(user_id)
    ON DELETE CASCADE,

    FOREIGN KEY (receiver_id)
    REFERENCES users(user_id)
    ON DELETE CASCADE,

    FOREIGN KEY (flat_id)
    REFERENCES flats(flat_id)
    ON DELETE SET NULL

);


/* =========================
   7. APPLICATION TABLE
   Tracks applications to flats
   ========================= */

CREATE TABLE application (

    application_id INT PRIMARY KEY AUTO_INCREMENT,

    flat_id INT NOT NULL,

    user_id INT NOT NULL,

    status ENUM('PENDING','ACCEPTED','REJECTED')
    DEFAULT 'PENDING',

    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (flat_id)
    REFERENCES flats(flat_id)
    ON DELETE CASCADE,

    FOREIGN KEY (user_id)
    REFERENCES users(user_id)
    ON DELETE CASCADE

);


/* =====================================================
   SAMPLE DATA INSERTION
   ===================================================== */


/* ADMIN */

INSERT INTO admin(full_name,email,password,phone)
VALUES
('System Admin','admin@flatmate.com','admin123','9999999999');


/* USERS */

INSERT INTO users
(full_name,email,password,phone,gender,age,occupation,user_type)
VALUES

('Parul Kolhe',
'parul@gmail.com',
'parul123',
'9876543210',
'FEMALE',
21,
'Student',
'HAS_FLAT'),

('Rahul Sharma',
'rahul@gmail.com',
'rahul123',
'9876543211',
'MALE',
24,
'Engineer',
'NEEDS_FLAT'),

('Ananya Singh',
'ananya@gmail.com',
'ananya123',
'9876543212',
'FEMALE',
23,
'Designer',
'NEEDS_FLAT');


/* PREFERENCES */

INSERT INTO preferences
(user_id,preferred_location,min_budget,max_budget,
preferred_gender,preferred_occupation,
smoking_allowed,drinking_allowed,pets_allowed)

VALUES

(1,'Pune',5000,10000,'ANY','ANY',FALSE,TRUE,TRUE),

(2,'Pune',6000,12000,'FEMALE','Student',FALSE,FALSE,TRUE),

(3,'Pune',4000,9000,'ANY','ANY',TRUE,TRUE,FALSE);


/* FLATS */

INSERT INTO flats
(owner_id,title,description,location,rent,deposit,flat_type,furnishing,available_from)

VALUES

(1,
'2BHK Flat in Pune',
'Spacious flat near college',
'Pune',
8000,
20000,
'2BHK',
'Furnished',
'2026-04-01');


/* MATCH REQUEST */

INSERT INTO match_request
(sender_id,receiver_id,flat_id,match_accuracy)

VALUES

(2,1,1,92.50),

(3,1,1,85.00);


/* APPLICATION */

INSERT INTO application
(flat_id,user_id,status)

VALUES

(1,2,'PENDING'),

(1,3,'PENDING');



/* =====================================================
   END OF DATABASE SCRIPT
   ===================================================== */