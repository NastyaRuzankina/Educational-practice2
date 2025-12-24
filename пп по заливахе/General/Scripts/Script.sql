-- Создание таблиц
CREATE TABLE users (
    id_user INT PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin', 'employee', 'visitor') NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE employees (
    id_employee INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE NOT NULL,
    position VARCHAR(100) NOT NULL,
    department VARCHAR(100),
    hire_date DATE NOT NULL,
    salary DECIMAL(10,2),
    work_schedule VARCHAR(100),
    FOREIGN KEY (user_id) REFERENCES users(id_user) ON DELETE CASCADE
);

CREATE TABLE visitors (
    id_visitor INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT UNIQUE NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    birth_date DATE,
    document_number VARCHAR(50),
    document_type VARCHAR(50),
    discount_category VARCHAR(50),
    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id_user) ON DELETE CASCADE
);

CREATE TABLE promo_codes (
    id_promo INT PRIMARY KEY AUTO_INCREMENT,
    code VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    discount_type ENUM('percentage', 'fixed') NOT NULL,
    discount_value DECIMAL(10,2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE,
    usage_limit INT DEFAULT NULL,
    times_used INT DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE ticket_types (
    id_type INT PRIMARY KEY AUTO_INCREMENT,
    type_name VARCHAR(100) UNIQUE NOT NULL,
    description TEXT,
    base_price DECIMAL(10,2) NOT NULL,
    validity_days INT,
    max_quantity_per_purchase INT DEFAULT 1,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE exhibitions (
    id_exhibition INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    location VARCHAR(200),
    max_capacity INT,
    is_active BOOLEAN DEFAULT TRUE
);

CREATE TABLE tickets (
    id_ticket INT PRIMARY KEY AUTO_INCREMENT,
    type_id INT NOT NULL,
    serial_number VARCHAR(100) UNIQUE NOT NULL,
    issue_date DATE NOT NULL,
    expiry_date DATE,
    status ENUM('active', 'used', 'expired', 'cancelled') DEFAULT 'active',
    purchase_price DECIMAL(10,2) NOT NULL,
    qr_code VARCHAR(255),
    FOREIGN KEY (type_id) REFERENCES ticket_types(id_type)
);

CREATE TABLE purchases (
    id_purchase INT PRIMARY KEY AUTO_INCREMENT,
    employee_id INT NOT NULL,
    visitor_id INT NOT NULL,
    purchase_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    payment_method ENUM('cash', 'card', 'online') NOT NULL,
    payment_status ENUM('pending', 'completed', 'failed', 'refunded') DEFAULT 'pending',
    receipt_number VARCHAR(100) UNIQUE NOT NULL,
    FOREIGN KEY (employee_id) REFERENCES employees(id_employee),
    FOREIGN KEY (visitor_id) REFERENCES visitors(id_visitor)
);

CREATE TABLE purchase_items (
    id_item INT PRIMARY KEY AUTO_INCREMENT,
    purchase_id INT NOT NULL,
    ticket_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    unit_price DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    final_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (purchase_id) REFERENCES purchases(id_purchase) ON DELETE CASCADE,
    FOREIGN KEY (ticket_id) REFERENCES tickets(id_ticket)
);

CREATE TABLE ticket_exhibition (
    id_ticket_exhibition INT PRIMARY KEY AUTO_INCREMENT,
    ticket_id INT NOT NULL,
    exhibition_id INT NOT NULL,
    visit_date DATE NOT NULL,
    time_slot TIME,
    FOREIGN KEY (ticket_id) REFERENCES tickets(id_ticket) ON DELETE CASCADE,
    FOREIGN KEY (exhibition_id) REFERENCES exhibitions(id_exhibition)
);

CREATE TABLE attendance (
    id_attendance INT PRIMARY KEY AUTO_INCREMENT,
    ticket_id INT NOT NULL,
    employee_id INT NOT NULL,
    check_in_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    check_out_time TIMESTAMP NULL,
    notes TEXT,
    FOREIGN KEY (ticket_id) REFERENCES tickets(id_ticket),
    FOREIGN KEY (employee_id) REFERENCES employees(id_employee)
);

CREATE TABLE refunds (
    id_refund INT PRIMARY KEY AUTO_INCREMENT,
    purchase_id INT NOT NULL,
    employee_id INT NOT NULL,
    refund_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    refund_amount DECIMAL(10,2) NOT NULL,
    reason TEXT,
    status ENUM('pending', 'approved', 'rejected', 'completed') DEFAULT 'pending',
    FOREIGN KEY (purchase_id) REFERENCES purchases(id_purchase),
    FOREIGN KEY (employee_id) REFERENCES employees(id_employee)
);

-- Создание индексов для улучшения производительности
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_visitors_name ON visitors(last_name, first_name);
CREATE INDEX idx_promo_codes_code ON promo_codes(code);
CREATE INDEX idx_purchases_date ON purchases(purchase_date);
CREATE INDEX idx_purchases_visitor ON purchases(visitor_id);
CREATE INDEX idx_tickets_serial ON tickets(serial_number);
CREATE INDEX idx_tickets_status ON tickets(status);
CREATE INDEX idx_attendance_ticket ON attendance(ticket_id);
CREATE INDEX idx_attendance_time ON attendance(check_in_time);
CREATE INDEX idx_exhibitions_dates ON exhibitions(start_date, end_date);