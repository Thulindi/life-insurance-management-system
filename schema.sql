-- Run once against a new database for local development.
-- Create Database
CREATE DATABASE IF NOT EXISTS v1_16_thuli_life_insurance;
USE v1_16_thuli_life_insurance;

-- -----------------------------------------------------
-- 1. Roles Table
-- -----------------------------------------------------
CREATE TABLE roles (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE
);

-- -----------------------------------------------------
-- 2. Users Table (NOTE: Passwords are in plain text for testing)
-- -----------------------------------------------------
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE, -- New field for login
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role_id INT NOT NULL,
    is_active TINYINT DEFAULT 1,
    FOREIGN KEY (role_id) REFERENCES roles(role_id)
);

-- -----------------------------------------------------
-- 3. Customer Details
-- -----------------------------------------------------
CREATE TABLE customer_details (
    customer_detail_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    date_of_birth DATE,
    phone_number VARCHAR(20),
    address TEXT,
    is_pending_review TINYINT DEFAULT 0, -- Flag for CSE review of customer-initiated updates
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- 4. Applications Table (Workflow Tracking)
-- -----------------------------------------------------
CREATE TABLE applications (
    application_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    submission_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    product_type VARCHAR(50),
    desired_coverage DECIMAL(15,2),
    current_status ENUM('Submitted', 'Incomplete', 'PendingSIA', 'Rejected', 'PendingFO', 'PendingCustomer', 'Accepted') NOT NULL DEFAULT 'Submitted',
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- 5. Risk Assessment Table (SIA's CRUD)
-- -----------------------------------------------------
CREATE TABLE risk_assessments (
    assessment_id INT AUTO_INCREMENT PRIMARY KEY,
    application_id INT NOT NULL UNIQUE,
    advisor_id INT NOT NULL, -- Senior Insurance Advisor
    risk_score INT,
    recommendation TEXT,
    assessment_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (application_id) REFERENCES applications(application_id),
    FOREIGN KEY (advisor_id) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- 6. Policies Table (Active Contracts)
-- -----------------------------------------------------
CREATE TABLE policies (
    policy_id INT AUTO_INCREMENT PRIMARY KEY,
    application_id INT NOT NULL UNIQUE,
    policy_number VARCHAR(50) NOT NULL UNIQUE,
    start_date DATE NOT NULL,
    annual_premium DECIMAL(10,2) NOT NULL,
    policy_status ENUM('Active', 'Lapsed', 'Cancelled', 'Matured') DEFAULT 'Active',
    cancellation_date DATE NULL,
    cancellation_reason VARCHAR(500) NULL,
    FOREIGN KEY (application_id) REFERENCES applications(application_id)
);

-- -----------------------------------------------------
-- 7. Beneficiaries Table (Customer's Update CRUD)
-- -----------------------------------------------------
CREATE TABLE beneficiaries (
    beneficiary_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    relationship VARCHAR(50),
    share_percentage INT,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

-- -----------------------------------------------------
-- 8. Payments Table (FO's CRUD)
-- -----------------------------------------------------
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT NOT NULL,
    finance_officer_id INT NOT NULL,
    amount DECIMAL(10,2),
    payment_date DATE,
    type ENUM('Schedule', 'Received') NOT NULL,
    status ENUM('Due', 'Paid', 'Overdue', 'Unused') DEFAULT 'Due',
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id),
    FOREIGN KEY (finance_officer_id) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- 9. Claims Table (CSE/SIA/FO workflow)
-- -----------------------------------------------------
CREATE TABLE claims (
    claim_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT NOT NULL,
    filing_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    claim_type VARCHAR(50),
    claim_status ENUM('Filed', 'DocumentsRequired', 'PendingSIA', 'Approved', 'Rejected', 'Paid', 'Archived') DEFAULT 'Filed',
    handler_id INT, -- SIA currently handling
    payout_amount DECIMAL(15,2),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id),
    FOREIGN KEY (handler_id) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- 10. Policy Disputes Table (Admin's CRUD)
-- -----------------------------------------------------
CREATE TABLE policy_disputes (
    dispute_id INT AUTO_INCREMENT PRIMARY KEY,
    policy_id INT NOT NULL,
    admin_id INT NOT NULL,
    reason TEXT,
    resolution_status ENUM('Open', 'Resolved', 'Archived') DEFAULT 'Open',
    filed_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id),
    FOREIGN KEY (admin_id) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- 11. System Announcements Table (ISA's CRUD)
-- -----------------------------------------------------
CREATE TABLE system_announcements (
    announcement_id INT AUTO_INCREMENT PRIMARY KEY,
    isa_id INT NOT NULL,
    title VARCHAR(255),
    content TEXT,
    post_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    expiry_date DATE,
    FOREIGN KEY (isa_id) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- 12. Audit Logs Table (Admin/ISA Read function source)
-- -----------------------------------------------------
CREATE TABLE audit_logs (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    action_type VARCHAR(50),
    table_affected VARCHAR(50),
    record_id INT,
    action_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

-- -----------------------------------------------------
-- 13. Internal Messages Table (Staff-to-Staff Communication)
-- -----------------------------------------------------
CREATE TABLE internal_messages (
    message_id INT AUTO_INCREMENT PRIMARY KEY,
    sender_id INT NOT NULL,
    receiver_id INT NOT NULL,
    policy_id INT NULL,
    claim_id INT NULL,
    subject VARCHAR(255),
    content TEXT NOT NULL,
    sent_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_read TINYINT DEFAULT 0,
    FOREIGN KEY (sender_id) REFERENCES users(user_id),
    FOREIGN KEY (receiver_id) REFERENCES users(user_id),
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id),
    FOREIGN KEY (claim_id) REFERENCES claims(claim_id)
);

-- -----------------------------------------------------
-- II. Application roles
-- -----------------------------------------------------

-- Insert Roles
-- 'Customer' (1), 'Customer Service Executive' (2), 'Senior Insurance Advisor' (3),
-- 'Finance Officer' (4), 'HR/Admin Manager' (5), 'IT System Analyst' (6)
INSERT INTO roles (role_name) VALUES
('Customer'),
('Customer Service Executive'),
('Senior Insurance Advisor'),
('Finance Officer'),
('HR/Admin Manager'),
('IT System Analyst');
