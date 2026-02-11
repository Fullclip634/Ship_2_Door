-- =====================================================
-- Ship2Door Database Schema
-- Cargo Delivery Management System
-- =====================================================

CREATE DATABASE IF NOT EXISTS ship2door;
USE ship2door;

-- =====================================================
-- Users Table
-- =====================================================
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password_hash VARCHAR(255),
    role ENUM('customer', 'admin') NOT NULL DEFAULT 'customer',
    address TEXT,
    barangay VARCHAR(100),
    municipality VARCHAR(100),
    province VARCHAR(100) DEFAULT 'Bohol',
    profile_photo VARCHAR(500),
    google_id VARCHAR(255) UNIQUE,
    auth_provider ENUM('local', 'google') DEFAULT 'local',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_email (email),
    INDEX idx_role (role),
    INDEX idx_google_id (google_id)
);

-- =====================================================
-- Trips Table
-- =====================================================
CREATE TABLE IF NOT EXISTS trips (
    id INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT NOT NULL,
    origin ENUM('Manila', 'Bohol') NOT NULL,
    destination ENUM('Manila', 'Bohol') NOT NULL,
    departure_date DATE NOT NULL,
    estimated_arrival DATE,
    actual_arrival DATE,
    status ENUM('upcoming', 'departed', 'in_transit', 'arrived', 'completed', 'cancelled') DEFAULT 'upcoming',
    vehicle_info VARCHAR(255),
    notes TEXT,
    max_capacity_kg DECIMAL(10,2),
    current_load_kg DECIMAL(10,2) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_status (status),
    INDEX idx_departure (departure_date)
);

-- =====================================================
-- Bookings Table
-- =====================================================
CREATE TABLE IF NOT EXISTS bookings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    booking_code VARCHAR(20) UNIQUE NOT NULL,
    customer_id INT NOT NULL,
    trip_id INT NOT NULL,
    item_description TEXT NOT NULL,
    item_quantity INT DEFAULT 1,
    item_weight_kg DECIMAL(10,2),
    item_category ENUM('documents', 'clothing', 'electronics', 'food', 'furniture', 'appliance', 'others') DEFAULT 'others',
    special_instructions TEXT,
    recipient_name VARCHAR(255) NOT NULL,
    recipient_phone VARCHAR(20) NOT NULL,
    recipient_address TEXT NOT NULL,
    pickup_address TEXT,
    pickup_date DATE,
    pickup_time_slot VARCHAR(50),
    pickup_status ENUM('pending', 'scheduled', 'picked_up', 'cancelled') DEFAULT 'pending',
    delivery_status ENUM('pending', 'in_transit', 'out_for_delivery', 'delivered', 'failed') DEFAULT 'pending',
    price DECIMAL(10,2) DEFAULT 0,
    payment_status ENUM('unpaid', 'paid') DEFAULT 'unpaid',
    delivery_proof_photo VARCHAR(500),
    delivered_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE,
    INDEX idx_booking_code (booking_code),
    INDEX idx_customer (customer_id),
    INDEX idx_trip (trip_id),
    INDEX idx_pickup_status (pickup_status),
    INDEX idx_delivery_status (delivery_status)
);

-- =====================================================
-- Trip Updates Table (Status Timeline)
-- =====================================================
CREATE TABLE IF NOT EXISTS trip_updates (
    id INT AUTO_INCREMENT PRIMARY KEY,
    trip_id INT NOT NULL,
    admin_id INT NOT NULL,
    message TEXT NOT NULL,
    update_type ENUM('departure', 'in_transit', 'delay', 'arrival', 'weather', 'general') DEFAULT 'general',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_trip_updates (trip_id)
);

-- =====================================================
-- Announcements Table
-- =====================================================
CREATE TABLE IF NOT EXISTS announcements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    announcement_type ENUM('trip', 'promo', 'notice', 'general') DEFAULT 'general',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_active (is_active)
);

-- =====================================================
-- Notifications Table
-- =====================================================
CREATE TABLE IF NOT EXISTS notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    title VARCHAR(255) NOT NULL,
    message TEXT NOT NULL,
    type ENUM('trip_update', 'booking_update', 'announcement', 'pickup_reminder', 'delivery_complete', 'general') DEFAULT 'general',
    is_read BOOLEAN DEFAULT FALSE,
    reference_id INT,
    reference_type VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    INDEX idx_user_notifications (user_id),
    INDEX idx_unread (user_id, is_read)
);

-- =====================================================
-- Seed Admin User (password: admin123)
-- =====================================================
INSERT INTO users (full_name, email, phone, password_hash, role, municipality, province)
VALUES ('Ship2Door Admin', 'admin@ship2door.com', '09000000000',
        '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi',
        'admin', 'Balilihan', 'Bohol')
ON DUPLICATE KEY UPDATE full_name = full_name;
